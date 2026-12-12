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
  test('the treegrid is named by its caption', async ({ page }) => {
    await expect(page.getByRole('treegrid', { name: 'Project files' })).toBeVisible();
  });

  test('a row is named by its first cell', async ({ page }) => {
    await expect(row(page, 'docs')).toHaveAccessibleName('docs');
  });

  test('a child row carries its level', async ({ page }) => {
    await expect(row(page, 'readme')).toHaveAttribute('aria-level', '2');
  });
});

test.describe('Tab', () => {
  test('with nothing selected Shift+Tab enters the treegrid on the first row', async ({ page }) => {
    await page.locator('#example-grid-load').focus();
    await press(page, 'Shift+Tab');
    expect(await focused(page)).toBe('archive');
  });

  test('one Tab leaves the treegrid', async ({ page }) => {
    await row(page, 'archive').focus();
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
  test('Down moves to the next visible row', async ({ page }) => {
    await row(page, 'archive').focus();
    await press(page, 'ArrowDown', 'ArrowDown');
    expect(await focused(page)).toBe('readme');
  });

  test('Up moves to the previous visible row', async ({ page }) => {
    await row(page, 'readme').focus();
    await press(page, 'ArrowUp');
    expect(await focused(page)).toBe('docs');
  });

  test('Up does not wrap from the first row', async ({ page }) => {
    await row(page, 'archive').focus();
    await press(page, 'ArrowUp');
    expect(await focused(page)).toBe('archive');
  });

  test('Down does not wrap from the last row', async ({ page }) => {
    await row(page, 'archive').focus();
    await press(page, 'End', 'ArrowDown');
    expect(await focused(page)).toBe('scratch');
  });

  for (const [key, where, target] of [
    ['Home', 'first', 'archive'],
    ['End', 'last', 'scratch'],
    ['Control+Home', 'first', 'archive'],
    ['Control+End', 'last', 'scratch'],
  ]) {
    test(`${key} goes to the ${where} row`, async ({ page }) => {
      await row(page, 'lib').focus();
      await press(page, key);
      expect(await focused(page)).toBe(target);
    });
  }

  test.describe('Right on a collapsed parent row', () => {
    test.beforeEach(async ({ page }) => {
      await row(page, 'lib').focus();
      await press(page, 'ArrowRight');
    });

    test('expands it', async ({ page }) => {
      await expect(row(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    });

    test('keeps focus on it', async ({ page }) => {
      await expect(row(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
      expect(await focused(page)).toBe('lib');
    });

    test('enters its first cell when pressed again', async ({ page }) => {
      await expect(row(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
      await press(page, 'ArrowRight');
      expect(await focused(page)).toBe('lib:0');
    });
  });

  test('Right on an end row enters its first cell', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight');
    expect(await focused(page)).toBe('mix:0');
  });

  test('Left collapses an expanded parent row', async ({ page }) => {
    await row(page, 'docs').focus();
    await press(page, 'ArrowLeft');
    await expect(row(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await expect(row(page, 'readme')).toHaveCount(0);
  });

  test('collapsing a parent row with Left keeps focus on it', async ({ page }) => {
    await row(page, 'docs').focus();
    await press(page, 'ArrowLeft');
    await expect(row(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await expect(row(page, 'readme')).toHaveCount(0);
    expect(await focused(page)).toBe('docs');
  });

  test('Left on a child row moves to its parent row', async ({ page }) => {
    await row(page, 'guides').focus();
    await press(page, 'ArrowLeft');
    expect(await focused(page)).toBe('docs');
  });

  test('Left on a top-level end row does not move focus', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowLeft');
    expect(await focused(page)).toBe('mix');
  });

  for (const [name, key, at, words] of [['Enter', 'Enter', 'readme', 'README.md'], ['Space', ' ', 'guides', 'guides']]) {
    test(`${name} selects the row`, async ({ page }) => {
      await row(page, at).focus();
      await press(page, key);
      await expect(chosen(page)).toHaveText(`Selected: ${words}.`);
    });
  }

  test('selection does not follow focus', async ({ page }) => {
    await row(page, 'readme').focus();
    await press(page, 'Enter');
    await expect(chosen(page)).toHaveText('Selected: README.md.');
    await press(page, 'ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: README.md.');
    expect(await focused(page)).toBe('guides');
  });

  test('selecting a row keeps focus on it', async ({ page }) => {
    await row(page, 'guides').focus();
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

  for (const [key, where, target] of [
    ['End', 'the last cell of the row', 'mix:2'],
    ['Home', 'the first cell of the row', 'mix:0'],
    ['Control+End', 'the last cell of the last row', 'scratch:2'],
    ['Control+Home', 'the first header', 'header:0'],
  ]) {
    test(`${key} goes to ${where}`, async ({ page }) => {
      await row(page, 'mix').focus();
      await press(page, 'ArrowRight', 'ArrowRight');
      expect(await focused(page)).toBe('mix:1');
      await press(page, key);
      expect(await focused(page)).toBe(target);
    });
  }

  test('going to the ends selects nothing', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight', 'End', 'Home', 'Control+End', 'Control+Home');
    expect(await focused(page)).toBe('header:0');
    await expect(chosen(page)).toHaveText('No file selected.');
  });

  test('Left in the first cell returns to the row', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight', 'ArrowLeft');
    expect(await focused(page)).toBe('mix');
  });

  for (const [name, key] of [['Enter', 'Enter'], ['Space', ' ']]) {
    test(`${name} in a cell selects its row`, async ({ page }) => {
      await row(page, 'mix').focus();
      await press(page, 'ArrowRight', 'ArrowRight', key);
      await expect(chosen(page)).toHaveText('Selected: mix.exs.');
    });
  }

  test('selecting a row from a cell keeps focus on the cell', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowRight', 'ArrowRight', 'Enter');
    await expect(chosen(page)).toHaveText('Selected: mix.exs.');
    expect(await focused(page)).toBe('mix:1');
  });

  test.describe('Enter on a sort header', () => {
    const header = page => page.locator('#example-grid thead th').nth(2);

    test.beforeEach(async ({ page }) => {
      await row(page, 'docs').focus();
      await press(page, 'ArrowRight', 'ArrowRight', 'ArrowRight', 'Control+Home', 'End');
      expect(await focused(page)).toBe('header:2');
      await press(page, 'Enter');
    });

    test('sorts by its column', async ({ page }) => {
      await expect(header(page)).toHaveAttribute('aria-sort', 'ascending');
    });

    test('keeps focus on the header', async ({ page }) => {
      await expect(header(page)).toHaveAttribute('aria-sort', 'ascending');
      expect(await focused(page)).toBe('header:2');
    });

    test('keeps children under their parent', async ({ page }) => {
      await expect(header(page)).toHaveAttribute('aria-sort', 'ascending');
      const keys = await page.locator('#example-grid tbody tr').evaluateAll(rows => rows.map(r => r.dataset.key));
      expect(keys).toEqual(['archive', 'scratch', 'mix', 'docs', 'readme', 'guides', 'lib']);
    });
  });
});

test.describe('children from the server', () => {
  test.describe('expanding a parent row whose children are not loaded', () => {
    test.beforeEach(async ({ page }) => {
      await row(page, 'archive').focus();
      await press(page, 'ArrowRight');
      await expect(row(page, 'archive')).toHaveAttribute('aria-busy', 'true');
    });

    test('marks it busy', async ({ page }) => {
      await expect(row(page, 'archive')).toHaveAttribute('aria-busy', 'true');
    });

    test('describes it as Loading', async ({ page }) => {
      await expect(row(page, 'archive')).toHaveAccessibleDescription('Loading');
    });

    test('shows a spinner', async ({ page }) => {
      await expect(row(page, 'archive').locator('.armature-spinner-ring')).toBeVisible();
    });

    test('keeps focus on it when Right is pressed again', async ({ page }) => {
      await press(page, 'ArrowRight');
      expect(await focused(page)).toBe('archive');
    });

    test.describe('once the children arrive', () => {
      test.beforeEach(async ({ page }) => {
        // A click by script, so focus stays where a person left it.
        await page.locator('#example-grid-load').evaluate(button => button.click());
        await expect(row(page, '2025')).toBeVisible();
      });

      test('the parent row is no longer busy', async ({ page }) => {
        await expect(row(page, 'archive')).not.toHaveAttribute('aria-busy', /.*/);
      });

      test('focus is still on the parent row', async ({ page }) => {
        await expect(row(page, 'archive')).not.toHaveAttribute('aria-busy', /.*/);
        expect(await focused(page)).toBe('archive');
      });
    });
  });

  test('an expanded parent row with no children shows Empty', async ({ page }) => {
    await row(page, 'scratch').focus();
    await press(page, 'ArrowRight');
    await expect(page.locator('#example-grid-row-scratch-empty')).toHaveText('Empty');
  });

  test('an expanded parent row with no children is described by Empty', async ({ page }) => {
    await row(page, 'scratch').focus();
    await press(page, 'ArrowRight');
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

  test('a click on a cell selects its row', async ({ page }) => {
    await cell(page, 'lib', 2).click();
    await expect(chosen(page)).toHaveText('Selected: lib.');
  });

  test('a click on a cell focuses it', async ({ page }) => {
    await cell(page, 'lib', 2).click();
    await expect(chosen(page)).toHaveText('Selected: lib.');
    expect(await focused(page)).toBe('lib:2');
  });
});

test.describe('appearance', () => {
  const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

  test('a top-level chevron starts after the cell padding', async ({ page }) => {
    const docs = await row(page, 'docs').locator('.armature-tree-toggle').boundingBox();
    const firstCell = await cell(page, 'docs', 0).boundingBox();
    const padding = await cell(page, 'docs', 0).evaluate(el => parseFloat(getComputedStyle(el).paddingInlineStart));
    expect(docs.x - firstCell.x).toBeCloseTo(padding, 0);
  });

  test('each level indents the first cell by space-4', async ({ page }) => {
    const docs = await row(page, 'docs').locator('.armature-tree-toggle').boundingBox();
    const guides = await row(page, 'guides').locator('.armature-tree-toggle').boundingBox();
    expect(guides.x - docs.x).toBeCloseTo(await px(page.locator('#example-grid'), '--armature-space-4'), 0);
  });

  test('the words start space-2 after the chevron', async ({ page }) => {
    const grid = page.locator('#example-grid');
    const docs = await row(page, 'docs').locator('.armature-tree-toggle').boundingBox();
    const words = await page.locator('#example-grid-row-docs-words').boundingBox();
    expect(words.x - docs.x).toBeCloseTo(await px(grid, '--armature-text-small') + await px(grid, '--armature-space-2'), 0);
  });

  test.describe('a selected row', () => {
    test.beforeEach(async ({ page }) => {
      await row(page, 'readme').focus();
      await press(page, 'Enter');
      await expect(row(page, 'readme')).toHaveAttribute('aria-selected', 'true');
    });

    test('starts at the inline edge of the treegrid', async ({ page }) => {
      const grid = page.locator('#example-grid');
      const first = cell(page, 'readme', 0);
      expect((await first.boundingBox()).x).toBeCloseTo((await grid.boundingBox()).x, 0);
    });

    test('has the selected surface', async ({ page }) => {
      const selected = await tokenValue(page.locator('#example-grid'), 'background-color', '--armature-selected');
      expect(await row(page, 'readme').evaluate(el => getComputedStyle(el).backgroundColor)).toBe(selected);
    });

    test('has the bar on its first cell', async ({ page }) => {
      const first = cell(page, 'readme', 0);
      expect(await first.evaluate(el => getComputedStyle(el).boxShadow)).toContain('inset');
    });
  });

  test('the ring is on the row when a row has focus', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowDown', 'ArrowUp');
    expect(await row(page, 'mix').evaluate(el => getComputedStyle(el).outlineStyle)).toBe('solid');
  });

  test('the ring is on the cell alone when a cell has focus', async ({ page }) => {
    await row(page, 'mix').focus();
    await press(page, 'ArrowDown', 'ArrowUp', 'ArrowRight');
    expect(await row(page, 'mix').evaluate(el => getComputedStyle(el).outlineStyle)).toBe('none');
    expect(await cell(page, 'mix', 0).evaluate(el => getComputedStyle(el).outlineStyle)).toBe('solid');
  });
});
