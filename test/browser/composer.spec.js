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
  test('a multi-line text box named by its label and described by the hint; Send is a submit button', async ({ page }) => {
    const named = page.getByRole('textbox', { name: 'Message to Ada Lovelace' });
    expect(await named.evaluate(el => el.tagName)).toBe('TEXTAREA');
    await expect(named).toHaveAccessibleDescription('Enter sends. Shift+Enter starts a new line.');
    const button = page.getByRole('button', { name: 'Send' });
    await expect(button).toHaveAttribute('type', 'submit');
    expect(await button.evaluate(el => el.form && el.form.id)).toBe('example-compose-form');
  });

  test('a refused message is described by the hint, then its error', async ({ page }) => {
    await write(page, '/help');
    await box(page).press('Enter');
    await expect(page.locator('#compose_text-errors')).toContainText('Commands are not available here.');
    await expect(box(page)).toHaveAccessibleDescription(/^Enter sends\. Shift\+Enter starts a new line\.\s*Commands are not available here\./);
    await expect(box(page)).toHaveAttribute('aria-invalid', 'true');
  });
});

test.describe('keys', () => {
  test('Enter sends; the box empties and keeps focus', async ({ page }) => {
    await write(page, 'Thursday works.');
    await box(page).press('Enter');
    await expect(taken(page)).toHaveCount(1);
    await expect(taken(page).first()).toContainText('Thursday works.');
    await expect(box(page)).toHaveValue('');
    await expect(box(page)).toBeFocused();
  });

  test('Ctrl+Enter and Cmd+Enter send too', async ({ page }) => {
    await write(page, 'One');
    await box(page).press('Control+Enter');
    await expect(taken(page)).toHaveCount(1);
    await write(page, 'Two');
    await box(page).press('Meta+Enter');
    await expect(taken(page)).toHaveCount(2);
    await expect(box(page)).toHaveValue('');
  });

  test('Shift+Enter and Alt+Enter start a new line and send nothing', async ({ page }) => {
    await box(page).focus();
    await page.keyboard.type('a');
    await page.keyboard.press('Shift+Enter');
    await page.keyboard.type('b');
    await page.keyboard.press('Alt+Enter');
    await page.keyboard.type('c');
    await expect(box(page)).toHaveValue('a\nb\nc');
    await expect(taken(page)).toHaveCount(0);
  });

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

  test('Enter with only spaces does nothing: no message, no new line', async ({ page }) => {
    await countSubmits(page);
    await write(page, '   ');
    await box(page).press('Enter');
    await expect(box(page)).toHaveValue('   ');
    await box(page).evaluate(el => el.value = '');
    await box(page).press('Enter');
    await expect(box(page)).toHaveValue('');
    await expect(taken(page)).toHaveCount(0);
    expect(await submits(page)).toBe(0);
  });

  test('while Send is disabled Enter does nothing and the words stay; once enabled it sends', async ({ page }) => {
    await write(page, 'After the reply');
    await waiting(page, true);
    await countSubmits(page);
    await expect(box(page)).toHaveValue('After the reply');
    await box(page).press('Enter');
    await expect(box(page)).toHaveValue('After the reply');
    await expect(taken(page)).toHaveCount(0);
    expect(await submits(page)).toBe(0);
    await waiting(page, false);
    await box(page).press('Enter');
    await expect(taken(page)).toHaveCount(1);
    await expect(box(page)).toHaveValue('');
  });

  test('Tab moves from the text area to Send', async ({ page }) => {
    await box(page).focus();
    await page.keyboard.press('Tab');
    await expect(send(page)).toBeFocused();
  });
});

test.describe('behaviour', () => {
  test('a click on Send sends; the box empties and focus returns to it', async ({ page }) => {
    await write(page, 'Sent by click');
    await send(page).click();
    await expect(taken(page)).toHaveCount(1);
    await expect(box(page)).toHaveValue('');
    await expect(box(page)).toBeFocused();
  });

  test('a refused message keeps its words and focus', async ({ page }) => {
    await write(page, '/help');
    await box(page).press('Enter');
    await expect(page.locator('#compose_text-errors')).toBeVisible();
    await expect(box(page)).toHaveValue('/help');
    await expect(box(page)).toBeFocused();
    await expect(taken(page)).toHaveCount(0);
  });

  test('a message taken while focus is elsewhere empties the box and leaves focus where it is', async ({ page }) => {
    await write(page, 'From elsewhere');
    const toggle = page.getByRole('switch', { name: 'A reply is on its way' });
    await toggle.focus();
    await page.locator('#example-compose-form').evaluate(form => form.requestSubmit(document.getElementById('compose_text-send')));
    await expect(taken(page)).toHaveCount(1);
    await expect(box(page)).toHaveValue('');
    await expect(toggle).toBeFocused();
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
