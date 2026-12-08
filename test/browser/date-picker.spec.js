const { test, expect, overlayShadow, visitLive, tokenValue } = require('./helpers');

// The date picker example: a "Due date" field in a form whose change event
// the application echoes in a status, today 18 March 2027, and days from
// 5 March to 20 June 2027 enabled.
const field = page => page.locator('#example-due');
const button = page => page.locator('#example-due-open');
const dialog = page => page.locator('#example-due-dialog');
const heading = page => page.locator('#example-due-calendar-heading');
const status = page => page.locator('#example-due-status');
const day = (page, iso) => page.locator(`#example-due-calendar-grid [data-date="${iso}"]`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=date_picker');
});

async function open(page, key = 'Enter') {
  await button(page).focus();
  await page.keyboard.press(key);
  await expect(dialog(page)).toBeVisible();
  // The dialog opens on the next task and the hook then moves focus in.
  await expect(dialog(page).locator(':focus')).toHaveCount(1);
}

test.describe('semantics', () => {
  test('the button and the modal dialog are both named Choose date', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Choose date' })).toHaveAttribute('aria-haspopup', 'dialog');
    await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
    await open(page);
    await expect(page.getByRole('dialog', { name: 'Choose date' })).toHaveAttribute('aria-modal', 'true');
    await expect(button(page)).toHaveAttribute('aria-expanded', 'true');
  });

  test("the input keeps its native type and bounds, without the browser's picker indicator", async ({ page }) => {
    await expect(field(page)).toHaveAttribute('type', 'date');
    await expect(field(page)).toHaveAttribute('min', '2027-03-05');
    await expect(field(page)).toHaveAttribute('max', '2027-06-20');
    // The indicator is the "Show date picker" button in Chromium's tree.
    const cdp = await page.context().newCDPSession(page);
    const { nodes } = await cdp.send('Accessibility.getFullAXTree');
    const names = nodes.filter(node => node.role && node.role.value === 'button').map(node => node.name && node.name.value);
    expect(names).toContain('Choose date');
    expect(names).not.toContain('Show date picker');
  });

  test('the input sits at the control height', async ({ page }) => {
    const { height, minHeight } = await field(page).evaluate(el => ({
      height: `${el.getBoundingClientRect().height}px`,
      minHeight: getComputedStyle(el).minHeight,
    }));
    expect(height).toBe(minHeight);
  });

  test('the button is the Tab stop after the input', async ({ page }) => {
    await field(page).focus();
    for (let part = 0; part < 3; part++) await page.keyboard.press('Tab');
    await expect(button(page)).toBeFocused();
  });
});

test.describe('opening', () => {
  for (const key of ['Enter', ' ']) {
    test(`${key === ' ' ? 'Space' : key} opens the dialog with focus on today`, async ({ page }) => {
      await open(page, key);
      await expect(day(page, '2027-03-18')).toBeFocused();
    });
  }

  test('a click opens the dialog below the input, aligned to its start', async ({ page }) => {
    await button(page).click();
    await expect(day(page, '2027-03-18')).toBeFocused();
    const input = await field(page).boundingBox();
    const panel = await dialog(page).boundingBox();
    expect(panel.y).toBeGreaterThanOrEqual(input.y + input.height);
    expect(panel.x).toBeCloseTo(input.x, 0);
  });

  for (const scheme of ['light', 'dark']) {
    test(`the dialog sits the small space below the input and casts the overlay shadow, in ${scheme}`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme });
      await button(page).click();
      await expect(dialog(page)).toBeVisible();
      const scope = page.locator('#example-due-picker');
      const space = parseFloat(await tokenValue(scope, 'width', '--armature-space-1'));
      const input = await field(page).boundingBox();
      const panel = await dialog(page).boundingBox();
      expect(panel.y - (input.y + input.height)).toBeCloseTo(space, 0);
      await expect(dialog(page)).toHaveCSS('box-shadow', await overlayShadow(scope));
    });
  }

  test("focus goes to the input's date, in its month", async ({ page }) => {
    await field(page).fill('2027-05-09');
    await expect(status(page)).toHaveText('Due: 2027-05-09.');
    await open(page);
    await expect(heading(page)).toHaveText('May 2027');
    await expect(day(page, '2027-05-09')).toBeFocused();
  });
});

test.describe('bounds', () => {
  test("an input date past max opens the month of max, with focus on max", async ({ page }) => {
    await field(page).fill('2027-09-09');
    await expect(status(page)).toHaveText('Due: 2027-09-09.');
    await open(page);
    await expect(heading(page)).toHaveText('June 2027');
    await expect(day(page, '2027-06-20')).toBeFocused();
    await expect(page.locator('#example-due-calendar-next')).toHaveAttribute('aria-disabled', 'true');
  });

  test('Shift+Page Down in the dialog stops at max', async ({ page }) => {
    await open(page);
    await page.keyboard.press('Shift+PageDown');
    await expect(heading(page)).toHaveText('June 2027');
    await expect(day(page, '2027-06-20')).toBeFocused();
  });
});

test.describe('choosing', () => {
  for (const key of ['Enter', ' ']) {
    test(`${key === ' ' ? 'Space' : key} on a day fills the input, closes the dialog and returns focus to the button`, async ({ page }) => {
      await open(page);
      await page.keyboard.press('ArrowRight');
      await page.keyboard.press(key);
      await expect(dialog(page)).toBeHidden();
      await expect(field(page)).toHaveValue('2027-03-19');
      await expect(status(page)).toHaveText('Due: 2027-03-19.');
      await expect(button(page)).toBeFocused();
      await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
    });
  }

  test('the empty input is muted, and a chosen date stays ink after the redraw', async ({ page }) => {
    const scope = field(page).locator('..');
    const muted = await tokenValue(scope, 'color', '--armature-muted');
    const ink = await tokenValue(scope, 'color', '--armature-ink');
    await expect(field(page)).toHaveCSS('color', muted);
    await open(page);
    await page.keyboard.press('Enter');
    await expect(status(page)).toHaveText('Due: 2027-03-18.');
    await expect(field(page)).toHaveCSS('color', ink);
  });

  test('a click on a day fills the input', async ({ page }) => {
    await button(page).click();
    await day(page, '2027-03-24').click();
    await expect(dialog(page)).toBeHidden();
    await expect(status(page)).toHaveText('Due: 2027-03-24.');
  });

  test('a disabled day does nothing', async ({ page }) => {
    await open(page);
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('ArrowUp');
    await expect(day(page, '2027-03-04')).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(dialog(page)).toBeVisible();
    await expect(field(page)).toHaveValue('');
  });

  test('Page Down inside the dialog shows the next month, and a day there can be chosen', async ({ page }) => {
    await open(page);
    await page.keyboard.press('PageDown');
    await expect(heading(page)).toHaveText('April 2027');
    await expect(day(page, '2027-04-18')).toBeFocused();
    await expect(dialog(page)).toBeVisible();
    await page.keyboard.press('Enter');
    await expect(status(page)).toHaveText('Due: 2027-04-18.');
  });
});

test.describe('closing', () => {
  test('Escape closes without a change and returns focus to the button', async ({ page }) => {
    await open(page);
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('Escape');
    await expect(dialog(page)).toBeHidden();
    await expect(button(page)).toBeFocused();
    await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(field(page)).toHaveValue('');
  });

  test('a click outside closes it', async ({ page }) => {
    await open(page);
    await page.locator('#example-due-status').click();
    await expect(dialog(page)).toBeHidden();
    await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
  });
});

test.describe('Tab', () => {
  test('Tab and Shift+Tab wrap inside the dialog', async ({ page }) => {
    await open(page);
    const previous = page.locator('#example-due-calendar-previous');
    const next = page.locator('#example-due-calendar-next');
    await page.keyboard.press('Tab');
    await expect(previous).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(next).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(day(page, '2027-03-18')).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(next).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(previous).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(day(page, '2027-03-18')).toBeFocused();
  });

  test('the month buttons keep focus and the dialog open', async ({ page }) => {
    await open(page);
    await page.keyboard.press('Shift+Tab');
    await page.keyboard.press('Enter');
    await expect(heading(page)).toHaveText('April 2027');
    await expect(page.locator('#example-due-calendar-next')).toBeFocused();
    await expect(dialog(page)).toBeVisible();
  });
});
