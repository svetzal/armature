const { test, expect } = require('./helpers');

const search = page => page.locator('#example-records-toolbar-search');

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=table_inspector');
  await expect(page.locator('.phx-connected').first()).toBeAttached();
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

test.describe('a search with no matches', () => {
  test.beforeEach(async ({ page }) => {
    await search(page).fill('R-001');
    await page.locator('#example-records-table-R-001 button').click();
    await search(page).fill('no match');
    await expect(page.locator('#example-records-no-results')).toBeVisible();
  });

  test('the empty state names the query and offers a named clear action', async ({ page }) => {
    await expect(page.locator('#example-records-no-results')).toContainText('No records match “no match”.');
    await expect(page.locator('#example-records-no-results-clear')).toHaveAccessibleName('Clear search');
  });

  test('clearing from the keyboard returns focus to an empty search input', async ({ page }) => {
    await page.locator('#example-records-no-results-clear').focus();
    await page.keyboard.press('Enter');
    await expect(page.locator('#example-records-toolbar-count')).toHaveText('200 results');
    await expect(page.locator('#example-records-no-results')).toHaveCount(0);
    await expect(search(page)).toBeFocused();
    await expect(search(page)).toHaveValue('');
  });

  test('after clearing, typing searches again', async ({ page }) => {
    await page.locator('#example-records-no-results-clear').focus();
    await page.keyboard.press('Enter');
    await expect(search(page)).toBeFocused();
    await page.keyboard.type('R-173');
    await expect(page.locator('#example-records-toolbar-count')).toHaveText('1 results');
    await expect(page.locator('#example-records-selection')).toHaveText('Selected R-001, Example 037.');
  });

  test('Tab reaches the clear action with a visible focus ring', async ({ page }) => {
    const clear = page.locator('#example-records-no-results-clear');
    await search(page).focus();
    for (let step = 0; step < 6 && !(await clear.evaluate(el => el === document.activeElement)); step++) {
      await page.keyboard.press('Tab');
    }
    await expect(clear).toBeFocused();
    const outline = await clear.evaluate(el => getComputedStyle(el).outlineStyle);
    expect(outline).not.toBe('none');
  });
});

test.describe('list_inspector', () => {
  const listSearch = page => page.locator('#example-list-toolbar-search');

  test.beforeEach(async ({ page }) => {
    await page.goto('/ui?node=list_inspector');
    await expect(page.locator('.phx-connected').first()).toBeAttached();
    await expect(page.locator('#example-list-toolbar-count')).toHaveText('200 results');
  });

  test('the search input has an accessible name', async ({ page }) => {
    await expect(listSearch(page)).toHaveAccessibleName('Search records');
  });

  test('a row is reachable and selectable from the keyboard', async ({ page }) => {
    await listSearch(page).fill('R-173');
    await expect(page.locator('#example-list-toolbar-count')).toHaveText('1 results');
    const row = page.locator('#example-list-item-R-173 button');
    for (let step = 0; step < 6 && !(await row.evaluate(el => el === document.activeElement)); step++) {
      await page.keyboard.press('Tab');
    }
    await expect(row).toBeFocused();
    await expect(row).toHaveAccessibleName('Example 001');
    await expect(row).toHaveAccessibleDescription('R-173 · Group 2');
    const outline = await row.evaluate(el => getComputedStyle(el).outlineStyle);
    expect(outline).not.toBe('none');
    await page.keyboard.press('Enter');
    await expect(row).toHaveAttribute('aria-pressed', 'true');
    await expect(page.locator('#example-list-selection')).toHaveText('Selected R-173, Example 001.');
  });

  test('a selected row uses the selected-row surface and marker bar', async ({ page }) => {
    await listSearch(page).fill('R-173');
    await page.locator('#example-list-item-R-173 button').click();
    const selected = page.locator('#example-list-item-R-173');
    await expect(selected).toHaveClass(/armature-row-selected/);
    const look = await selected.evaluate(el => {
      const probe = document.createElement('span');
      probe.style.background = 'var(--armature-selected)';
      el.appendChild(probe);
      const expected = getComputedStyle(probe).backgroundColor;
      probe.remove();
      const style = getComputedStyle(el);
      return { background: style.backgroundColor, expected, shadow: style.boxShadow };
    });
    expect(look.background).toBe(look.expected);
    expect(look.shadow).toContain('inset');
  });

  test('clearing from the empty state returns focus to the search input', async ({ page }) => {
    await listSearch(page).fill('no match');
    await expect(page.locator('#example-list-no-results')).toContainText('No records match “no match”.');
    await page.locator('#example-list-no-results-clear').focus();
    await page.keyboard.press('Enter');
    await expect(page.locator('#example-list-toolbar-count')).toHaveText('200 results');
    await expect(listSearch(page)).toBeFocused();
    await expect(listSearch(page)).toHaveValue('');
  });
});
