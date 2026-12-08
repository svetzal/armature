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
  test('the input is a closed combobox with list autocomplete, named and described by the field', async ({ page }) => {
    await expect(input(page)).toHaveAttribute('aria-autocomplete', 'list');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(input(page)).toHaveAttribute('aria-controls', 'example-customer-listbox');
    await expect(input(page)).toHaveAccessibleDescription('Search by name or email.');
    await expect(listbox(page)).toBeHidden();
  });

  test("each option is named by its words and described by its detail", async ({ page }) => {
    await input(page).click();
    await expect(listbox(page)).toBeVisible();
    const ada = page.getByRole('option', { name: 'Ada Lovelace' });
    await expect(ada).toHaveAccessibleDescription('ada@example.com');
  });

  test('the clear button is named Clear and is not a Tab stop', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await expect(clearButton(page)).toBeVisible();
    await expect(clearButton(page)).toHaveAccessibleName('Clear');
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

  test('typing opens the popup and shows the options the application gives for the words', async ({ page }) => {
    await type(page, 'gr');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
    await filtered(page, 1);
    await expect(options(page)).toHaveAttribute('data-label', 'Grace Hopper');
  });
});

test.describe('keys', () => {
  test('Down on a closed popup opens it on the first option; Down moves on and wraps', async ({ page }) => {
    await type(page, 'ar');
    await filtered(page, 3);
    await page.keyboard.press('Escape');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await page.keyboard.press('ArrowDown');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
    const labels = await options(page).evaluateAll(all => all.map(o => o.dataset.label));
    expect(await activeOption(page)).toBe(labels[0]);
    expect(await selected(page)).toEqual([labels[0]]);
    for (const label of [labels[1], labels[2], labels[0]]) {
      await page.keyboard.press('ArrowDown');
      expect(await activeOption(page)).toBe(label);
    }
    await expect(input(page)).toBeFocused();
  });

  test('Up on a closed popup opens it on the last option; Up moves back and wraps', async ({ page }) => {
    await type(page, 'ar');
    await filtered(page, 3);
    await page.keyboard.press('Escape');
    const labels = await options(page).evaluateAll(all => all.map(o => o.dataset.label));
    await page.keyboard.press('ArrowUp');
    expect(await activeOption(page)).toBe(labels[2]);
    for (const label of [labels[1], labels[0], labels[2]]) {
      await page.keyboard.press('ArrowUp');
      expect(await activeOption(page)).toBe(label);
    }
  });

  test('visual focus changes neither the words nor the value', async ({ page }) => {
    await type(page, 'ar');
    await filtered(page, 3);
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await expect(input(page)).toHaveValue('ar');
    await expect(hidden(page)).toHaveValue('');
  });

  test('Alt+Down opens the popup with no option in visual focus, and Alt+Up closes it without choosing', async ({ page }) => {
    await input(page).focus();
    await page.keyboard.press('Alt+ArrowDown');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
    expect(await activeOption(page)).toBeNull();
    await page.keyboard.press('ArrowDown');
    expect(await activeOption(page)).toBe('Ada Lovelace');
    await page.keyboard.press('Alt+ArrowUp');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(hidden(page)).toHaveValue('');
    expect(await activeOption(page)).toBeNull();
  });

  test('Enter chooses the option in visual focus: the input shows its words, the popup closes, focus stays', async ({ page }) => {
    await type(page, 'hop');
    await filtered(page, 1);
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Enter');
    await expect(input(page)).toHaveValue('Grace Hopper');
    await expect(hidden(page)).toHaveValue('8');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(input(page)).toBeFocused();
    await expect(status(page)).toHaveText('Customer: Grace Hopper.');
  });

  test('Enter with no option in visual focus closes the popup and chooses nothing', async ({ page }) => {
    await type(page, 'hop');
    await filtered(page, 1);
    await page.keyboard.press('Enter');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(hidden(page)).toHaveValue('');
    await expect(input(page)).toHaveValue('hop');
  });

  test('Enter never submits the form while the popup is open, and does with it closed', async ({ page }) => {
    // The example form has phx-change and no phx-submit, so LiveView submits
    // it natively and the page navigates. The submits are counted in session
    // storage, which outlives that navigation, and the test waits for the
    // navigation instead of racing it.
    await page.evaluate(() => {
      sessionStorage.setItem('armatureSubmits', '0');
      document.addEventListener('submit', event => {
        if (event.target.id === 'example-customer-form') {
          sessionStorage.setItem('armatureSubmits', String(Number(sessionStorage.getItem('armatureSubmits')) + 1));
        }
      }, true);
    });
    const submits = () => page.evaluate(() => Number(sessionStorage.getItem('armatureSubmits')));
    await type(page, 'hop');
    await filtered(page, 1);
    await page.keyboard.press('Enter');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    expect(await submits()).toBe(0);
    await Promise.all([page.waitForURL(/customer_id=/), page.keyboard.press('Enter')]);
    expect(await submits()).toBe(1);
  });

  test('Escape closes the popup and keeps the words; a second Escape empties the input and clears the choice', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await page.keyboard.press('Backspace');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
    await page.keyboard.press('Escape');
    await expect(input(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(input(page)).toHaveValue('Grace Hoppe');
    await expect(hidden(page)).toHaveValue('8');
    await page.keyboard.press('Escape');
    await expect(input(page)).toHaveValue('');
    await expect(hidden(page)).toHaveValue('');
    await expect(status(page)).toHaveText('No customer yet.');
  });

  for (const key of ['Home', 'End', 'ArrowLeft', 'ArrowRight']) {
    test(`${key} moves the text cursor and returns visual focus to the input`, async ({ page }) => {
      await type(page, 'ar');
      await filtered(page, 3);
      await page.keyboard.press('ArrowDown');
      expect(await activeOption(page)).not.toBeNull();
      await page.keyboard.press(key);
      expect(await activeOption(page)).toBeNull();
      expect(await selected(page)).toEqual([]);
      const caret = await input(page).evaluate(el => el.selectionStart);
      expect(caret).toBe({ Home: 0, End: 2, ArrowLeft: 1, ArrowRight: 2 }[key]);
      await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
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

  for (const key of ['Backspace', 'Delete']) {
    test(`${key} edits the words, returns visual focus to the input and asks for new options`, async ({ page }) => {
      await type(page, 'ar');
      await filtered(page, 3);
      if (key === 'Delete') await page.keyboard.press('Home');
      await page.keyboard.press('ArrowDown');
      expect(await activeOption(page)).not.toBeNull();
      await page.keyboard.press(key);
      expect(await activeOption(page)).toBeNull();
      await expect(input(page)).toHaveValue(key === 'Delete' ? 'r' : 'a');
      await filtered(page, key === 'Delete' ? 9 : 12);
      await expect(input(page)).toHaveAttribute('aria-expanded', 'true');
    });
  }

  test('Escape is consumed only when it acts, so a dialog around the combobox sees it otherwise', async ({ page }) => {
    await page.locator('#example-customer-form').evaluate(form => {
      window.escapesSeen = 0;
      form.addEventListener('keydown', event => {
        if (event.key === 'Escape') window.escapesSeen += 1;
      });
    });
    const seen = () => page.evaluate(() => window.escapesSeen);
    await type(page, 'hop');
    await filtered(page, 1);
    await page.keyboard.press('Escape');
    expect(await seen()).toBe(0);
    await page.keyboard.press('Escape');
    await expect(input(page)).toHaveValue('');
    expect(await seen()).toBe(0);
    await page.keyboard.press('Escape');
    expect(await seen()).toBe(1);
  });

  test('Tab closes the popup without choosing and moves on', async ({ page }) => {
    await type(page, 'hop');
    await filtered(page, 1);
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Tab');
    await expect(input(page)).not.toBeFocused();
    await expect(listbox(page)).toBeHidden();
    await expect(hidden(page)).toHaveValue('');
    await expect(input(page)).toHaveValue('');
  });

  test('Shift+Tab closes the popup without choosing too', async ({ page }) => {
    await type(page, 'hop');
    await filtered(page, 1);
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Shift+Tab');
    await expect(input(page)).not.toBeFocused();
    await expect(listbox(page)).toBeHidden();
    await expect(hidden(page)).toHaveValue('');
  });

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
  test('a click on an option chooses it and keeps focus in the input', async ({ page }) => {
    await type(page, 'lam');
    await filtered(page, 1);
    await page.getByRole('option', { name: 'Hedy Lamarr' }).click();
    await expect(input(page)).toHaveValue('Hedy Lamarr');
    await expect(hidden(page)).toHaveValue('9');
    await expect(input(page)).toBeFocused();
    await expect(listbox(page)).toBeHidden();
  });

  test('the clear button empties the input, clears the choice, closes the popup and focuses the input', async ({ page }) => {
    await choose(page, 'Grace Hopper');
    await expect(clearButton(page)).toBeVisible();
    await clearButton(page).click();
    await expect(input(page)).toHaveValue('');
    await expect(hidden(page)).toHaveValue('');
    await expect(input(page)).toBeFocused();
    await expect(listbox(page)).toBeHidden();
    await expect(clearButton(page)).toBeHidden();
  });

  test('the clear button shows while the input has words or a choice', async ({ page }) => {
    await expect(clearButton(page)).toBeHidden();
    await type(page, 'x');
    await expect(clearButton(page)).toBeVisible();
  });
});

test.describe('results', () => {
  test('no matches shows "No matches" in place of the options, and the popup stays open', async ({ page }) => {
    await type(page, 'zz');
    await filtered(page, 0);
    await expect(page.locator('#example-customer-popup')).toContainText('No matches');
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

  test('a row with a detail is two lines tall: base and small text at the line height, with the small space above and below', async ({ page }) => {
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

  test('up to eight options show before the list scrolls, and visual focus scrolls into view', async ({ page }) => {
    await input(page).click();
    await filtered(page, 12);
    const list = listbox(page);
    const { scroll, client } = await list.evaluate(el => ({ scroll: el.scrollHeight, client: el.clientHeight }));
    expect(scroll).toBeGreaterThan(client);
    const row = (await options(page).first().boundingBox()).height;
    expect(client).toBeCloseTo(row * 8, 0);
    await expect(options(page)).toHaveCount(12);
    await page.keyboard.press('ArrowUp');
    const last = await options(page).last().boundingBox();
    const box = await list.boundingBox();
    expect(last.y + last.height).toBeLessThanOrEqual(box.y + box.height + 0.5);
  });
});

test.describe('appearance', () => {
  for (const scheme of ['light', 'dark']) {
    test(`the popup and its options use the contract's tokens in ${scheme}`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme });
      const popup = page.locator('#example-customer-popup');
      await type(page, 'a');
      await filtered(page, 12);
      const scope = page.locator('#example-customer-combobox');
      await expect(popup).toHaveCSS('background-color', await tokenValue(scope, 'color', '--armature-paper'));
      await expect(popup).toHaveCSS('border-top-color', await tokenValue(scope, 'color', '--armature-line'));
      await expect(popup).toHaveCSS('border-top-left-radius', await tokenValue(scope, 'width', '--armature-radius-panel'));
      await expect(popup).toHaveCSS('box-shadow', await overlayShadow(scope));
      const option = options(page).first();
      await expect(option).toHaveCSS('color', await tokenValue(scope, 'color', '--armature-ink'));
      await expect(option).toHaveCSS('padding-left', await tokenValue(scope, 'width', '--armature-space-3'));
      await expect(option.locator('.armature-combobox-detail')).toHaveCSS('color', await tokenValue(scope, 'color', '--armature-muted'));
      await expect(option.locator('.armature-combobox-detail')).toHaveCSS('font-size', await tokenValue(scope, 'font-size', '--armature-text-small'));
      await page.keyboard.press('ArrowDown');
      await expect(option).toHaveCSS('background-color', await tokenValue(scope, 'color', '--armature-selected'));
      const target = parseFloat(await tokenValue(scope, 'height', '--armature-target-size'));
      expect((await option.boundingBox()).height).toBeGreaterThanOrEqual(target);
      await page.keyboard.type('zz');
      await filtered(page, 0);
      await expect(page.locator('.armature-combobox-empty')).toHaveCSS('color', await tokenValue(scope, 'color', '--armature-muted'));
    });
  }

  test('the popup opens below the input, aligned to its inline start and at least as wide', async ({ page }) => {
    await input(page).click();
    const scope = page.locator('#example-customer-combobox');
    const space = parseFloat(await tokenValue(scope, 'width', '--armature-space-1'));
    const field = await input(page).boundingBox();
    const popup = await page.locator('#example-customer-popup').boundingBox();
    expect(popup.y - (field.y + field.height)).toBeCloseTo(space, 0);
    expect(popup.x).toBeCloseTo(field.x, 0);
    expect(popup.width).toBeGreaterThanOrEqual(field.width - 0.5);
  });

  test('the clear button sits at the input\'s inline end, in its row', async ({ page }) => {
    await type(page, 'x');
    const field = await input(page).boundingBox();
    const clear = await clearButton(page).boundingBox();
    expect(clear.x).toBeGreaterThanOrEqual(field.x + field.width);
    expect(Math.abs((clear.y + clear.height / 2) - (field.y + field.height / 2))).toBeLessThan(1);
  });
});
