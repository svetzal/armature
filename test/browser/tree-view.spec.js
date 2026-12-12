const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Tree view, on the tree_view example. Files is
// single-select with docs expanded: the visible nodes are docs, guides,
// README.md, lib, archive, scratch and mix.exs. archive's children load when
// Finish loading is pressed, and scratch has none. Regions is multi-select
// with North America expanded: North America, Canada, Mexico, United States,
// Europe and Oceania.
const node = (page, tree, key) => page.locator(`#example-${tree}-node-${key}`);
const files = (page, key) => node(page, 'files', key);
const regions = (page, key) => node(page, 'regions', key);
const focusedKey = page => page.evaluate(() => document.activeElement.dataset.key || document.activeElement.id);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=tree_view');
});

async function focusFiles(page, key = 'docs') {
  await files(page, key).focus();
}

async function press(page, ...keys) {
  for (const key of keys) await page.keyboard.press(key);
}

test.describe('semantics', () => {
  test('a tree is named', async ({ page }) => {
    await expect(page.getByRole('tree', { name: 'Files' })).toBeVisible();
  });

  test('a single-select tree is not multi-selectable', async ({ page }) => {
    await expect(page.getByRole('tree', { name: 'Files' })).not.toHaveAttribute('aria-multiselectable', /.*/);
  });

  test('a multi-select tree is multi-selectable', async ({ page }) => {
    await expect(page.getByRole('tree', { name: 'Regions' })).toHaveAttribute('aria-multiselectable', 'true');
  });

  test('a node is named by its words alone', async ({ page }) => {
    await expect(page.getByRole('treeitem', { name: 'docs', exact: true })).toBeVisible();
    await expect(files(page, 'readme')).toHaveAccessibleName('README.md');
  });
});

test.describe('Tab', () => {
  test('with nothing selected the tree is one Tab stop', async ({ page }) => {
    await expect(page.locator('#example-files [tabindex="0"]')).toHaveCount(1);
  });

  test('with nothing selected Shift+Tab enters the tree on the first node', async ({ page }) => {
    await page.locator('#example-files-load').focus();
    await page.keyboard.press('Shift+Tab');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('Tab leaves the tree', async ({ page }) => {
    await focusFiles(page);
    await page.keyboard.press('Tab');
    expect(await focusedKey(page)).toBe('example-files-load');
  });

  test('leaving the tree puts the Tab stop back on the first node', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowDown', 'ArrowDown', 'Tab', 'Shift+Tab');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('Tab lands on the selected node', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, 'Enter');
    await expect(files(page, 'readme')).toHaveAttribute('aria-selected', 'true');
    await press(page, 'Home', 'Tab', 'Shift+Tab');
    expect(await focusedKey(page)).toBe('readme');
  });

  test('a multi-select tree is one Tab stop on its first selected node', async ({ page }) => {
    await regions(page, 'united-states').click();
    await regions(page, 'mexico').click();
    await expect(regions(page, 'mexico')).toHaveAttribute('aria-selected', 'true');
    await expect(page.locator('#example-regions [role=treeitem][tabindex="0"]')).toHaveCount(1);
    await page.locator('#example-files-chosen').evaluate(el => { el.tabIndex = -1; el.focus(); });
    await page.keyboard.press('Tab');
    expect(await focusedKey(page)).toBe('mexico');
  });

  test('a selected node inside a collapsed parent leaves the Tab stop on the first node', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, 'Enter');
    await expect(files(page, 'readme')).toHaveAttribute('aria-selected', 'true');
    await press(page, 'ArrowLeft', 'ArrowLeft');
    await expect(files(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await page.locator('#example-files-load').focus();
    await page.keyboard.press('Shift+Tab');
    expect(await focusedKey(page)).toBe('docs');
  });
});

test.describe('moving', () => {
  test('Down moves to the next visible node', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowDown');
    expect(await focusedKey(page)).toBe('guides');
    await press(page, 'ArrowDown', 'ArrowDown');
    expect(await focusedKey(page)).toBe('lib');
  });

  test('Down expands no parent it passes', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowDown', 'ArrowDown', 'ArrowDown');
    expect(await focusedKey(page)).toBe('lib');
    await expect(files(page, 'guides')).toHaveAttribute('aria-expanded', 'false');
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
  });

  test('Up moves to the previous visible node', async ({ page }) => {
    await focusFiles(page, 'lib');
    await press(page, 'ArrowUp', 'ArrowUp', 'ArrowUp');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('Up does not wrap from the first node', async ({ page }) => {
    await focusFiles(page, 'guides');
    await press(page, 'ArrowUp', 'ArrowUp');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('Down does not wrap from the last node', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'End', 'ArrowDown');
    expect(await focusedKey(page)).toBe('mix');
  });

  test('End goes to the last visible node', async ({ page }) => {
    await focusFiles(page, 'guides');
    await press(page, 'End');
    expect(await focusedKey(page)).toBe('mix');
  });

  test('Home goes to the first node', async ({ page }) => {
    await focusFiles(page, 'guides');
    await press(page, 'Home');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('a character moves to the next visible node that starts with it', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'm');
    expect(await focusedKey(page)).toBe('mix');
    await focusFiles(page);
    await press(page, 'R');
    expect(await focusedKey(page)).toBe('readme');
    await press(page, 'a');
    expect(await focusedKey(page)).toBe('archive');
  });

  test('a character wraps to a node above the focused one', async ({ page }) => {
    await focusFiles(page, 'mix');
    await press(page, 'd');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('a character that starts no node does not move focus', async ({ page }) => {
    await focusFiles(page, 'archive');
    await press(page, 'z');
    expect(await focusedKey(page)).toBe('archive');
  });

  test('a character does not reach a node inside a collapsed parent', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'i');
    expect(await focusedKey(page)).toBe('docs');
  });
});

test.describe('expanding and collapsing', () => {
  test.describe('Right on a collapsed parent', () => {
    test.beforeEach(async ({ page }) => {
      await focusFiles(page, 'lib');
      await press(page, 'ArrowRight');
    });

    test('expands it', async ({ page }) => {
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    });

    test('keeps focus on it', async ({ page }) => {
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
      expect(await focusedKey(page)).toBe('lib');
    });

    test('moves to its first child when pressed again', async ({ page }) => {
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
      await press(page, 'ArrowRight');
      expect(await focusedKey(page)).toBe('armature');
    });
  });

  test('Right on an end node does nothing', async ({ page }) => {
    await focusFiles(page, 'mix');
    await press(page, 'ArrowRight');
    expect(await focusedKey(page)).toBe('mix');
  });

  test('Left collapses an expanded parent', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowLeft');
    await expect(files(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await expect(files(page, 'readme')).toHaveCount(0);
  });

  test('collapsing a parent with Left keeps focus on it', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowLeft');
    await expect(files(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await expect(files(page, 'readme')).toHaveCount(0);
    expect(await focusedKey(page)).toBe('docs');
  });

  for (const [kind, key] of [['a collapsed child', 'guides'], ['an end-node child', 'readme']]) {
    test(`Left on ${kind} moves to its parent`, async ({ page }) => {
      await focusFiles(page, key);
      await press(page, 'ArrowLeft');
      expect(await focusedKey(page)).toBe('docs');
    });
  }

  test('Left on a child does not collapse its parent', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, 'ArrowLeft');
    expect(await focusedKey(page)).toBe('docs');
    await expect(files(page, 'docs')).toHaveAttribute('aria-expanded', 'true');
  });

  test('Left on a top-level node that is collapsed or an end node does nothing', async ({ page }) => {
    await focusFiles(page, 'lib');
    await press(page, 'ArrowLeft');
    expect(await focusedKey(page)).toBe('lib');
    await press(page, 'End', 'ArrowLeft');
    expect(await focusedKey(page)).toBe('mix');
  });

  test.describe('* on a top-level node', () => {
    test.beforeEach(async ({ page }) => {
      await regions(page, 'north-america').focus();
      await press(page, '*');
      await expect(regions(page, 'europe')).toHaveAttribute('aria-expanded', 'true');
    });

    test('expands every collapsed parent beside it', async ({ page }) => {
      await expect(regions(page, 'europe')).toHaveAttribute('aria-expanded', 'true');
      await expect(regions(page, 'oceania')).toHaveAttribute('aria-expanded', 'true');
    });

    test('leaves an expanded parent expanded', async ({ page }) => {
      await expect(regions(page, 'north-america')).toHaveAttribute('aria-expanded', 'true');
    });

    test('keeps focus on it', async ({ page }) => {
      expect(await focusedKey(page)).toBe('north-america');
    });
  });

  test('* on a child expands only the parents at its level', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, '*');
    await expect(files(page, 'guides')).toHaveAttribute('aria-expanded', 'true');
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
    expect(await focusedKey(page)).toBe('readme');
  });

  test('collapsing keeps the selection of the nodes it hides', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, 'Enter');
    await expect(page.locator('#example-files-chosen')).toHaveText('Selected: README.md.');
    await press(page, 'ArrowLeft', 'ArrowLeft');
    await expect(files(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await press(page, 'ArrowRight');
    await expect(files(page, 'readme')).toHaveAttribute('aria-selected', 'true');
  });
});

test.describe('children from the server', () => {
  test.describe('expanding a parent whose children are not loaded', () => {
    test.beforeEach(async ({ page }) => {
      await focusFiles(page, 'archive');
      await press(page, 'ArrowRight');
      await expect(files(page, 'archive')).toHaveAttribute('aria-busy', 'true');
    });

    test('marks it busy', async ({ page }) => {
      await expect(files(page, 'archive')).toHaveAttribute('aria-busy', 'true');
    });

    test('marks it expanded', async ({ page }) => {
      await expect(files(page, 'archive')).toHaveAttribute('aria-expanded', 'true');
    });

    test('describes it as Loading', async ({ page }) => {
      await expect(files(page, 'archive')).toHaveAccessibleDescription('Loading');
    });

    test('shows a spinner', async ({ page }) => {
      await expect(files(page, 'archive').locator('.armature-spinner-ring')).toBeVisible();
    });

    test('keeps focus on it when Right is pressed again', async ({ page }) => {
      await press(page, 'ArrowRight');
      expect(await focusedKey(page)).toBe('archive');
    });

    test.describe('once the children arrive', () => {
      test.beforeEach(async ({ page }) => {
        // A click by script, so focus stays where a person left it.
        await page.locator('#example-files-load').evaluate(button => button.click());
        await expect(files(page, '2025')).toBeVisible();
      });

      test('the parent is no longer busy', async ({ page }) => {
        await expect(files(page, 'archive')).not.toHaveAttribute('aria-busy', /.*/);
      });

      test('focus is still on the parent', async ({ page }) => {
        await expect(files(page, 'archive')).not.toHaveAttribute('aria-busy', /.*/);
        expect(await focusedKey(page)).toBe('archive');
      });

      test('Right moves to the first child', async ({ page }) => {
        await expect(files(page, 'archive')).not.toHaveAttribute('aria-busy', /.*/);
        await press(page, 'ArrowRight');
        expect(await focusedKey(page)).toBe('2025');
      });
    });
  });

  test.describe('an expanded parent with no children', () => {
    test.beforeEach(async ({ page }) => {
      await focusFiles(page, 'scratch');
      await press(page, 'ArrowRight');
      await expect(files(page, 'scratch')).toHaveAttribute('aria-expanded', 'true');
    });

    test('shows Empty', async ({ page }) => {
      await expect(page.locator('#example-files-node-scratch-empty')).toHaveText('Empty');
    });

    test('is described by Empty', async ({ page }) => {
      await expect(files(page, 'scratch')).toHaveAccessibleDescription('Empty');
    });

    test('has no child for the arrow keys to reach', async ({ page }) => {
      await expect(page.locator('#example-files-node-scratch-empty')).toHaveText('Empty');
      await press(page, 'ArrowRight', 'ArrowDown');
      expect(await focusedKey(page)).toBe('mix');
    });
  });
});

test.describe('single-select', () => {
  const chosen = page => page.locator('#example-files-chosen');

  for (const [name, key, at, words] of [['Enter', 'Enter', 'readme', 'README.md'], ['Space', ' ', 'lib', 'lib']]) {
    test(`${name} selects the focused node`, async ({ page }) => {
      await focusFiles(page, at);
      await press(page, key);
      await expect(chosen(page)).toHaveText(`Selected: ${words}.`);
    });
  }

  test('selection does not follow focus', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, 'Enter');
    await expect(chosen(page)).toHaveText('Selected: README.md.');
    await press(page, 'ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: README.md.');
    expect(await focusedKey(page)).toBe('lib');
  });

  test('selecting a node unselects the one selected before', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, 'Enter');
    await expect(chosen(page)).toHaveText('Selected: README.md.');
    await press(page, 'ArrowDown', ' ');
    await expect(chosen(page)).toHaveText('Selected: lib.');
    await expect(files(page, 'readme')).toHaveAttribute('aria-selected', 'false');
  });

  test('selecting a node keeps focus on it', async ({ page }) => {
    await focusFiles(page, 'lib');
    await press(page, ' ');
    await expect(chosen(page)).toHaveText('Selected: lib.');
    expect(await focusedKey(page)).toBe('lib');
  });

  for (const key of ['Shift+ArrowDown', 'Shift+Space', 'Control+a']) {
    test(`${key} selects nothing`, async ({ page }) => {
      await focusFiles(page);
      await press(page, key);
      // The server answers the collapse after any selection, so once the
      // children are gone the words show whether the key selected a node.
      await press(page, 'ArrowLeft');
      await expect(files(page, 'readme')).toHaveCount(0);
      await expect(chosen(page)).toHaveText('No file selected.');
      await page.keyboard.press('Enter');
      await expect(chosen(page)).toHaveText('Selected: docs.');
      await expect(page.locator('#example-files [aria-selected=true]')).toHaveCount(1);
    });
  }
});

test.describe('multi-select', () => {
  const chosen = page => page.locator('#example-regions-chosen');

  for (const [name, key] of [['Space', ' '], ['Enter', 'Enter']]) {
    test(`${name} selects the focused node`, async ({ page }) => {
      await regions(page, 'canada').focus();
      await press(page, key);
      await expect(chosen(page)).toHaveText('Selected: Canada.');
    });

    test(`${name} on a selected node unselects that node alone`, async ({ page }) => {
      await regions(page, 'canada').focus();
      await press(page, ' ', 'ArrowDown', ' ');
      await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
      await press(page, 'ArrowUp', key);
      await expect(chosen(page)).toHaveText('Selected: Mexico.');
      await expect(regions(page, 'canada')).toHaveAttribute('aria-selected', 'false');
    });
  }

  test('selecting a node keeps the rest selected', async ({ page }) => {
    await regions(page, 'canada').focus();
    await press(page, ' ');
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    await press(page, 'ArrowDown', 'Enter');
    await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
  });

  test('Shift+Down selects the node it reaches', async ({ page }) => {
    await regions(page, 'north-america').focus();
    await press(page, 'Shift+ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    await press(page, 'Shift+ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
  });

  test('Shift+Down moves focus to the next node', async ({ page }) => {
    await regions(page, 'north-america').focus();
    await press(page, 'Shift+ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    expect(await focusedKey(page)).toBe('canada');
  });

  test.describe('Shift+Up to a selected node', () => {
    test.beforeEach(async ({ page }) => {
      await regions(page, 'north-america').focus();
      await press(page, 'Shift+ArrowDown', 'Shift+ArrowDown');
      await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
      await press(page, 'Shift+ArrowUp');
    });

    test('unselects it', async ({ page }) => {
      await expect(chosen(page)).toHaveText('Selected: Mexico.');
    });

    test('moves focus to it', async ({ page }) => {
      await expect(chosen(page)).toHaveText('Selected: Mexico.');
      expect(await focusedKey(page)).toBe('canada');
    });
  });

  test('Shift+Space selects from the node last selected or unselected to the focused one', async ({ page }) => {
    await regions(page, 'canada').focus();
    await press(page, ' ');
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    await press(page, 'ArrowDown', 'ArrowDown', 'ArrowDown', 'Shift+Space');
    await expect(chosen(page)).toHaveText('Selected: Canada, Mexico, United States, Europe.');
    expect(await focusedKey(page)).toBe('europe');
  });

  test.describe('Ctrl+A', () => {
    test.beforeEach(async ({ page }) => {
      await regions(page, 'mexico').focus();
      await press(page, 'Control+a');
      await expect(chosen(page)).toHaveText('Selected: North America, Canada, Mexico, United States, Europe, Oceania.');
    });

    test('selects every visible node', async ({ page }) => {
      await expect(chosen(page)).toHaveText('Selected: North America, Canada, Mexico, United States, Europe, Oceania.');
    });

    test('unselects every node when all are selected', async ({ page }) => {
      await press(page, 'Control+a');
      await expect(chosen(page)).toHaveText('No regions selected.');
    });

    test('keeps focus on its node', async ({ page }) => {
      await press(page, 'Control+a');
      await expect(chosen(page)).toHaveText('No regions selected.');
      expect(await focusedKey(page)).toBe('mexico');
    });
  });

  test.describe('a click on the words', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-regions-node-mexico-words').click();
      await expect(chosen(page)).toHaveText('Selected: Mexico.');
    });

    test('selects the node', async ({ page }) => {
      await expect(chosen(page)).toHaveText('Selected: Mexico.');
    });

    test('keeps the rest selected', async ({ page }) => {
      await page.locator('#example-regions-node-canada-words').click();
      await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
    });

    test('unselects a selected node', async ({ page }) => {
      await page.locator('#example-regions-node-canada-words').click();
      await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
      await page.locator('#example-regions-node-mexico-words').click();
      await expect(chosen(page)).toHaveText('Selected: Canada.');
    });

    test('focuses the node', async ({ page }) => {
      expect(await focusedKey(page)).toBe('mexico');
    });
  });
});

test.describe('pointer', () => {
  const chevron = (page, key) => files(page, key).locator(':scope > .armature-tree-row > .armature-tree-toggle');

  test.describe('a click on the words', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-files-node-lib-words').click();
      await expect(page.locator('#example-files-chosen')).toHaveText('Selected: lib.');
    });

    test('selects the node', async ({ page }) => {
      await expect(page.locator('#example-files-chosen')).toHaveText('Selected: lib.');
    });

    test('focuses the node', async ({ page }) => {
      expect(await focusedKey(page)).toBe('lib');
    });

    test('does not expand the node', async ({ page }) => {
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
    });
  });

  test.describe('a click on a chevron', () => {
    test.beforeEach(async ({ page }) => {
      await focusFiles(page, 'mix');
      await chevron(page, 'lib').click();
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    });

    test('expands a collapsed parent', async ({ page }) => {
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    });

    test('collapses an expanded parent', async ({ page }) => {
      await chevron(page, 'lib').click();
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
    });

    test('does not move focus', async ({ page }) => {
      expect(await focusedKey(page)).toBe('mix');
      await chevron(page, 'lib').click();
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
      expect(await focusedKey(page)).toBe('mix');
    });

    test('selects nothing', async ({ page }) => {
      await chevron(page, 'lib').click();
      await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('#example-files-chosen')).toHaveText('No file selected.');
    });
  });

  test('collapsing the parent that holds focus by its chevron moves focus to it', async ({ page }) => {
    await focusFiles(page, 'readme');
    await chevron(page, 'docs').click();
    await expect(files(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('the chevron column reaches from the row start to the words', async ({ page }) => {
    await focusFiles(page, 'mix');
    const row = files(page, 'lib').locator(':scope > .armature-tree-row');
    const box = await row.boundingBox();
    await page.mouse.click(box.x + 2, box.y + box.height / 2);
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    expect(await focusedKey(page)).toBe('mix');
  });
});

test.describe('redraw', () => {
  test.beforeEach(async ({ page }) => {
    await focusFiles(page, 'guides');
    await press(page, 'Enter', 'ArrowRight');
    await expect(files(page, 'guides')).toHaveAttribute('aria-expanded', 'true');
    await expect(files(page, 'guides')).toHaveAttribute('aria-selected', 'true');
  });

  test('a redraw keeps focus on its node', async ({ page }) => {
    expect(await focusedKey(page)).toBe('guides');
  });

  test('a redraw keeps the tree one Tab stop', async ({ page }) => {
    await expect(page.locator('#example-files [tabindex="0"]')).toHaveCount(1);
  });

  test('a redraw keeps the Tab stop on the focused node', async ({ page }) => {
    await expect(files(page, 'guides')).toHaveAttribute('tabindex', '0');
  });
});

test.describe('appearance', () => {
  const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

  test('a row has the small space at its block edges', async ({ page }) => {
    const tree = page.locator('#example-files');
    const row = files(page, 'docs').locator(':scope > .armature-tree-row');
    const padding = await row.evaluate(el => [getComputedStyle(el).paddingTop, getComputedStyle(el).paddingBottom].map(parseFloat));
    expect(padding).toEqual([await px(tree, '--armature-space-1'), await px(tree, '--armature-space-1')]);
  });

  test('a row is at least the target size high', async ({ page }) => {
    const tree = page.locator('#example-files');
    const row = files(page, 'docs').locator(':scope > .armature-tree-row');
    expect((await row.boundingBox()).height).toBeGreaterThanOrEqual(await px(tree, '--armature-target-size'));
  });

  for (const [key, level] of [['docs', 0], ['guides', 1]]) {
    test.describe(`at level ${level + 1}`, () => {
      const toggleBox = page => files(page, key).locator(':scope > .armature-tree-row > .armature-tree-toggle').boundingBox();

      test('the chevron starts space-2 in from the indent of its level', async ({ page }) => {
        const tree = page.locator('#example-files');
        const treeBox = await tree.boundingBox();
        const toggle = await toggleBox(page);
        const space2 = await px(tree, '--armature-space-2');
        const space4 = await px(tree, '--armature-space-4');
        expect(toggle.x - treeBox.x).toBeCloseTo(space2 + level * space4, 0);
      });

      test('the chevron is text-small wide', async ({ page }) => {
        const toggle = await toggleBox(page);
        const small = await px(page.locator('#example-files'), '--armature-text-small');
        expect(toggle.width).toBeCloseTo(small, 0);
      });

      test('the words start space-2 after the chevron', async ({ page }) => {
        const tree = page.locator('#example-files');
        const toggle = await toggleBox(page);
        const words = await page.locator(`#example-files-node-${key}-words`).boundingBox();
        const space2 = await px(tree, '--armature-space-2');
        const small = await px(tree, '--armature-text-small');
        expect(words.x - toggle.x).toBeCloseTo(small + space2, 0);
      });
    });
  }

  // Stacey chose full-width rows: only the contents indent.
  test.describe('a selected level-3 row', () => {
    const levelThree = page => files(page, 'install').locator(':scope > .armature-tree-row');

    test.beforeEach(async ({ page }) => {
      await focusFiles(page, 'guides');
      await press(page, 'ArrowRight');
      await expect(files(page, 'guides')).toHaveAttribute('aria-expanded', 'true');
      await press(page, 'ArrowDown', 'Enter');
      const install = files(page, 'install');
      await expect(install).toHaveAttribute('aria-selected', 'true');
      await expect(install).toHaveAttribute('aria-level', '3');
    });

    test('spans the tree', async ({ page }) => {
      const treeBox = await page.locator('#example-files').boundingBox();
      const rowBox = await levelThree(page).boundingBox();
      expect(rowBox.x).toBeCloseTo(treeBox.x, 0);
      expect(rowBox.width).toBeCloseTo(treeBox.width, 0);
    });

    test('has the selected surface', async ({ page }) => {
      const tree = page.locator('#example-files');
      expect(await levelThree(page).evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(tree, 'color', '--armature-selected'));
    });

    test('has the focus ring', async ({ page }) => {
      expect(await levelThree(page).evaluate(el => getComputedStyle(el).outlineStyle)).toBe('solid');
    });

    test('indents its chevron by two levels', async ({ page }) => {
      const tree = page.locator('#example-files');
      const treeBox = await tree.boundingBox();
      const toggle = await levelThree(page).locator(':scope > .armature-tree-toggle').boundingBox();
      const space2 = await px(tree, '--armature-space-2');
      const space4 = await px(tree, '--armature-space-4');
      expect(toggle.x - treeBox.x).toBeCloseTo(space2 + 2 * space4, 0);
    });
  });

  test('the words of an end node line up with those of a parent at its level', async ({ page }) => {
    const guides = await page.locator('#example-files-node-guides-words').boundingBox();
    const readme = await page.locator('#example-files-node-readme-words').boundingBox();
    expect(readme.x).toBeCloseTo(guides.x, 0);
  });

  test('"Empty" is muted small words that line up with a child\'s words', async ({ page }) => {
    await focusFiles(page, 'scratch');
    await press(page, 'ArrowRight');
    const empty = page.locator('#example-files-node-scratch-empty');
    await expect(empty).toBeVisible();
    const readme = await page.locator('#example-files-node-readme-words').boundingBox();
    expect((await empty.locator(':scope > span:last-child').boundingBox()).x).toBeCloseTo(readme.x, 0);
    await expect(empty).toHaveText('Empty');
    const tree = page.locator('#example-files');
    expect(await empty.evaluate(el => getComputedStyle(el).color)).toBe(await tokenValue(tree, 'color', '--armature-muted'));
    expect(await empty.evaluate(el => getComputedStyle(el).fontSize)).toBe(await tokenValue(tree, 'font-size', '--armature-text-small'));
  });

  test('the busy spinner is text-small across', async ({ page }) => {
    await focusFiles(page, 'archive');
    await press(page, 'ArrowRight');
    const ring = files(page, 'archive').locator('.armature-spinner-ring');
    await expect(ring).toBeVisible();
    // The ring turns, so its bounding box grows; its laid-out size does not.
    const size = await ring.evaluate(el => [el.offsetWidth, el.offsetHeight]);
    const small = await px(page.locator('#example-files'), '--armature-text-small');
    expect(size).toEqual([small, small]);
  });

  test.describe('a selected node', () => {
    test.beforeEach(async ({ page }) => {
      await focusFiles(page, 'readme');
      await press(page, 'Enter');
      await expect(files(page, 'readme')).toHaveAttribute('aria-selected', 'true');
    });

    test('has the selected surface', async ({ page }) => {
      const tree = page.locator('#example-files');
      const row = files(page, 'readme').locator(':scope > .armature-tree-row');
      expect(await row.evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(tree, 'background-color', '--armature-selected'));
    });

    test('has the accent bar at its inline start', async ({ page }) => {
      const tree = page.locator('#example-files');
      const row = files(page, 'readme').locator(':scope > .armature-tree-row');
      const accent = await tokenValue(tree, 'color', '--armature-accent');
      const cue = await tokenValue(tree, 'width', '--armature-cue-width');
      expect(await row.evaluate(el => getComputedStyle(el).boxShadow)).toBe(`${accent} ${cue} 0px 0px 0px inset`);
    });
  });

  test('the focus ring is drawn on the row instead of the node', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowDown', 'ArrowUp');
    const nodeOutline = await files(page, 'docs').evaluate(el => getComputedStyle(el).outlineStyle);
    const rowOutline = await files(page, 'docs').locator(':scope > .armature-tree-row').evaluate(el => getComputedStyle(el).outlineStyle);
    expect(nodeOutline).toBe('none');
    expect(rowOutline).toBe('solid');
  });

  test('a collapsed chevron points to the inline end in either writing direction', async ({ page }) => {
    const icon = files(page, 'lib').locator('.armature-tree-toggle .armature-icon');
    expect(await icon.evaluate(el => getComputedStyle(el).transform)).toBe('none');
    await page.locator('#example-files').evaluate(el => el.setAttribute('dir', 'rtl'));
    expect(await icon.evaluate(el => getComputedStyle(el).transform)).toBe('matrix(-1, 0, 0, 1, 0, 0)');
  });
});
