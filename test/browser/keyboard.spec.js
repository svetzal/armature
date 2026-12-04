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

  test('Tab reaches Previous on the first page, marked disabled', async ({ page }) => {
    await expect(previous(page)).toHaveAttribute('aria-disabled', 'true');
    await page.locator('#example-records-pagination-size').focus();
    await page.keyboard.press('Tab');
    await expect(previous(page)).toBeFocused();
  });

  test.describe('onto the last page', () => {
    // "Group 2" lists 50 records: two pages of 25.
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-records-toolbar-search').fill('Group 2');
      await expect(page.locator('#example-records-toolbar-count')).toHaveText('50 results');
      await next(page).focus();
      await page.keyboard.press('Enter');
      await expect(range(page)).toHaveText('26–50 of 50');
    });

    test('Next keeps focus', async ({ page }) => {
      await expect(next(page)).toHaveAttribute('aria-disabled', 'true');
      await expect(next(page)).toBeFocused();
    });

    test('Enter on the disabled Next does nothing', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(range(page)).toHaveText('26–50 of 50');
      await expect(next(page)).toBeFocused();
    });

    test('Space on the disabled Next does nothing', async ({ page }) => {
      await page.keyboard.press('Space');
      await expect(range(page)).toHaveText('26–50 of 50');
      await expect(next(page)).toBeFocused();
    });

    test('the disabled Next keeps the disabled look', async ({ page }) => {
      const border = await next(page).evaluate(el => getComputedStyle(el).borderTopStyle);
      expect(border).toBe('dashed');
    });
  });
});
