const { test, expect, visitLive } = require('./helpers');

// The data_table example's last table takes its rows from a LiveView stream:
// six records, sorted by name, R-001 selected. By name they run R-006
// (Example 022), R-001 (037), R-002 (074), R-003 (111), R-004 (148) and
// R-005 (185). The body also holds a hidden marker row, which LiveView may
// place first or last; the keys pass over it either way.
const grid = page => page.locator('#example-stream-table');
const row = (page, id) => page.locator(`#example_stream_records-${id}`);
const cell = (page, id, column) => row(page, id).locator('td').nth(column);
const label = (page, id) => row(page, id).locator('button');
const header = (page, column) => grid(page).locator('thead th').nth(column);
const empty = page => page.locator('#example-stream-table-empty');
const bodyIds = page => grid(page).locator('tbody tr:not([hidden])').evaluateAll(rows => rows.map(r => r.id));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=data_table');
  await expect(row(page, 'R-006')).toBeVisible();
});

async function tabIntoGrid(page) {
  await page.locator('#example-stream-restore').focus();
  await page.keyboard.press('Tab');
}

test('the stream table is a grid named by its caption', async ({ page }) => {
  await expect(page.getByRole('grid', { name: 'Streamed records' })).toBeVisible();
});

test('rows arrive in the order streamed', async ({ page }) => {
  expect(await bodyIds(page)).toEqual(
    ['R-006', 'R-001', 'R-002', 'R-003', 'R-004', 'R-005'].map(id => `example_stream_records-${id}`)
  );
});

test('the empty words stay hidden while rows remain', async ({ page }) => {
  await expect(empty(page)).toBeHidden();
});

test('Tab enters the grid on the selected row', async ({ page }) => {
  await tabIntoGrid(page);
  await expect(label(page, 'R-001')).toBeFocused();
});

test('Down moves focus to the next row', async ({ page }) => {
  await tabIntoGrid(page);
  await page.keyboard.press('ArrowDown');
  await expect(label(page, 'R-002')).toBeFocused();
});

test('Down selects the row it moves to', async ({ page }) => {
  await tabIntoGrid(page);
  await page.keyboard.press('ArrowDown');
  await expect(row(page, 'R-002')).toHaveAttribute('aria-selected', 'true');
  await expect(row(page, 'R-001')).toHaveAttribute('aria-selected', 'false');
});

test('Down from a heading lands on the first streamed row', async ({ page }) => {
  await tabIntoGrid(page);
  await page.keyboard.press('Control+Home');
  await expect(header(page, 0).locator('button')).toBeFocused();
  await page.keyboard.press('ArrowDown');
  await expect(label(page, 'R-006')).toBeFocused();
});

test('Ctrl+End reaches the last streamed cell', async ({ page }) => {
  await tabIntoGrid(page);
  await page.keyboard.press('Control+End');
  await expect(cell(page, 'R-005', 1)).toBeFocused();
});

test.describe('Enter on a sort heading', () => {
  test.beforeEach(async ({ page }) => {
    await tabIntoGrid(page);
    await page.keyboard.press('Control+Home');
    await page.keyboard.press('Enter');
    await expect.poll(() => bodyIds(page)).toEqual(
      ['R-005', 'R-004', 'R-003', 'R-002', 'R-001', 'R-006'].map(id => `example_stream_records-${id}`)
    );
  });

  test('re-streams the rows in the order it reports', async ({ page }) => {
    await expect(header(page, 0)).toHaveAttribute('aria-sort', 'descending');
  });

  test('keeps focus', async ({ page }) => {
    await expect(header(page, 0).locator('button')).toBeFocused();
  });
});

test('a click on a row selects it', async ({ page }) => {
  await cell(page, 'R-004', 1).click();
  await expect(row(page, 'R-004')).toHaveAttribute('aria-selected', 'true');
});

test.describe('with every row removed', () => {
  test.beforeEach(async ({ page }) => {
    await page.locator('#example-stream-remove').click();
    await expect(row(page, 'R-006')).toHaveCount(0);
  });

  test('shows the empty words', async ({ page }) => {
    await expect(empty(page)).toHaveText('No records to display.');
  });

  test('hides the table', async ({ page }) => {
    await expect(grid(page)).toBeHidden();
  });

  test('rows put back bring the table back', async ({ page }) => {
    await page.locator('#example-stream-restore').click();
    await expect(row(page, 'R-006')).toBeVisible();
  });

  test('rows put back hide the words', async ({ page }) => {
    await page.locator('#example-stream-restore').click();
    await expect(empty(page)).toBeHidden();
  });
});

// LiveView decides where the marker row sits among the streamed rows. The
// stripes count only the rows that show, wherever the marker is, so this
// moves it to the front of the body.
test('stripes start from the first row that shows', async ({ page }) => {
  await grid(page).locator('tbody').evaluate(body => body.prepend(body.querySelector('tr[hidden]')));
  await page.mouse.move(0, 0);
  const background = id => row(page, id).evaluate(el => getComputedStyle(el).backgroundColor);
  expect(await background('R-006')).toBe('rgba(0, 0, 0, 0)');
  expect(await background('R-002')).toBe('rgba(0, 0, 0, 0)');
  expect(await background('R-003')).not.toBe('rgba(0, 0, 0, 0)');
});

// Streaming again with reset replaces every row's element, as an application
// does when it re-streams on news from elsewhere. The script click sends the
// sort without moving focus, so only the hook can keep it on the cell.
test('rows streamed again keep focus on the same cell', async ({ page }) => {
  await cell(page, 'R-003', 1).focus();
  await header(page, 0).locator('button').evaluate(button => button.click());
  await expect.poll(() => bodyIds(page)).toEqual(
    ['R-005', 'R-004', 'R-003', 'R-002', 'R-001', 'R-006'].map(id => `example_stream_records-${id}`)
  );
  await expect(cell(page, 'R-003', 1)).toBeFocused();
});

test('focus a person moved out of the grid stays out when rows are streamed again', async ({ page }) => {
  await cell(page, 'R-003', 1).focus();
  await page.locator('#example-stream-remove').focus();
  await page.locator('#example-stream-remove').evaluate(button => button.click());
  await page.locator('#example-stream-restore').evaluate(button => button.click());
  await expect(row(page, 'R-003')).toBeVisible();
  await expect(page.locator('#example-stream-remove')).toBeFocused();
});
