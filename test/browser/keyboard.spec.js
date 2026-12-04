const { test, expect } = require('./helpers');

// Keys documented in the guide's keyboard table that no component-specific
// spec presses: the skip links and the pagination buttons.

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=table_inspector');
  await expect(page.locator('.phx-connected').first()).toBeAttached();
  await expect(page.locator('#example-records-toolbar-count')).toHaveText('200 results');
});

test('Enter on the shell skip link moves focus to the page heading', async ({ page }) => {
  await page.locator('.armature-skip-link').first().focus();
  await page.keyboard.press('Enter');
  await expect(page.locator('main h1')).toBeFocused();
});

test('Enter on the inspector skip link moves focus to the inspector', async ({ page }) => {
  await page.locator('#example-records a[href="#example-records-inspector"]').focus();
  await page.keyboard.press('Enter');
  await expect(page.locator('#example-records-inspector')).toBeFocused();
});

test.describe('pagination', () => {
  const range = page => page.locator('#example-records-pagination-range');
  const previous = page => page.locator('#example-records-pagination-previous');
  const next = page => page.locator('#example-records-pagination-next');

  test('Enter on Next shows the next page and keeps focus', async ({ page }) => {
    await next(page).focus();
    await page.keyboard.press('Enter');
    await expect(range(page)).toHaveText('26–50 of 200');
    await expect(next(page)).toBeFocused();
  });

  test('Space on Previous shows the previous page', async ({ page }) => {
    await next(page).click();
    await expect(range(page)).toHaveText('26–50 of 200');
    await previous(page).focus();
    await page.keyboard.press('Space');
    await expect(range(page)).toHaveText('1–25 of 200');
  });

  test('Tab skips Previous on the first page', async ({ page }) => {
    await expect(previous(page)).toBeDisabled();
    await page.locator('#example-records-pagination-size').focus();
    await page.keyboard.press('Tab');
    await expect(next(page)).toBeFocused();
  });
});
