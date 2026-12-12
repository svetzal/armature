const { test, expect, visitLive } = require('./helpers');

// The table_inspector example is a selectable, sortable data_table: a grid.
// Its columns are Identifier (plain text), Name (the row-label button) and
// Score. "Group 2" lists 50 records by name: Example 001 (R-173), Example
// 005 (R-065), Example 009 (R-157), ... The initial selection, R-200, is in
// Group 1, so it is not listed after narrowing.
const grid = page => page.locator('#example-records-table');
const search = page => page.locator('#example-records-toolbar-search');
const row = (page, id) => page.locator(`#example-records-table-${id}`);
const cell = (page, id, column) => row(page, id).locator('td').nth(column);
const label = (page, id) => row(page, id).locator('button');
const header = (page, column) => grid(page).locator('thead th').nth(column);
const selection = page => page.locator('#example-records-selection');
const focusInGrid = page => page.evaluate(() =>
  document.querySelector('#example-records-table').contains(document.activeElement));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=table_inspector');
  await expect(page.locator('#example-records-toolbar-count')).toHaveText('200 results');
});

async function narrow(page) {
  await search(page).fill('Group 2');
  await expect(page.locator('#example-records-toolbar-count')).toHaveText('50 results');
  await expect(row(page, 'R-173')).toBeVisible();
}

async function tabIntoGrid(page) {
  await search(page).focus();
  for (let step = 0; step < 4; step++) {
    await page.keyboard.press('Tab');
    if (await focusInGrid(page)) return;
  }
  throw new Error('Tab did not reach the grid');
}

test.describe('roles', () => {
  test('the table is a grid named by its caption', async ({ page }) => {
    await expect(page.getByRole('grid', { name: 'Synthetic records' })).toBeVisible();
  });

  test('the header cells are column headers', async ({ page }) => {
    await expect(grid(page).getByRole('columnheader')).toHaveCount(3);
  });

  test('the body cells are grid cells', async ({ page }) => {
    await narrow(page);
    await expect(row(page, 'R-173').getByRole('gridcell')).toHaveCount(3);
  });

  test('the selected row is marked selected', async ({ page }) => {
    await expect(row(page, 'R-200')).toHaveAttribute('aria-selected', 'true');
    await expect(grid(page).locator('tbody tr[aria-selected="true"]')).toHaveCount(1);
  });

  test('the sorted header reports its direction', async ({ page }) => {
    await expect(header(page, 1)).toHaveAttribute('aria-sort', 'ascending');
  });
});

test.describe('tab stop', () => {
  test('the grid is one tab stop', async ({ page }) => {
    await narrow(page);
    await expect(grid(page).locator('[tabindex="0"]')).toHaveCount(1);
  });

  test('Tab enters the grid on the first data cell when no selected row is shown', async ({ page }) => {
    await narrow(page);
    await tabIntoGrid(page);
    await expect(cell(page, 'R-173', 0)).toBeFocused();
  });

  test('Tab enters the grid on the selected row', async ({ page }) => {
    await narrow(page);
    await label(page, 'R-065').click();
    await expect(selection(page)).toHaveText('Selected R-065, Example 005.');
    // A search with no results removes the grid, so it comes back with no
    // remembered cell.
    await search(page).fill('no match');
    await expect(grid(page)).toHaveCount(0);
    await narrow(page);
    await tabIntoGrid(page);
    await expect(cell(page, 'R-065', 0)).toBeFocused();
  });

  test('Tab returns to the cell focused last', async ({ page }) => {
    await narrow(page);
    await tabIntoGrid(page);
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('ArrowRight');
    await expect(cell(page, 'R-173', 2)).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    expect(await focusInGrid(page)).toBe(false);
    await page.keyboard.press('Tab');
    await expect(cell(page, 'R-173', 2)).toBeFocused();
  });

  test('Tab leaves the grid for the pagination controls', async ({ page }) => {
    await narrow(page);
    await tabIntoGrid(page);
    await page.keyboard.press('Tab');
    expect(await focusInGrid(page)).toBe(false);
    const inPagination = await page.evaluate(() =>
      document.querySelector('#example-records-pagination').contains(document.activeElement));
    expect(inPagination).toBe(true);
  });

  test('a focused cell shows a visible focus ring', async ({ page }) => {
    await narrow(page);
    await tabIntoGrid(page);
    const outline = await cell(page, 'R-173', 0).evaluate(el => getComputedStyle(el).outlineStyle);
    expect(outline).not.toBe('none');
  });
});

test.describe('movement', () => {
  test.beforeEach(async ({ page }) => {
    await narrow(page);
    await tabIntoGrid(page);
  });

  test('Right moves to the next cell in the row', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('ArrowRight');
    await expect(cell(page, 'R-173', 2)).toBeFocused();
  });

  test('Left moves to the previous cell in the row', async ({ page }) => {
    await page.keyboard.press('End');
    await page.keyboard.press('ArrowLeft');
    await expect(label(page, 'R-173')).toBeFocused();
  });

  test('a cell holding only a button gives focus to the button', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await expect(label(page, 'R-173')).toBeFocused();
  });

  test('Down moves to the same column in the next row', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await expect(cell(page, 'R-065', 0)).toBeFocused();
  });

  test('Up moves to the same column in the previous row', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowUp');
    await expect(cell(page, 'R-065', 0)).toBeFocused();
  });

  test('End goes to the last cell in the row', async ({ page }) => {
    await page.keyboard.press('End');
    await expect(cell(page, 'R-173', 2)).toBeFocused();
  });

  test('Home goes to the first cell in the row', async ({ page }) => {
    await page.keyboard.press('End');
    await expect(cell(page, 'R-173', 2)).toBeFocused();
    await page.keyboard.press('Home');
    await expect(cell(page, 'R-173', 0)).toBeFocused();
  });

  test('Ctrl+End goes to the last cell in the grid', async ({ page }) => {
    await page.keyboard.press('Control+End');
    const last = grid(page).locator('tbody tr').last().locator('td').last();
    await expect(last).toBeFocused();
    await expect(last).toBeInViewport();
  });

  test('Ctrl+Home goes to the first cell in the grid', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Control+Home');
    await expect(header(page, 0)).toBeFocused();
  });

  test('the arrows do not wrap at the edges', async ({ page }) => {
    await page.keyboard.press('ArrowLeft');
    await expect(cell(page, 'R-173', 0)).toBeFocused();
    await page.keyboard.press('End');
    await page.keyboard.press('ArrowRight');
    await expect(cell(page, 'R-173', 2)).toBeFocused();
    await page.keyboard.press('Control+End');
    const last = grid(page).locator('tbody tr').last();
    await page.keyboard.press('ArrowDown');
    await expect(last.locator('td').last()).toBeFocused();
  });

  test('a cell moved to far down scrolls into view', async ({ page }) => {
    for (let step = 0; step < 20; step++) await page.keyboard.press('ArrowDown');
    const focused = grid(page).locator('tbody tr').nth(20).locator('td').first();
    await expect(focused).toBeFocused();
    await expect(focused).toBeInViewport();
  });
});

test.describe('selection', () => {
  test.beforeEach(async ({ page }) => {
    await narrow(page);
    await tabIntoGrid(page);
  });

  test('Down selects the row it moves to', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await expect(row(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
    await expect(selection(page)).toHaveText('Selected R-065, Example 005.');
    await expect(page.locator('#example-records-inspector #example-selected-record')).toContainText('R-065');
  });

  test('Up selects the row it moves to', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await expect(row(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
    await page.keyboard.press('ArrowUp');
    await expect(row(page, 'R-173')).toHaveAttribute('aria-selected', 'true');
  });

  // Each key is pressed last, and lands focus on the column given.
  for (const [key, presses, column] of [
    ['Right', ['ArrowRight', 'ArrowRight'], 2],
    ['Left', ['ArrowRight', 'ArrowRight', 'ArrowLeft', 'ArrowLeft'], 0],
    ['End', ['End'], 2],
    ['Home', ['End', 'Home'], 0],
  ]) {
    test(`${key} leaves the selection alone`, async ({ page }) => {
      for (const press of presses) await page.keyboard.press(press);
      await expect(cell(page, 'R-173', column)).toBeFocused();
      await expect(row(page, 'R-173')).toHaveAttribute('aria-selected', 'false');
      await expect(selection(page)).toHaveText('Selected R-200, Example 000.');
    });
  }

  test('Ctrl+End selects the last row', async ({ page }) => {
    await page.keyboard.press('Control+End');
    await expect(grid(page).locator('tbody tr').last()).toHaveAttribute('aria-selected', 'true');
  });

  test('the header row leaves the selection alone', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await expect(row(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
    await page.keyboard.press('Control+Home');
    await expect(header(page, 0)).toBeFocused();
    await expect(row(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
  });

  test('Enter on a plain cell selects its row', async ({ page }) => {
    await page.keyboard.press('Enter');
    await expect(row(page, 'R-173')).toHaveAttribute('aria-selected', 'true');
  });

  test('Space on a plain cell selects its row', async ({ page }) => {
    await page.keyboard.press('Space');
    await expect(row(page, 'R-173')).toHaveAttribute('aria-selected', 'true');
  });

  test('Enter on the row label selects its row', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('Enter');
    await expect(row(page, 'R-173')).toHaveAttribute('aria-selected', 'true');
  });

  test('focus stays on the moved-to cell across the re-render', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await expect(selection(page)).toHaveText('Selected R-065, Example 005.');
    await expect(cell(page, 'R-065', 0)).toBeFocused();
    await expect(cell(page, 'R-065', 0)).toHaveAttribute('tabindex', '0');
  });

  test('rapid arrows leave only the focused row selected', async ({ page }) => {
    for (let step = 0; step < 3; step++) await page.keyboard.press('ArrowDown');
    await expect(cell(page, 'R-049', 0)).toBeFocused();
    await expect(row(page, 'R-049')).toHaveAttribute('aria-selected', 'true');
    await expect(grid(page).locator('tbody tr[aria-selected="true"]')).toHaveCount(1);
  });
});

test.describe('sorting from the header row', () => {
  const sortButton = (page, column) => header(page, column).locator('button');

  test.beforeEach(async ({ page }) => {
    await narrow(page);
    await tabIntoGrid(page);
    await page.keyboard.press('ArrowUp');
    await expect(header(page, 0)).toBeFocused();
    await page.keyboard.press('ArrowRight');
  });

  test('the arrows reach a sort button', async ({ page }) => {
    await expect(sortButton(page, 1)).toBeFocused();
  });

  test('Enter sorts by the column of the header', async ({ page }) => {
    await page.keyboard.press('Enter');
    await expect(header(page, 1)).toHaveAttribute('aria-sort', 'descending');
  });

  test('Enter keeps focus on the header it sorts by', async ({ page }) => {
    await page.keyboard.press('Enter');
    await expect(header(page, 1)).toHaveAttribute('aria-sort', 'descending');
    await expect(sortButton(page, 1)).toBeFocused();
  });

  test('Space sorts by the column of the header', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('Space');
    await expect(header(page, 2)).toHaveAttribute('aria-sort', 'ascending');
  });

  test('Space keeps focus on the header it sorts by', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('Space');
    await expect(header(page, 2)).toHaveAttribute('aria-sort', 'ascending');
    await expect(sortButton(page, 2)).toBeFocused();
  });

  test('a header without sorting is reached as a cell', async ({ page }) => {
    await page.keyboard.press('ArrowLeft');
    await expect(header(page, 0)).toBeFocused();
  });
});
