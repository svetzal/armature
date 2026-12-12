const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Composer, on the composer example: a composer for a
// message to Ada Lovelace inside a form. The example takes a message and
// shows it above; it refuses one that starts with a slash. "A reply is on
// its way" disables Send.
const box = page => page.locator('#compose_text');
const send = page => page.locator('#compose_text-send');
const taken = page => page.locator('#example-composed article');
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=composer');
});

// Type into the box and wait until the server has the words, so a redraw
// cannot race the typing.
async function write(page, words) {
  await box(page).fill(words);
  await expect(page.locator('#example-compose-form')).not.toHaveClass(/phx-change-loading/);
}

// Count the form's submits, to tell the hook's sending from the server's
// answer.
async function countSubmits(page) {
  await page.locator('#example-compose-form').evaluate(form => {
    window.submits = 0;
    form.addEventListener('submit', () => { window.submits += 1; });
  });
}
const submits = page => page.evaluate(() => window.submits);

async function waiting(page, on) {
  const toggle = page.getByRole('switch', { name: 'A reply is on its way' });
  if ((await toggle.isChecked()) !== on) await toggle.click();
  if (on) await expect(send(page)).toBeDisabled();
  else await expect(send(page)).toBeEnabled();
}

test.describe('semantics', () => {
  test('the box is named by its label', async ({ page }) => {
    await expect(box(page)).toHaveAccessibleName('Message to Ada Lovelace');
  });

  test('the box is a multi-line text box', async ({ page }) => {
    const named = page.getByRole('textbox', { name: 'Message to Ada Lovelace' });
    expect(await named.evaluate(el => el.tagName)).toBe('TEXTAREA');
  });

  test('the box is described by the hint', async ({ page }) => {
    const named = page.getByRole('textbox', { name: 'Message to Ada Lovelace' });
    await expect(named).toHaveAccessibleDescription('Enter sends. Shift+Enter starts a new line.');
  });

  test('Send is a submit button of the form', async ({ page }) => {
    const button = page.getByRole('button', { name: 'Send' });
    await expect(button).toHaveAttribute('type', 'submit');
    expect(await button.evaluate(el => el.form && el.form.id)).toBe('example-compose-form');
  });
});

test.describe('a refused message', () => {
  test.beforeEach(async ({ page }) => {
    await write(page, '/help');
    await box(page).press('Enter');
    await expect(page.locator('#compose_text-errors')).toBeVisible();
  });

  test('shows its error', async ({ page }) => {
    await expect(page.locator('#compose_text-errors')).toContainText('Commands are not available here.');
  });

  test('has its error after the hint in the description of the box', async ({ page }) => {
    await expect(box(page)).toHaveAccessibleDescription(/^Enter sends\. Shift\+Enter starts a new line\.\s*Commands are not available here\./);
  });

  test('marks the box as invalid', async ({ page }) => {
    await expect(box(page)).toHaveAttribute('aria-invalid', 'true');
  });

  test('keeps its words', async ({ page }) => {
    await expect(box(page)).toHaveValue('/help');
  });

  test('keeps focus in the box', async ({ page }) => {
    await expect(box(page)).toBeFocused();
  });

  test('is not taken', async ({ page }) => {
    await expect(taken(page)).toHaveCount(0);
  });
});

test.describe('keys', () => {
  test.describe('Enter', () => {
    test.beforeEach(async ({ page }) => {
      await write(page, 'Thursday works.');
      await box(page).press('Enter');
      await expect(taken(page)).toHaveCount(1);
    });

    test('sends the message', async ({ page }) => {
      await expect(taken(page).first()).toContainText('Thursday works.');
    });

    test('empties the box', async ({ page }) => {
      await expect(box(page)).toHaveValue('');
    });

    test('keeps focus in the box', async ({ page }) => {
      await expect(box(page)).toHaveValue('');
      await expect(box(page)).toBeFocused();
    });
  });

  for (const [name, key] of [['Ctrl+Enter', 'Control+Enter'], ['Cmd+Enter', 'Meta+Enter']]) {
    test(`${name} sends the message`, async ({ page }) => {
      await write(page, 'One');
      await box(page).press(key);
      await expect(taken(page)).toHaveCount(1);
    });

    test(`${name} empties the box`, async ({ page }) => {
      await write(page, 'One');
      await box(page).press(key);
      await expect(box(page)).toHaveValue('');
    });
  }

  for (const key of ['Shift+Enter', 'Alt+Enter']) {
    test.describe(key, () => {
      test.beforeEach(async ({ page }) => {
        await countSubmits(page);
        await box(page).focus();
        await page.keyboard.type('a');
        await page.keyboard.press(key);
        await page.keyboard.type('b');
      });

      test('starts a new line', async ({ page }) => {
        await expect(box(page)).toHaveValue('a\nb');
      });

      test('sends nothing', async ({ page }) => {
        await expect(box(page)).toHaveValue(/b$/);
        await expect(taken(page)).toHaveCount(0);
        expect(await submits(page)).toBe(0);
      });
    });
  }

  test('Enter while an input method composes belongs to the composition', async ({ page }) => {
    await write(page, 'かな');
    const prevented = await box(page).evaluate(el => {
      const event = new KeyboardEvent('keydown', { key: 'Enter', isComposing: true, bubbles: true, cancelable: true });
      el.dispatchEvent(event);
      return event.defaultPrevented;
    });
    expect(prevented).toBe(false);
    await expect(taken(page)).toHaveCount(0);
  });

  for (const [what, words] of [['only spaces', '   '], ['no words', '']]) {
    test.describe(`Enter with ${what}`, () => {
      test.beforeEach(async ({ page }) => {
        await countSubmits(page);
        await write(page, words);
        await box(page).press('Enter');
      });

      test('starts no new line', async ({ page }) => {
        await expect(box(page)).toHaveValue(words);
      });

      test('sends no message', async ({ page }) => {
        await expect(taken(page)).toHaveCount(0);
        expect(await submits(page)).toBe(0);
      });
    });
  }

  test.describe('while Send is disabled', () => {
    test.beforeEach(async ({ page }) => {
      await write(page, 'After the reply');
      await waiting(page, true);
      await countSubmits(page);
    });

    test('the box keeps its words', async ({ page }) => {
      await expect(box(page)).toHaveValue('After the reply');
    });

    test('Enter leaves the words as they are', async ({ page }) => {
      await box(page).press('Enter');
      await expect(box(page)).toHaveValue('After the reply');
    });

    test('Enter sends nothing', async ({ page }) => {
      await box(page).press('Enter');
      await expect(taken(page)).toHaveCount(0);
      expect(await submits(page)).toBe(0);
    });
  });

  test.describe('Enter once Send is enabled again', () => {
    test.beforeEach(async ({ page }) => {
      await write(page, 'After the reply');
      await waiting(page, true);
      await box(page).press('Enter');
      await waiting(page, false);
      await box(page).press('Enter');
    });

    test('sends the message', async ({ page }) => {
      await expect(taken(page)).toHaveCount(1);
    });

    test('empties the box', async ({ page }) => {
      await expect(box(page)).toHaveValue('');
    });
  });

  test('Tab moves from the text area to Send', async ({ page }) => {
    await box(page).focus();
    await page.keyboard.press('Tab');
    await expect(send(page)).toBeFocused();
  });
});

test.describe('behaviour', () => {
  test.describe('a click on Send', () => {
    test.beforeEach(async ({ page }) => {
      await write(page, 'Sent by click');
      await send(page).click();
    });

    test('sends the message', async ({ page }) => {
      await expect(taken(page)).toHaveCount(1);
    });

    test('empties the box', async ({ page }) => {
      await expect(box(page)).toHaveValue('');
    });

    test('returns focus to the box', async ({ page }) => {
      await expect(box(page)).toBeFocused();
    });
  });

  test.describe('a message taken while focus is elsewhere', () => {
    const toggle = page => page.getByRole('switch', { name: 'A reply is on its way' });

    test.beforeEach(async ({ page }) => {
      await write(page, 'From elsewhere');
      await toggle(page).focus();
      await page.locator('#example-compose-form').evaluate(form => form.requestSubmit(document.getElementById('compose_text-send')));
      await expect(taken(page)).toHaveCount(1);
    });

    test('empties the box', async ({ page }) => {
      await expect(box(page)).toHaveValue('');
    });

    test('leaves focus where it is', async ({ page }) => {
      await expect(box(page)).toHaveValue('');
      await expect(toggle(page)).toBeFocused();
    });
  });
});

test.describe('appearance', () => {
  test('Send is a primary button at the inline end of a row space-2 below the field', async ({ page }) => {
    const field = page.locator('.armature-composer > .armature-field');
    const [fieldBox, buttonBox, composerBox] = [await field.boundingBox(), await send(page).boundingBox(), await page.locator('.armature-composer').boundingBox()];
    expect(buttonBox.y - (fieldBox.y + fieldBox.height)).toBeCloseTo(await px(field, '--armature-space-2'), 0);
    expect(buttonBox.x + buttonBox.width).toBeCloseTo(composerBox.x + composerBox.width, 0);
    await expect(send(page)).toHaveClass(/armature-button-primary/);
  });

  test('the hint is drawn as a text field\'s hint', async ({ page }) => {
    const hint = page.locator('#compose_text-hint');
    await expect(hint).toHaveClass(/armature-hint/);
    const s = await hint.evaluate(el => ({ size: getComputedStyle(el).fontSize, color: getComputedStyle(el).color }));
    expect(parseFloat(s.size)).toBe(await px(hint, '--armature-text-small'));
    expect(s.color).toBe(await tokenValue(hint, 'color', '--armature-muted'));
  });

  test('in a right-to-left page Send is on the left', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const [buttonBox, composerBox] = [await send(page).boundingBox(), await page.locator('.armature-composer').boundingBox()];
    expect(buttonBox.x).toBeCloseTo(composerBox.x, 0);
  });
});
