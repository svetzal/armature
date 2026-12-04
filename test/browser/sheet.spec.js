const { test, expect } = require('./helpers');

// The sheet example: each tree opens a non-modal sheet beside the list;
// Filters opens a modal sheet with a checkbox and Apply.
const treeSheet = page => page.locator('#example-tree-sheet');
const filters = page => page.locator('#example-filters');
const tree = (page, name) => page.locator(`#example-sheet-${name}`);

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=sheet');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
});

async function press(page, locator, key = 'Enter') {
  await locator.focus();
  await page.keyboard.press(key);
}

test.describe('non-modal sheet', () => {
  test('opens at the inline-end edge, the full height of the viewport', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    const box = await treeSheet(page).boundingBox();
    const viewport = page.viewportSize();
    expect(Math.round(box.x + box.width)).toBe(viewport.width);
    expect(Math.round(box.y)).toBe(0);
    expect(Math.round(box.height)).toBe(viewport.height);
  });

  test('is a dialog named by its title, and not modal', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(page.getByRole('dialog', { name: 'Birch' })).toBeVisible();
    expect(await treeSheet(page).evaluate(el => el.matches(':modal'))).toBe(false);
  });

  test('opening leaves focus where it is', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    await expect(tree(page, 'birch')).toBeFocused();
  });

  test('the page stays usable, and a new selection changes the sheet', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toContainText('Birch is one of');
    await press(page, tree(page, 'cedar'));
    await expect(treeSheet(page)).toContainText('Cedar is one of');
    await expect(tree(page, 'cedar')).toBeFocused();
  });

  test('Escape with focus in the sheet closes it and returns focus', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    await page.locator('#example-tree-sheet-close').focus();
    await page.keyboard.press('Escape');
    await expect(treeSheet(page)).toBeHidden();
    await expect(tree(page, 'birch')).toBeFocused();
  });

  test('Escape with focus outside the sheet leaves it open', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(treeSheet(page)).toBeVisible();
  });

  test('Tab does not wrap inside the sheet', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    const link = treeSheet(page).getByRole('link');
    await link.focus();
    await page.keyboard.press('Tab');
    await expect(link).not.toBeFocused();
    await expect(page.locator('#example-tree-sheet-close')).not.toBeFocused();
  });

  test('Enter on Close closes it and returns focus to its opener', async ({ page }) => {
    await press(page, tree(page, 'alder'));
    await expect(treeSheet(page)).toBeVisible();
    await press(page, page.locator('#example-tree-sheet-close'));
    await expect(treeSheet(page)).toBeHidden();
    await expect(tree(page, 'alder')).toBeFocused();
  });

  test('closing from outside the sheet leaves focus where it is', async ({ page }) => {
    await press(page, tree(page, 'alder'));
    await expect(treeSheet(page)).toBeVisible();
    await page.locator('#example-sheet-filters').focus();
    await page.locator('#example-tree-sheet-close').evaluate(el => el.click());
    await expect(treeSheet(page)).toBeHidden();
    await expect(page.locator('#example-sheet-filters')).toBeFocused();
  });
});

test.describe('modal sheet', () => {
  test('is modal and focuses its first control after the title bar', async ({ page }) => {
    await press(page, page.locator('#example-sheet-filters'));
    await expect(filters(page)).toBeVisible();
    expect(await filters(page).evaluate(el => el.matches(':modal'))).toBe(true);
    await expect(page.getByRole('checkbox', { name: 'Evergreen only' })).toBeFocused();
  });

  test('Tab wraps inside the sheet', async ({ page }) => {
    await press(page, page.locator('#example-sheet-filters'));
    await expect(filters(page)).toBeVisible();
    await filters(page).getByRole('button', { name: 'Apply' }).focus();
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-filters-close')).toBeFocused();
  });

  test('Escape closes it and returns focus to its opener', async ({ page }) => {
    await press(page, page.locator('#example-sheet-filters'));
    await expect(page.getByRole('checkbox', { name: 'Evergreen only' })).toBeFocused();
    await page.keyboard.press('Escape');
    await expect(filters(page)).toBeHidden();
    await expect(page.locator('#example-sheet-filters')).toBeFocused();
  });
});
