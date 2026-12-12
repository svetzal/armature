const { test, expect, visitLive } = require('./helpers');

// The sheet example: each tree opens a non-modal sheet beside the list;
// Filters opens a modal sheet with a checkbox and Apply.
const treeSheet = page => page.locator('#example-tree-sheet');
const filters = page => page.locator('#example-filters');
const tree = (page, name) => page.locator(`#example-sheet-${name}`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=sheet');
});

async function press(page, locator, key = 'Enter') {
  await locator.focus();
  await page.keyboard.press(key);
}

test.describe('non-modal sheet', () => {
  test('opens at the inline-end edge', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    const box = await treeSheet(page).boundingBox();
    expect(Math.round(box.x + box.width)).toBe(page.viewportSize().width);
  });

  test('fills the height of the viewport', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    const box = await treeSheet(page).boundingBox();
    expect(Math.round(box.y)).toBe(0);
    expect(Math.round(box.height)).toBe(page.viewportSize().height);
  });

  test('is a dialog named by its title', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(page.getByRole('dialog', { name: 'Birch' })).toBeVisible();
  });

  test('is not modal', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    expect(await treeSheet(page).evaluate(el => el.matches(':modal'))).toBe(false);
  });

  test('opening leaves focus where it is', async ({ page }) => {
    await press(page, tree(page, 'birch'));
    await expect(treeSheet(page)).toBeVisible();
    await expect(tree(page, 'birch')).toBeFocused();
  });

  test.describe('a new selection in the page behind it', () => {
    test.beforeEach(async ({ page }) => {
      await press(page, tree(page, 'birch'));
      await expect(treeSheet(page)).toContainText('Birch is one of');
      await press(page, tree(page, 'cedar'));
      await expect(treeSheet(page)).toContainText('Cedar is one of');
    });

    test('changes the sheet', async ({ page }) => {
      await expect(page.getByRole('dialog', { name: 'Cedar' })).toBeVisible();
    });

    test('leaves focus on the control that made it', async ({ page }) => {
      await expect(tree(page, 'cedar')).toBeFocused();
    });
  });

  test.describe('Escape with focus in the sheet', () => {
    test.beforeEach(async ({ page }) => {
      await press(page, tree(page, 'birch'));
      await expect(treeSheet(page)).toBeVisible();
      await page.locator('#example-tree-sheet-close').focus();
      await page.keyboard.press('Escape');
    });

    test('closes it', async ({ page }) => {
      await expect(treeSheet(page)).toBeHidden();
    });

    test('returns focus to its opener', async ({ page }) => {
      await expect(tree(page, 'birch')).toBeFocused();
    });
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

  test.describe('Enter on Close', () => {
    test.beforeEach(async ({ page }) => {
      await press(page, tree(page, 'alder'));
      await expect(treeSheet(page)).toBeVisible();
      await press(page, page.locator('#example-tree-sheet-close'));
    });

    test('closes it', async ({ page }) => {
      await expect(treeSheet(page)).toBeHidden();
    });

    test('returns focus to its opener', async ({ page }) => {
      await expect(tree(page, 'alder')).toBeFocused();
    });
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
  test('is modal', async ({ page }) => {
    await press(page, page.locator('#example-sheet-filters'));
    await expect(filters(page)).toBeVisible();
    expect(await filters(page).evaluate(el => el.matches(':modal'))).toBe(true);
  });

  test('opening focuses its first control after the title bar', async ({ page }) => {
    await press(page, page.locator('#example-sheet-filters'));
    await expect(filters(page)).toBeVisible();
    await expect(page.getByRole('checkbox', { name: 'Evergreen only' })).toBeFocused();
  });

  test('Tab wraps inside the sheet', async ({ page }) => {
    await press(page, page.locator('#example-sheet-filters'));
    await expect(filters(page)).toBeVisible();
    await filters(page).getByRole('button', { name: 'Apply' }).focus();
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-filters-close')).toBeFocused();
  });

  test.describe('Escape', () => {
    test.beforeEach(async ({ page }) => {
      await press(page, page.locator('#example-sheet-filters'));
      await expect(page.getByRole('checkbox', { name: 'Evergreen only' })).toBeFocused();
      await page.keyboard.press('Escape');
    });

    test('closes it', async ({ page }) => {
      await expect(filters(page)).toBeHidden();
    });

    test('returns focus to its opener', async ({ page }) => {
      await expect(page.locator('#example-sheet-filters')).toBeFocused();
    });
  });
});
