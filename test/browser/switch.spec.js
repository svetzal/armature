const { test, expect, visitLive, tokenValue } = require('./helpers');

// The field example's switch: "Email me updates" applies at once; "Locked
// setting" is on and disabled.
const toggle = page => page.getByRole('switch', { name: 'Email me updates' });
const locked = page => page.getByRole('switch', { name: 'Locked setting' });
const status = page => page.locator('#example-settings [role=status]');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=field');
});

async function track(locator) {
  return locator.evaluate(el => {
    const style = getComputedStyle(el);
    const box = el.getBoundingClientRect();
    return { width: box.width, height: box.height, background: style.backgroundColor, position: style.backgroundPositionX };
  });
}


test('a switch is named by its label', async ({ page }) => {
  await expect(toggle(page)).toHaveId('example-updates');
});

test('a switch is a native checkbox', async ({ page }) => {
  await expect(toggle(page)).toHaveAttribute('type', 'checkbox');
});

test('a switch is described by its hint', async ({ page }) => {
  await expect(toggle(page)).toHaveAccessibleDescription('Applies at once.');
});

test('a switch that is off is not checked', async ({ page }) => {
  await expect(status(page)).toHaveText('Email updates are off.');
  await expect(toggle(page)).not.toBeChecked();
});

test('Tab reaches the switch', async ({ page }) => {
  await page.locator('#sample-form button[type=submit]').focus();
  await page.keyboard.press('Tab');
  await expect(toggle(page)).toBeFocused();
});

test('Tab skips a disabled switch', async ({ page }) => {
  await toggle(page).focus();
  await expect(toggle(page)).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(toggle(page)).not.toBeFocused();
  await expect(locked(page)).not.toBeFocused();
});

test('Space turns the switch on', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(toggle(page)).toBeChecked();
});

test('Space turns the switch off again', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(toggle(page)).toBeChecked();
  await page.keyboard.press('Space');
  await expect(toggle(page)).not.toBeChecked();
});

test('the setting applies at once', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(status(page)).toHaveText('Email updates are on.');
  await page.keyboard.press('Space');
  await expect(status(page)).toHaveText('Email updates are off.');
});

test('Enter does nothing', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Enter');
  await expect(toggle(page)).not.toBeChecked();
  await expect(status(page)).toHaveText('Email updates are off.');
});

test('a click on the label turns the switch on', async ({ page }) => {
  await page.getByText('Email me updates', { exact: true }).click();
  await expect(toggle(page)).toBeChecked();
  await expect(status(page)).toHaveText('Email updates are on.');
});

test('the label does not change with the state', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(page.getByRole('switch', { name: 'Email me updates' })).toBeChecked();
});

test('the track is twice as wide as it is tall', async ({ page }) => {
  const off = await track(toggle(page));
  expect(off.width).toBeCloseTo(off.height * 2, 0);
});

test('the track turns from recessed to accent', async ({ page }) => {
  const recessed = await tokenValue(page.locator('#example-settings'), 'color', '--armature-recessed');
  const accent = await tokenValue(page.locator('#example-settings'), 'color', '--armature-accent');
  expect((await track(toggle(page))).background).toBe(recessed);
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(status(page)).toHaveText('Email updates are on.');
  expect((await track(toggle(page))).background).toBe(accent);
});

test('the thumb moves from start to end', async ({ page }) => {
  expect((await track(toggle(page))).position).toBe('0%');
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(status(page)).toHaveText('Email updates are on.');
  expect((await track(toggle(page))).position).toBe('100%');
});

test('the switch row meets the target size', async ({ page }) => {
  const row = await page.locator('#example-updates').locator('..').boundingBox();
  expect(row.height).toBeGreaterThanOrEqual(24);
});

test('a disabled switch stays on', async ({ page }) => {
  await expect(locked(page)).toBeDisabled();
  await expect(locked(page)).toBeChecked();
});

test('a disabled switch is dashed', async ({ page }) => {
  expect(await locked(page).evaluate(el => getComputedStyle(el).borderStyle)).toBe('dashed');
});
