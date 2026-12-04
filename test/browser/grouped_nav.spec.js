const { test, expect } = require('./helpers');

// Below 760px the catalogue's component navigation is a native select with a
// Go button. Changing the select must not navigate; Go and Enter do.
const picker = page => page.locator('#catalogue-components-choice');
const go = page => page.locator('#catalogue-components-go');

test.beforeEach(async ({ page }) => {
  await page.setViewportSize({ width: 600, height: 900 });
  await page.goto('/ui?node=table_inspector');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
  await expect(picker(page)).toBeVisible();
});

// On Windows an arrow key on a closed select changes its value and fires
// change. Chromium on macOS opens the list instead, so the test fires the
// same input and change events directly.
test('changing the closed select does not navigate', async ({ page }) => {
  await picker(page).selectOption('/ui?node=list_inspector');
  // A later server round trip proves no navigation event went before it.
  await page.locator('#catalogue-theme-dark').check();
  await expect(page.locator('[data-armature-theme="dark"]')).toBeAttached();
  await expect(page).toHaveURL(/node=table_inspector/);
  await expect(picker(page)).toHaveValue('/ui?node=list_inspector');
});

test('Go opens the chosen page', async ({ page }) => {
  await picker(page).selectOption('/ui?node=list_inspector');
  await go(page).click();
  await expect(page).toHaveURL(/node=list_inspector/);
});

test('Go keeps focus after opening the page', async ({ page }) => {
  await picker(page).selectOption('/ui?node=list_inspector');
  await go(page).focus();
  await page.keyboard.press('Enter');
  await expect(page).toHaveURL(/node=list_inspector/);
  await expect(go(page)).toBeFocused();
});

test('Enter in the select opens the chosen page', async ({ page }) => {
  await picker(page).selectOption('/ui?node=list_inspector');
  await picker(page).focus();
  await page.keyboard.press('Enter');
  await expect(page).toHaveURL(/node=list_inspector/);
  await expect(picker(page)).toBeFocused();
});
