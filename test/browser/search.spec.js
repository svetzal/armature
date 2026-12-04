const { test, expect } = require('./helpers');

const search = page => page.locator('#example-records-toolbar-search');

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=table_inspector');
  await expect(page.locator('#example-records-toolbar-count')).toHaveText('200 results');
});

test('the search input has an accessible name', async ({ page }) => {
  await expect(search(page)).toHaveAccessibleName('Search records');
});

test('clearing with the toolbar button returns focus to the search input', async ({ page }) => {
  await search(page).fill('R-001');
  await expect(page.locator('#example-records-toolbar-count')).toHaveText('1 results');
  await page.locator('#example-records-toolbar-clear').click();
  await expect(page.locator('#example-records-toolbar-count')).toHaveText('200 results');
  await expect(search(page)).toBeFocused();
  await expect(search(page)).toHaveValue('');
});
