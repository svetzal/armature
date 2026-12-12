const { test, expect } = require('./helpers');

// The checkbox field in the fixtures page: "Include record".
const box = page => page.getByRole('checkbox', { name: 'Include record' });

test.beforeEach(async ({ page }) => {
  await page.goto('/fixtures');
});

test('Tab reaches the checkbox', async ({ page }) => {
  // The disabled field between them is not a Tab stop.
  await page.locator('#invalid').focus();
  await page.keyboard.press('Tab');
  await expect(box(page)).toBeFocused();
});

test('Space checks the box', async ({ page }) => {
  await box(page).focus();
  await page.keyboard.press('Space');
  await expect(box(page)).toBeChecked();
});

test('Space unchecks a checked box', async ({ page }) => {
  await box(page).focus();
  await page.keyboard.press('Space');
  await expect(box(page)).toBeChecked();
  await page.keyboard.press('Space');
  await expect(box(page)).not.toBeChecked();
});

test('a click on the label checks the box', async ({ page }) => {
  await page.getByText('Include record', { exact: true }).click();
  await expect(box(page)).toBeChecked();
});

test('a focused box shows a visible focus ring', async ({ page }) => {
  await box(page).focus();
  await page.keyboard.press('Space');
  await page.keyboard.press('Space');
  const outline = await box(page).evaluate(el => getComputedStyle(el).outlineStyle);
  expect(outline).not.toBe('none');
});
