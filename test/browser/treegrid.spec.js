const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Treegrid, on the tree_grid example: Project files,
// sorted by name with docs expanded. The visible rows are archive, docs,
// README.md, guides, lib, mix.exs and scratch, and the columns Name, Kind
// and Size. archive's children load when Finish loading is pressed, and
// scratch has none.
const row = (page, key) => page.locator(`#example-grid-row-${key}`);
const cell = (page, key, column) => row(page, key).locator(':scope > :is(th, td)').nth(column);
const chosen = page => page.locator('#example-grid-chosen');
// The focused row's key, or the focused cell as "key:column", or the id of
// whatever else has focus.
const focused = page => page.evaluate(() => {
  const element = document.activeElement;
  if (element.tagName === 'TR') return element.dataset.key;
  const cell = element.closest('th, td');
  const row = cell && cell.closest('tr');
  if (!row) return element.id;
  const where = row.dataset.key || 'header';
  return `${where}:${Array.prototype.indexOf.call(row.cells, cell)}`;
});

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=tree_grid');
});

async function press(page, ...keys) {
  for (const key of keys) await page.keyboard.press(key);
}

test.describe('semantics', () => {
  test('a treegrid named by its caption, with rows named by their first cell', async ({ page }) => {
    await expect(page.getByRole('treegrid', { name: 'Project files' })).toBeVisible();
    await expect(row(page, 'docs')).toHaveAccessibleName('docs');
    await expect(row(page, 'readme')).toHaveAttribute('aria-level', '2');
  });
});

test.describe('Tab', () => {
  test('the treegrid is one Tab stop, on the first row when nothing is selected', async ({ page }) => {
    await page.locator('#example-grid-load').focus();
    await press(page, 'Shift+Tab');
    expect(await focused(page)).toBe('archive');
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-grid-load');
  });

  test('Tab returns to the row or cell focused last', async ({ page }) => {
    await row(page, 'docs').focus();
    await press(page, 'ArrowRight', 'ArrowRight', 'Tab', 'Shift+Tab');
    expect(await focused(page)).toBe('docs:1');
  });
});

test.describe('on a row', () => {
  test('Down and Up move between visible rows and do not wrap', async ({ page }) => {
    await row(page, 'archive').focus();
    await press(page, 'ArrowUp');
    expect(await focused(page)).toBe('archive');
    await press(page, 'ArrowDown', 'ArrowDown');
    expect(await focused(page)).toBe('readme');
    await press(page, 'End', 'ArrowDown');
    expect(await focused(page)).toBe('scratch');
  });

  test('Home, End, Ctrl+Home and Ctrl+End go to the first and last rows', async ({ page }) => {
    await row(page, 'lib').focus();
    await press(page, 'Home');
    expect(await focused(page)).toBe('archive');
    await press(page, 'End');
    expect(await focused(page)).toBe('scratch');
    await press(page, 'Control+Home');
    expect(await focused(page)).toBe('archive');
    await press(page, 'Control+End');
    expect(await focused(page)).toBe('scratch');
  });

  test('Right expands a collapsed parent row and keeps focus, then enters its first cell', async ({ page }) => {
    await row(page, 'lib').focus();
    await press(page, 'ArrowRight');
    await expect(row(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    expect(await focused(page)).toBe('lib');
    await press(page, 'ArrowRight');
    expect(await focused(page)).toBe('lib:0');
  });

  test('Right on an end row enters its first cell', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight');
    expect(await focused(page)).toBe('mix:0');
  });

  test('Left collapses an expanded parent row and keeps focus', async ({ page }) => {
    await row(page, 'docs').focus();
    await press(page, 'ArrowLeft');
    await expect(row(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await expect(row(page, 'readme')).toHaveCount(0);
    expect(await focused(page)).toBe('docs');
  });

  test('Left on a child row moves to its parent row, and on a top-level row does nothing', async ({ page }) => {
    await row(page, 'guides').focus();
    await press(page, 'ArrowLeft');
    expect(await focused(page)).toBe('docs');
    await row(page, 'mix').focus();
    await press(page, 'ArrowLeft');
    expect(await focused(page)).toBe('mix');
  });

  test('Enter and Space select the row, and selection does not follow focus', async ({ page }) => {
    await row(page, 'readme').focus();
    await press(page, 'Enter');
    await expect(chosen(page)).toHaveText('Selected: README.md.');
    await press(page, 'ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: README.md.');
    await press(page, ' ');
    await expect(chosen(page)).toHaveText('Selected: guides.');
    expect(await focused(page)).toBe('guides');
  });
});

test.describe('in a cell', () => {
  test('the arrows move cell by cell without wrapping or selecting', async ({ page }) => {
    await row(page, 'docs').focus();
    await press(page, 'ArrowRight');
    expect(await focused(page)).toBe('docs:0');
    await press(page, 'ArrowRight', 'ArrowRight', 'ArrowRight');
    expect(await focused(page)).toBe('docs:2');
    await press(page, 'ArrowDown');
    expect(await focused(page)).toBe('readme:2');
    await press(page, 'ArrowUp', 'ArrowUp', 'ArrowUp');
    expect(await focused(page)).toBe('header:2');
    await expect(chosen(page)).toHaveText('No file selected.');
  });

  test('Home and End go to the ends of the row; Ctrl+Home and Ctrl+End to the first header and the last cell', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight', 'End');
    expect(await focused(page)).toBe('mix:2');
    await press(page, 'Home');
    expect(await focused(page)).toBe('mix:0');
    await press(page, 'Control+End');
    expect(await focused(page)).toBe('scratch:2');
    await press(page, 'Control+Home');
    expect(await focused(page)).toBe('header:0');
    await expect(chosen(page)).toHaveText('No file selected.');
  });

  test('Left in the first cell returns to the row', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight', 'ArrowLeft');
    expect(await focused(page)).toBe('mix');
  });

  test('Enter and Space in a cell select its row', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight', 'ArrowRight', 'Enter');
    await expect(chosen(page)).toHaveText('Selected: mix.exs.');
    expect(await focused(page)).toBe('mix:1');
  });

  test('Enter on a sort header sorts, keeps children under their parent, and focus stays', async ({ page }) => {
    await row(page, 'docs').focus();
    await press(page, 'ArrowRight', 'ArrowRight', 'ArrowRight', 'Control+Home', 'End');
    expect(await focused(page)).toBe('header:2');
    await press(page, 'Enter');
    await expect(page.locator('#example-grid thead th').nth(2)).toHaveAttribute('aria-sort', 'ascending');
    expect(await focused(page)).toBe('header:2');
    const keys = await page.locator('#example-grid tbody tr').evaluateAll(rows => rows.map(r => r.dataset.key));
    expect(keys).toEqual(['archive', 'scratch', 'mix', 'docs', 'readme', 'guides', 'lib']);
  });
});

test.describe('children from the server', () => {
  test('expanding a parent row marks it busy until its children arrive, and focus stays', async ({ page }) => {
    const archive = row(page, 'archive');
    await archive.focus();
    await press(page, 'ArrowRight');
    await expect(archive).toHaveAttribute('aria-busy', 'true');
    await expect(archive).toHaveAccessibleDescription('Loading');
    await expect(archive.locator('.armature-spinner-ring')).toBeVisible();
    await press(page, 'ArrowRight');
    expect(await focused(page)).toBe('archive');
    await page.locator('#example-grid-load').evaluate(button => button.click());
    await expect(row(page, '2025')).toBeVisible();
    await expect(archive).not.toHaveAttribute('aria-busy', /.*/);
    expect(await focused(page)).toBe('archive');
  });

  test('an expanded parent row with no children shows Empty, described by it', async ({ page }) => {
    await row(page, 'scratch').focus();
    await press(page, 'ArrowRight');
    await expect(page.locator('#example-grid-row-scratch-empty')).toHaveText('Empty');
    await expect(row(page, 'scratch')).toHaveAccessibleDescription('Empty');
  });
});

test.describe('pointer', () => {
  const chevron = (page, key) => row(page, key).locator('.armature-tree-toggle').first();

  test('a click on a chevron expands or collapses the row without moving focus', async ({ page }) => {
    await row(page, 'mix').focus();
    await chevron(page, 'lib').click();
    await expect(row(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    expect(await focused(page)).toBe('mix');
    await expect(chosen(page)).toHaveText('No file selected.');
  });

  test('collapsing the parent that holds focus by its chevron moves focus to it', async ({ page }) => {
    await row(page, 'readme').focus();
    await press(page, 'ArrowRight', 'ArrowRight');
    expect(await focused(page)).toBe('readme:1');
    await chevron(page, 'docs').click();
    await expect(row(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    expect(await focused(page)).toBe('docs');
  });

  test('a click on a cell focuses it and selects its row', async ({ page }) => {
    await cell(page, 'lib', 2).click();
    await expect(chosen(page)).toHaveText('Selected: lib.');
    expect(await focused(page)).toBe('lib:2');
  });
});

test.describe('appearance', () => {
  const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

  test('each level indents the first cell by space-4, after the cell padding', async ({ page }) => {
    const grid = page.locator('#example-grid');
    const docs = await row(page, 'docs').locator('.armature-tree-toggle').boundingBox();
    const guides = await row(page, 'guides').locator('.armature-tree-toggle').boundingBox();
    const firstCell = await cell(page, 'docs', 0).boundingBox();
    const padding = await cell(page, 'docs', 0).evaluate(el => parseFloat(getComputedStyle(el).paddingInlineStart));
    expect(docs.x - firstCell.x).toBeCloseTo(padding, 0);
    expect(guides.x - docs.x).toBeCloseTo(await px(grid, '--armature-space-4'), 0);
    const words = await page.locator('#example-grid-row-docs-words').boundingBox();
    expect(words.x - docs.x).toBeCloseTo(await px(grid, '--armature-text-small') + await px(grid, '--armature-space-2'), 0);
  });

  test('a row surface spans the whole row, and a selected row has the bar on its first cell', async ({ page }) => {
    await row(page, 'readme').focus();
    await press(page, 'Enter');
    await expect(row(page, 'readme')).toHaveAttribute('aria-selected', 'true');
    const grid = page.locator('#example-grid');
    const first = cell(page, 'readme', 0);
    expect((await first.boundingBox()).x).toBeCloseTo((await grid.boundingBox()).x, 0);
    const selected = await tokenValue(grid, 'background-color', '--armature-selected');
    expect(await row(page, 'readme').evaluate(el => getComputedStyle(el).backgroundColor)).toBe(selected);
    expect(await first.evaluate(el => getComputedStyle(el).boxShadow)).toContain('inset');
  });

  test('the ring is on the row when a row has focus and on the cell when a cell has it', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowDown', 'ArrowUp');
    expect(await row(page, 'mix').evaluate(el => getComputedStyle(el).outlineStyle)).toBe('solid');
    await press(page, 'ArrowRight');
    expect(await row(page, 'mix').evaluate(el => getComputedStyle(el).outlineStyle)).toBe('none');
    expect(await cell(page, 'mix', 0).evaluate(el => getComputedStyle(el).outlineStyle)).toBe('solid');
  });
});
