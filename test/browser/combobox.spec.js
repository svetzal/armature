const { test, expect, overlayShadow, visitLive, tokenValue } = require('./helpers');

// The UX contract's Combobox field, on the combobox example: twelve
// customers, filtered on the server by name or email. Nothing is chosen at
// first. "a" matches all twelve customers by name or email, "ar" three (Barbara
// Liskov, Hedy Lamarr, Margaret Hamilton) and "hop" one, Grace Hopper.
const input = page => page.getByRole('combobox', { name: 'Customer' });
const listbox = page => page.getByRole('listbox', { name: 'Customer' });
// The options in the popup, whether it is open or closed.
const options = page => page.locator('#example-customer-listbox > [role=option]');
const hidden = page => page.locator('#example-customer-value');
const status = page => page.locator('#example-customer-chosen');
const clearButton = page => page.locator('#example-customer-clear');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=combobox');
});

async function activeOption(page) {
  const id = await input(page).getAttribute('aria-activedescendant');
  if (!id) return null;
  return page.locator(`#${id}`).getAttribute('data-label');
}

async function selected(page) {
  return options(page).evaluateAll(all => all.filter(o => o.getAttribute('aria-selected') === 'true').map(o => o.dataset.label));
}

async function optionLabels(page) {
  return options(page).evaluateAll(all => all.map(o => o.dataset.label));
}

async function type(page, words) {
  await input(page).focus();
  await page.keyboard.type(words);
}

// Waits until the server has answered the words typed so far.
async function filtered(page, count) {
  await expect(options(page)).toHaveCount(count);
}

async function choose(page, name) {
  await type(page, name);
  await filtered(page, 1);
  await page.keyboard.press('ArrowDown');
  await page.keyboard.press('Enter');
  await expect(hidden(page)).not.toHaveValue('');
  await expect(status(page)).toHaveText(`Customer: ${name}.`);
}

test.describe('semantics', () => {
  test('the input is a combobox named by the field', async ({ page }) => {
    await expect(page.locator('#example-customer')).toHaveRole('combobox');
    await expect(page.locator('#example-customer')).toHaveAccessibleName('Customer');
  });

  test('the input is described by the field', async ({ page }) => {
    await expect(input(page)).toHaveAccessibleDescription('Search by name or email.');
  });

  test('the input has list autocomplete', async ({ page }) => {
    await expect(input(page)).toHaveAttribute('aria-autocomplete', 'list');
  });

  test('the input controls the list of options', async ({ page }) => {
    await expect(input(page)).toHaveAttribute('aria-controls', 'example-customer-listbox');
  });

  test('the popup starts closed', async ({ page }) => {
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(listbox(page)).toBeHidden();
  });

  test("an option's name starts with its words", async ({ page }) => {
    await input(page).click();
    await expect(listbox(page)).toBeVisible();
    await expect(options(page).first()).toHaveAccessibleName(/^Ada Lovelace/);
  });

  test('an option is described by its detail', async ({ page }) => {
    await input(page).click();
    await expect(listbox(page)).toBeVisible();
    const ada = page.getByRole('option', { name: 'Ada Lovelace' });
    await expect(ada).toHaveAccessibleDescription('ada@example.com');
  });

  test('the clear button is named Clear', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await expect(clearButton(page)).toBeVisible();
    await expect(clearButton(page)).toHaveAccessibleName('Clear');
  });

  test('the clear button is not a Tab stop', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await expect(clearButton(page)).toBeVisible();
    await expect(clearButton(page)).toHaveAttribute('tabindex', '-1');
  });
});

test.describe('opening', () => {
  test('focus arriving by Tab does not open the popup', async ({ page }) => {
    await page.locator('#catalogue-usage, body').first().focus();
    await input(page).focus();
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(listbox(page)).toBeHidden();
  });

  test('a click in the input opens the popup with no option in visual focus', async ({ page }) => {
    await input(page).click();
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
    await expect(listbox(page)).toBeVisible();
    expect(await activeOption(page)).toBeNull();
  });

  test('typing opens the popup', async ({ page }) => {
    await type(page, 'gr');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
  });

  test('typing shows the options the application gives for the words', async ({ page }) => {
    await type(page, 'gr');
    await filtered(page, 1);
    await expect(options(page)).toHaveAttribute('data-label', 'Grace Hopper');
  });
});

test.describe('keys', () => {
  test.describe('arrows from a closed popup of three options', () => {
    test.beforeEach(async ({ page }) => {
      await type(page, 'ar');
      await filtered(page, 3);
      await page.keyboard.press('Escape');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    });

    test('Down opens the popup on the first option', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
      const labels = await optionLabels(page);
      expect(await activeOption(page)).toBe(labels[0]);
      expect(await selected(page)).toEqual([labels[0]]);
    });

    test('Down moves to the next option', async ({ page }) => {
      const labels = await optionLabels(page);
      await page.keyboard.press('ArrowDown');
      for (const label of [labels[1], labels[2]]) {
        await page.keyboard.press('ArrowDown');
        expect(await activeOption(page)).toBe(label);
      }
    });

    test('Down wraps from the last option to the first', async ({ page }) => {
      const labels = await optionLabels(page);
      await page.keyboard.press('ArrowUp');
      expect(await activeOption(page)).toBe(labels[2]);
      await page.keyboard.press('ArrowDown');
      expect(await activeOption(page)).toBe(labels[0]);
    });

    test('Down keeps focus in the input', async ({ page }) => {
      for (let step = 0; step < 4; step++) await page.keyboard.press('ArrowDown');
      expect(await activeOption(page)).not.toBeNull();
      await expect(input(page)).toBeFocused();
    });

    test('Up opens the popup on the last option', async ({ page }) => {
      const labels = await optionLabels(page);
      await page.keyboard.press('ArrowUp');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
      expect(await activeOption(page)).toBe(labels[2]);
    });

    test('Up moves to the previous option', async ({ page }) => {
      const labels = await optionLabels(page);
      await page.keyboard.press('ArrowUp');
      for (const label of [labels[1], labels[0]]) {
        await page.keyboard.press('ArrowUp');
        expect(await activeOption(page)).toBe(label);
      }
    });

    test('Up wraps from the first option to the last', async ({ page }) => {
      const labels = await optionLabels(page);
      await page.keyboard.press('ArrowDown');
      expect(await activeOption(page)).toBe(labels[0]);
      await page.keyboard.press('ArrowUp');
      expect(await activeOption(page)).toBe(labels[2]);
    });
  });

  test('visual focus changes neither the words nor the value', async ({ page }) => {
    await type(page, 'ar');
    await filtered(page, 3);
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await expect(input(page)).toHaveValue('ar');
    await expect(hidden(page)).toHaveValue('');
  });

  test('Alt+Down opens the popup with no option in visual focus', async ({ page }) => {
    await input(page).focus();
    await page.keyboard.press('Alt+ArrowDown');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
    expect(await activeOption(page)).toBeNull();
  });

  test.describe('Alt+Up with an option in visual focus', () => {
    test.beforeEach(async ({ page }) => {
      await input(page).focus();
      await page.keyboard.press('Alt+ArrowDown');
      await page.keyboard.press('ArrowDown');
      expect(await activeOption(page)).toBe('Ada Lovelace');
      await page.keyboard.press('Alt+ArrowUp');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    });

    test('closes the popup', async ({ page }) => {
      await expect(listbox(page)).toBeHidden();
    });

    test('chooses nothing', async ({ page }) => {
      await expect(hidden(page)).toHaveValue('');
    });

    test('clears the visual focus', async ({ page }) => {
      expect(await activeOption(page)).toBeNull();
    });
  });

  test.describe('Enter with an option in visual focus', () => {
    test.beforeEach(async ({ page }) => {
      await type(page, 'hop');
      await filtered(page, 1);
      await page.keyboard.press('ArrowDown');
      await page.keyboard.press('Enter');
    });

    test('chooses the option', async ({ page }) => {
      await expect(hidden(page)).toHaveValue('8');
      await expect(status(page)).toHaveText('Customer: Grace Hopper.');
    });

    test("shows the option's words in the input", async ({ page }) => {
      await expect(input(page)).toHaveValue('Grace Hopper');
    });

    test('closes the popup', async ({ page }) => {
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    });

    test('keeps focus in the input', async ({ page }) => {
      await expect(status(page)).toHaveText('Customer: Grace Hopper.');
      await expect(input(page)).toBeFocused();
    });
  });

  test.describe('Enter with no option in visual focus', () => {
    test.beforeEach(async ({ page }) => {
      await type(page, 'hop');
      await filtered(page, 1);
      await page.keyboard.press('Enter');
    });

    test('closes the popup', async ({ page }) => {
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    });

    test('chooses nothing', async ({ page }) => {
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
      await expect(hidden(page)).toHaveValue('');
    });

    test('keeps the typed words', async ({ page }) => {
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
      await expect(input(page)).toHaveValue('hop');
    });
  });

  test.describe('Enter in a form', () => {
    const submits = page => page.evaluate(() => Number(sessionStorage.getItem('armatureSubmits')));

    // The example form has phx-change and no phx-submit, so LiveView submits
    // it natively and the page navigates. The submits are counted in session
    // storage, which outlives that navigation, and the test waits for the
    // navigation instead of racing it.
    test.beforeEach(async ({ page }) => {
      await page.evaluate(() => {
        sessionStorage.setItem('armatureSubmits', '0');
        document.addEventListener('submit', event => {
          if (event.target.id === 'example-customer-form') {
            sessionStorage.setItem('armatureSubmits', String(Number(sessionStorage.getItem('armatureSubmits')) + 1));
          }
        }, true);
      });
      await type(page, 'hop');
      await filtered(page, 1);
    });

    test('does not submit the form while the popup is open', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
      expect(await submits(page)).toBe(0);
    });

    test('submits the form while the popup is closed', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
      await Promise.all([page.waitForURL(/customer_id=/), page.keyboard.press('Enter')]);
      expect(await submits(page)).toBe(1);
    });
  });

  test.describe('Escape with the words of a choice edited', () => {
    test.beforeEach(async ({ page }) => {
      await choose(page, 'Grace Hopper');
      await page.keyboard.press('Backspace');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
      await page.keyboard.press('Escape');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    });

    test('closes the popup', async ({ page }) => {
      await expect(listbox(page)).toBeHidden();
    });

    test('keeps the words', async ({ page }) => {
      await expect(input(page)).toHaveValue('Grace Hoppe');
    });

    test('keeps the choice', async ({ page }) => {
      await expect(hidden(page)).toHaveValue('8');
    });

    test('empties the input on the second press', async ({ page }) => {
      await page.keyboard.press('Escape');
      await expect(input(page)).toHaveValue('');
    });

    test('clears the choice on the second press', async ({ page }) => {
      await page.keyboard.press('Escape');
      await expect(hidden(page)).toHaveValue('');
      await expect(status(page)).toHaveText('No customer yet.');
    });
  });

  for (const [key, position] of [['Home', 0], ['End', 2], ['ArrowLeft', 1], ['ArrowRight', 2]]) {
    test.describe(`${key} with an option in visual focus`, () => {
      test.beforeEach(async ({ page }) => {
        await type(page, 'ar');
        await filtered(page, 3);
        await page.keyboard.press('ArrowDown');
        expect(await activeOption(page)).not.toBeNull();
        await page.keyboard.press(key);
      });

      test(`${key} moves the text cursor`, async ({ page }) => {
        const caret = await input(page).evaluate(el => el.selectionStart);
        expect(caret).toBe(position);
      });

      test(`${key} returns visual focus to the input`, async ({ page }) => {
        expect(await activeOption(page)).toBeNull();
        expect(await selected(page)).toEqual([]);
      });

      test(`${key} leaves the popup open`, async ({ page }) => {
        expect(await activeOption(page)).toBeNull();
        await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
      });
    });
  }

  test('typing returns visual focus to the input', async ({ page }) => {
    await type(page, 'a');
    await filtered(page, 12);
    await page.keyboard.press('ArrowDown');
    await page.keyboard.type('r');
    expect(await activeOption(page)).toBeNull();
    await filtered(page, 3);
    expect(await activeOption(page)).toBeNull();
  });

  for (const [key, words, count] of [['Backspace', 'a', 12], ['Delete', 'r', 9]]) {
    test.describe(`${key} with an option in visual focus`, () => {
      test.beforeEach(async ({ page }) => {
        await type(page, 'ar');
        await filtered(page, 3);
        if (key === 'Delete') await page.keyboard.press('Home');
        await page.keyboard.press('ArrowDown');
        expect(await activeOption(page)).not.toBeNull();
        await page.keyboard.press(key);
      });

      test(`${key} edits the words`, async ({ page }) => {
        await expect(input(page)).toHaveValue(words);
      });

      test(`${key} returns visual focus to the input`, async ({ page }) => {
        expect(await activeOption(page)).toBeNull();
      });

      test(`${key} asks for new options`, async ({ page }) => {
        await filtered(page, count);
      });

      test(`${key} leaves the popup open`, async ({ page }) => {
        await filtered(page, count);
        await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
      });
    });
  }

  // Escape is consumed only when it acts, so a dialog around the combobox
  // sees it otherwise.
  test.describe('Escape seen around the combobox', () => {
    const seen = page => page.evaluate(() => window.escapesSeen);

    test.beforeEach(async ({ page }) => {
      await page.locator('#example-customer-form').evaluate(form => {
        window.escapesSeen = 0;
        form.addEventListener('keydown', event => {
          if (event.key === 'Escape') window.escapesSeen += 1;
        });
      });
      await type(page, 'hop');
      await filtered(page, 1);
      await page.keyboard.press('Escape');
      await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    });

    test('an Escape that closes the popup is consumed', async ({ page }) => {
      expect(await seen(page)).toBe(0);
    });

    test('an Escape that empties the input is consumed', async ({ page }) => {
      await page.keyboard.press('Escape');
      await expect(input(page)).toHaveValue('');
      expect(await seen(page)).toBe(0);
    });

    test('an Escape with nothing to do is passed on', async ({ page }) => {
      await page.keyboard.press('Escape');
      await expect(input(page)).toHaveValue('');
      await page.keyboard.press('Escape');
      expect(await seen(page)).toBe(1);
    });
  });

  for (const key of ['Tab', 'Shift+Tab']) {
    test.describe(`${key} with an option in visual focus`, () => {
      test.beforeEach(async ({ page }) => {
        await type(page, 'hop');
        await filtered(page, 1);
        await page.keyboard.press('ArrowDown');
        await page.keyboard.press(key);
        await expect(input(page)).not.toBeFocused();
      });

      test(`${key} moves focus out of the combobox`, async ({ page }) => {
        await expect(page.locator('#example-customer-combobox :focus')).toHaveCount(0);
      });

      test(`${key} closes the popup`, async ({ page }) => {
        await expect(listbox(page)).toBeHidden();
      });

      test(`${key} chooses nothing`, async ({ page }) => {
        await expect(listbox(page)).toBeHidden();
        await expect(hidden(page)).toHaveValue('');
      });

      test(`${key} drops the words that were not chosen`, async ({ page }) => {
        await expect(input(page)).toHaveValue('');
      });
    });
  }

  test('the clear button is passed over by Tab', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await page.keyboard.press('Tab');
    await expect(clearButton(page)).not.toBeFocused();
    await expect(input(page)).not.toBeFocused();
  });
});

test.describe('leaving the field', () => {
  test('typed words that were not chosen give way to the chosen option', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await page.keyboard.press('Control+a');
    await page.keyboard.type('Ada');
    await page.keyboard.press('Tab');
    await expect(input(page)).toHaveValue('Grace Hopper');
    await expect(hidden(page)).toHaveValue('8');
  });

  test('an emptied input clears the choice', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await input(page).fill('');
    await page.keyboard.press('Tab');
    await expect(hidden(page)).toHaveValue('');
    await expect(status(page)).toHaveText('No customer yet.');
  });

  test('a click outside closes the popup as leaving does', async ({ page }) => {
    await type(page, 'hop');
    await filtered(page, 1);
    await page.locator('#example-customer-chosen').click();
    await expect(listbox(page)).toBeHidden();
    await expect(input(page)).toHaveValue('');
  });
});

test.describe('pointer', () => {
  test.describe('a click on an option', () => {
    test.beforeEach(async ({ page }) => {
      await type(page, 'lam');
      await filtered(page, 1);
      await page.getByRole('option', { name: 'Hedy Lamarr' }).click();
    });

    test('chooses the option', async ({ page }) => {
      await expect(hidden(page)).toHaveValue('9');
    });

    test("shows the option's words in the input", async ({ page }) => {
      await expect(input(page)).toHaveValue('Hedy Lamarr');
    });

    test('keeps focus in the input', async ({ page }) => {
      await expect(hidden(page)).toHaveValue('9');
      await expect(input(page)).toBeFocused();
    });

    test('closes the popup', async ({ page }) => {
      await expect(listbox(page)).toBeHidden();
    });
  });

  test.describe('the clear button after a choice', () => {
    test.beforeEach(async ({ page }) => {
      await choose(page, 'Grace Hopper');
      await expect(clearButton(page)).toBeVisible();
    });

    test('empties the input', async ({ page }) => {
      await clearButton(page).click();
      await expect(input(page)).toHaveValue('');
    });

    test('clears the choice', async ({ page }) => {
      await clearButton(page).click();
      await expect(hidden(page)).toHaveValue('');
    });

    test('closes an open popup', async ({ page }) => {
      await page.keyboard.press('Backspace');
      await expect(listbox(page)).toBeVisible();
      await clearButton(page).click();
      await expect(listbox(page)).toBeHidden();
    });

    test('leaves a closed popup closed', async ({ page }) => {
      await clearButton(page).click();
      await expect(input(page)).toHaveValue('');
      await expect(listbox(page)).toBeHidden();
    });

    test('focuses the input', async ({ page }) => {
      await clearButton(page).click();
      await expect(input(page)).toHaveValue('');
      await expect(input(page)).toBeFocused();
    });

    test('hides once the field is empty', async ({ page }) => {
      await clearButton(page).click();
      await expect(clearButton(page)).toBeHidden();
    });
  });

  test('the clear button shows while the input has words or a choice', async ({ page }) => {
    await expect(clearButton(page)).toBeHidden();
    await type(page, 'x');
    await expect(clearButton(page)).toBeVisible();
  });
});

test.describe('results', () => {
  test('no matches shows "No matches" in place of the options', async ({ page }) => {
    await type(page, 'zz');
    await filtered(page, 0);
    await expect(page.locator('#example-customer-popup')).toContainText('No matches');
  });

  test('no matches leaves the popup open', async ({ page }) => {
    await type(page, 'zz');
    await filtered(page, 0);
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
  });

  test('a polite status announces the count each time new options show', async ({ page }) => {
    const region = page.locator('#example-customer-combobox > [role=status]');
    await type(page, 'hop');
    await filtered(page, 1);
    await expect(region).toHaveText('1 result');
    await page.keyboard.press('Backspace');
    await page.keyboard.press('Backspace');
    await filtered(page, 6);
    await expect(region).toHaveText('6 results');
    await page.keyboard.type('zz');
    await filtered(page, 0);
    await expect(region).toHaveText('No matches');
  });

  test('new options clear the visual focus', async ({ page }) => {
    await type(page, 'h');
    await filtered(page, 6);
    await page.keyboard.press('ArrowDown');
    expect(await activeOption(page)).not.toBeNull();
    await page.keyboard.type('op');
    await filtered(page, 1);
    expect(await activeOption(page)).toBeNull();
  });

  // Base and small text at the line height, with the small space above and
  // below.
  test('a row with a detail is two lines tall', async ({ page }) => {
    await input(page).click();
    await filtered(page, 12);
    const scope = page.locator('#example-customer-combobox');
    const px = async token => parseFloat(await tokenValue(scope, 'width', token));
    const lineHeight = parseFloat(await scope.evaluate(el => getComputedStyle(document.documentElement).getPropertyValue('--armature-line-height')));
    const expected = Math.max(await px('--armature-target-size'), (await px('--armature-text-base') + await px('--armature-text-small')) * lineHeight + 2 * await px('--armature-space-1'));
    expect((await options(page).first().boundingBox()).height).toBeCloseTo(expected, 0);
  });

  test('a row without a detail is one line tall', async ({ page }) => {
    await page.locator('#example-customer-listbox').evaluate(list => {
      list.querySelectorAll('.armature-combobox-detail').forEach(detail => detail.remove());
    });
    await input(page).click();
    const scope = page.locator('#example-customer-combobox');
    const px = async token => parseFloat(await tokenValue(scope, 'width', token));
    const lineHeight = parseFloat(await scope.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue('--armature-line-height')));
    const row = Math.max(await px('--armature-target-size'), await px('--armature-text-base') * lineHeight + 2 * await px('--armature-space-1'));
    expect((await options(page).first().boundingBox()).height).toBeCloseTo(row, 0);
    expect(await listbox(page).evaluate(el => el.clientHeight)).toBeCloseTo(row * 8, 0);
  });

  test('up to eight options show before the list scrolls', async ({ page }) => {
    await input(page).click();
    await filtered(page, 12);
    const { scroll, client } = await listbox(page).evaluate(el => ({ scroll: el.scrollHeight, client: el.clientHeight }));
    expect(scroll).toBeGreaterThan(client);
    const row = (await options(page).first().boundingBox()).height;
    expect(client).toBeCloseTo(row * 8, 0);
    await expect(options(page)).toHaveCount(12);
  });

  test('visual focus scrolls into view', async ({ page }) => {
    await input(page).click();
    await filtered(page, 12);
    await page.keyboard.press('ArrowUp');
    const last = await options(page).last().boundingBox();
    const box = await listbox(page).boundingBox();
    expect(last.y + last.height).toBeLessThanOrEqual(box.y + box.height + 0.5);
  });
});

test.describe('appearance', () => {
  for (const scheme of ['light', 'dark']) {
    test.describe(`the open popup in ${scheme}`, () => {
      const combobox = page => page.locator('#example-customer-combobox');

      test.beforeEach(async ({ page }) => {
        await page.emulateMedia({ colorScheme: scheme });
        await type(page, 'a');
        await filtered(page, 12);
      });

      test(`the popup is an overlay surface in ${scheme}`, async ({ page }) => {
        const scope = combobox(page);
        const popup = page.locator('#example-customer-popup');
        await expect(popup).toHaveCSS('background-color', await tokenValue(scope, 'color', '--armature-paper'));
        await expect(popup).toHaveCSS('border-top-color', await tokenValue(scope, 'color', '--armature-line'));
        await expect(popup).toHaveCSS('border-top-left-radius', await tokenValue(scope, 'width', '--armature-radius-panel'));
        await expect(popup).toHaveCSS('box-shadow', await overlayShadow(scope));
      });

      test(`an option has ink words in ${scheme}`, async ({ page }) => {
        await expect(options(page).first()).toHaveCSS('color', await tokenValue(combobox(page), 'color', '--armature-ink'));
      });

      test(`an option has the contract's inline padding in ${scheme}`, async ({ page }) => {
        await expect(options(page).first()).toHaveCSS('padding-left', await tokenValue(combobox(page), 'width', '--armature-space-3'));
      });

      test(`an option's detail is small muted text in ${scheme}`, async ({ page }) => {
        const scope = combobox(page);
        const detail = options(page).first().locator('.armature-combobox-detail');
        await expect(detail).toHaveCSS('color', await tokenValue(scope, 'color', '--armature-muted'));
        await expect(detail).toHaveCSS('font-size', await tokenValue(scope, 'font-size', '--armature-text-small'));
      });

      test(`the option in visual focus has the selected surface in ${scheme}`, async ({ page }) => {
        await page.keyboard.press('ArrowDown');
        await expect(options(page).first()).toHaveCSS('background-color', await tokenValue(combobox(page), 'color', '--armature-selected'));
      });

      test(`an option is at least the target size tall in ${scheme}`, async ({ page }) => {
        const target = parseFloat(await tokenValue(combobox(page), 'height', '--armature-target-size'));
        expect((await options(page).first().boundingBox()).height).toBeGreaterThanOrEqual(target);
      });

      test(`the words for no matches are muted in ${scheme}`, async ({ page }) => {
        await page.keyboard.type('zz');
        await filtered(page, 0);
        await expect(page.locator('.armature-combobox-empty')).toHaveCSS('color', await tokenValue(combobox(page), 'color', '--armature-muted'));
      });
    });
  }

  test.describe('the place of the open popup', () => {
    const boxes = async page => ({
      field: await input(page).boundingBox(),
      popup: await page.locator('#example-customer-popup').boundingBox(),
    });

    test.beforeEach(async ({ page }) => {
      await input(page).click();
      await expect(listbox(page)).toBeVisible();
    });

    test('the popup opens the small space below the input', async ({ page }) => {
      const space = parseFloat(await tokenValue(page.locator('#example-customer-combobox'), 'width', '--armature-space-1'));
      const { field, popup } = await boxes(page);
      expect(popup.y - (field.y + field.height)).toBeCloseTo(space, 0);
    });

    test("the popup aligns to the input's inline start", async ({ page }) => {
      const { field, popup } = await boxes(page);
      expect(popup.x).toBeCloseTo(field.x, 0);
    });

    test('the popup is at least as wide as the input', async ({ page }) => {
      const { field, popup } = await boxes(page);
      expect(popup.width).toBeGreaterThanOrEqual(field.width - 0.5);
    });
  });

  test("the clear button sits at the input's inline end", async ({ page }) => {
    await type(page, 'x');
    const field = await input(page).boundingBox();
    const clear = await clearButton(page).boundingBox();
    expect(clear.x).toBeGreaterThanOrEqual(field.x + field.width);
  });

  test("the clear button sits in the input's row", async ({ page }) => {
    await type(page, 'x');
    const field = await input(page).boundingBox();
    const clear = await clearButton(page).boundingBox();
    expect(Math.abs((clear.y + clear.height / 2) - (field.y + field.height / 2))).toBeLessThan(1);
  });
});
