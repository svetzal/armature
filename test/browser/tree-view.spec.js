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
  test('each tree is named, and multi-selectable when it is multi-select', async ({ page }) => {
    await expect(page.getByRole('tree', { name: 'Files' })).toBeVisible();
    await expect(page.getByRole('tree', { name: 'Files' })).not.toHaveAttribute('aria-multiselectable', /.*/);
    await expect(page.getByRole('tree', { name: 'Regions' })).toHaveAttribute('aria-multiselectable', 'true');
  });

  test('a node is named by its words alone, not its children', async ({ page }) => {
    await expect(page.getByRole('treeitem', { name: 'docs', exact: true })).toBeVisible();
    await expect(files(page, 'readme')).toHaveAccessibleName('README.md');
  });
});

test.describe('Tab', () => {
  test('with nothing selected the tree is one Tab stop on the first node, and Tab leaves it', async ({ page }) => {
    await expect(page.locator('#example-files [tabindex="0"]')).toHaveCount(1);
    await page.locator('#example-files-load').focus();
    await page.keyboard.press('Shift+Tab');
    expect(await focusedKey(page)).toBe('docs');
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
  test('Down and Up move between visible nodes without expanding, and do not wrap', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowDown');
    expect(await focusedKey(page)).toBe('guides');
    await press(page, 'ArrowDown', 'ArrowDown');
    expect(await focusedKey(page)).toBe('lib');
    await expect(files(page, 'guides')).toHaveAttribute('aria-expanded', 'false');
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
    await press(page, 'ArrowUp', 'ArrowUp', 'ArrowUp', 'ArrowUp');
    expect(await focusedKey(page)).toBe('docs');
    await press(page, 'End', 'ArrowDown');
    expect(await focusedKey(page)).toBe('mix');
  });

  test('Home and End go to the first node and the last visible node', async ({ page }) => {
    await focusFiles(page, 'guides');
    await press(page, 'End');
    expect(await focusedKey(page)).toBe('mix');
    await press(page, 'Home');
    expect(await focusedKey(page)).toBe('docs');
  });

  test('a character moves to the next visible node that starts with it, and wraps', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'm');
    expect(await focusedKey(page)).toBe('mix');
    await press(page, 'd');
    expect(await focusedKey(page)).toBe('docs');
    await press(page, 'R');
    expect(await focusedKey(page)).toBe('readme');
    await press(page, 'a');
    expect(await focusedKey(page)).toBe('archive');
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
  test('Right expands a collapsed parent and keeps focus, then moves to its first child', async ({ page }) => {
    await focusFiles(page, 'lib');
    await press(page, 'ArrowRight');
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    expect(await focusedKey(page)).toBe('lib');
    await press(page, 'ArrowRight');
    expect(await focusedKey(page)).toBe('armature');
  });

  test('Right on an end node does nothing', async ({ page }) => {
    await focusFiles(page, 'mix');
    await press(page, 'ArrowRight');
    expect(await focusedKey(page)).toBe('mix');
  });

  test('Left collapses an expanded parent and keeps focus', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowLeft');
    await expect(files(page, 'docs')).toHaveAttribute('aria-expanded', 'false');
    await expect(files(page, 'readme')).toHaveCount(0);
    expect(await focusedKey(page)).toBe('docs');
  });

  test('Left on a child, collapsed or an end node, moves to its parent', async ({ page }) => {
    await focusFiles(page, 'guides');
    await press(page, 'ArrowLeft');
    expect(await focusedKey(page)).toBe('docs');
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

  test('* expands every collapsed parent beside the focused node, and focus stays', async ({ page }) => {
    await regions(page, 'north-america').focus();
    await press(page, '*');
    await expect(regions(page, 'europe')).toHaveAttribute('aria-expanded', 'true');
    await expect(regions(page, 'oceania')).toHaveAttribute('aria-expanded', 'true');
    await expect(regions(page, 'north-america')).toHaveAttribute('aria-expanded', 'true');
    expect(await focusedKey(page)).toBe('north-america');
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
  test('expanding a parent marks it busy until its children arrive, and focus stays on it', async ({ page }) => {
    const archive = files(page, 'archive');
    await focusFiles(page, 'archive');
    await press(page, 'ArrowRight');
    await expect(archive).toHaveAttribute('aria-busy', 'true');
    await expect(archive).toHaveAttribute('aria-expanded', 'true');
    await expect(archive).toHaveAccessibleDescription('Loading');
    await expect(archive.locator('.armature-spinner-ring')).toBeVisible();
    await press(page, 'ArrowRight');
    expect(await focusedKey(page)).toBe('archive');
    // A click by script, so focus stays where a person left it.
    await page.locator('#example-files-load').evaluate(button => button.click());
    await expect(files(page, '2025')).toBeVisible();
    await expect(archive).not.toHaveAttribute('aria-busy', /.*/);
    expect(await focusedKey(page)).toBe('archive');
    await press(page, 'ArrowRight');
    expect(await focusedKey(page)).toBe('2025');
  });

  test('an expanded parent with no children shows Empty, described by it', async ({ page }) => {
    const scratch = files(page, 'scratch');
    await focusFiles(page, 'scratch');
    await press(page, 'ArrowRight');
    await expect(scratch).toHaveAttribute('aria-expanded', 'true');
    await expect(page.locator('#example-files-node-scratch-empty')).toHaveText('Empty');
    await expect(scratch).toHaveAccessibleDescription('Empty');
    await press(page, 'ArrowRight', 'ArrowDown');
    expect(await focusedKey(page)).toBe('mix');
  });
});

test.describe('single-select', () => {
  test('Enter and Space select the focused node, and selection does not follow focus', async ({ page }) => {
    const chosen = page.locator('#example-files-chosen');
    await focusFiles(page, 'readme');
    await press(page, 'Enter');
    await expect(chosen).toHaveText('Selected: README.md.');
    await press(page, 'ArrowDown');
    await expect(chosen).toHaveText('Selected: README.md.');
    expect(await focusedKey(page)).toBe('lib');
    await press(page, ' ');
    await expect(chosen).toHaveText('Selected: lib.');
    await expect(files(page, 'readme')).toHaveAttribute('aria-selected', 'false');
    expect(await focusedKey(page)).toBe('lib');
  });

  test('Shift with an arrow or Space, and Ctrl+A, select nothing', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'Shift+ArrowDown', 'Shift+Space', 'Control+a');
    await page.keyboard.press('Enter');
    await expect(page.locator('#example-files-chosen')).toHaveText('Selected: docs.');
    await expect(page.locator('#example-files [aria-selected=true]')).toHaveCount(1);
  });
});

test.describe('multi-select', () => {
  const chosen = page => page.locator('#example-regions-chosen');

  test('Space and Enter select or unselect the focused node and keep the rest', async ({ page }) => {
    await regions(page, 'canada').focus();
    await press(page, ' ');
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    await press(page, 'ArrowDown', 'Enter');
    await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
    await press(page, 'ArrowUp', ' ');
    await expect(chosen(page)).toHaveText('Selected: Mexico.');
    await expect(regions(page, 'canada')).toHaveAttribute('aria-selected', 'false');
  });

  test('Shift+Down and Shift+Up move and select or unselect the node they reach', async ({ page }) => {
    await regions(page, 'north-america').focus();
    await press(page, 'Shift+ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    expect(await focusedKey(page)).toBe('canada');
    await press(page, 'Shift+ArrowDown');
    await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
    await press(page, 'Shift+ArrowUp');
    await expect(chosen(page)).toHaveText('Selected: Mexico.');
    expect(await focusedKey(page)).toBe('canada');
  });

  test('Shift+Space selects from the node last selected or unselected to the focused one', async ({ page }) => {
    await regions(page, 'canada').focus();
    await press(page, ' ');
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    await press(page, 'ArrowDown', 'ArrowDown', 'ArrowDown', 'Shift+Space');
    await expect(chosen(page)).toHaveText('Selected: Canada, Mexico, United States, Europe.');
    expect(await focusedKey(page)).toBe('europe');
  });

  test('Ctrl+A selects every visible node, then unselects them all', async ({ page }) => {
    await regions(page, 'mexico').focus();
    await press(page, 'Control+a');
    await expect(chosen(page)).toHaveText('Selected: North America, Canada, Mexico, United States, Europe, Oceania.');
    await press(page, 'Control+a');
    await expect(chosen(page)).toHaveText('No regions selected.');
    expect(await focusedKey(page)).toBe('mexico');
  });

  test('a click on the words selects or unselects the node and focuses it', async ({ page }) => {
    await page.locator('#example-regions-node-mexico-words').click();
    await expect(chosen(page)).toHaveText('Selected: Mexico.');
    await page.locator('#example-regions-node-canada-words').click();
    await expect(chosen(page)).toHaveText('Selected: Canada, Mexico.');
    await page.locator('#example-regions-node-mexico-words').click();
    await expect(chosen(page)).toHaveText('Selected: Canada.');
    expect(await focusedKey(page)).toBe('mexico');
  });
});

test.describe('pointer', () => {
  const chevron = (page, key) => files(page, key).locator(':scope > .armature-tree-row > .armature-tree-toggle');

  test('a click on the words focuses and selects the node', async ({ page }) => {
    await page.locator('#example-files-node-lib-words').click();
    await expect(page.locator('#example-files-chosen')).toHaveText('Selected: lib.');
    expect(await focusedKey(page)).toBe('lib');
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
  });

  test('a click on a chevron expands or collapses its parent and does not move focus', async ({ page }) => {
    await focusFiles(page, 'mix');
    await chevron(page, 'lib').click();
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'true');
    expect(await focusedKey(page)).toBe('mix');
    await chevron(page, 'lib').click();
    await expect(files(page, 'lib')).toHaveAttribute('aria-expanded', 'false');
    expect(await focusedKey(page)).toBe('mix');
    await expect(page.locator('#example-files-chosen')).toHaveText('No file selected.');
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
  test('a redraw keeps focus on its node and the tree one Tab stop', async ({ page }) => {
    await focusFiles(page, 'guides');
    await press(page, 'Enter', 'ArrowRight');
    await expect(files(page, 'guides')).toHaveAttribute('aria-expanded', 'true');
    await expect(files(page, 'guides')).toHaveAttribute('aria-selected', 'true');
    expect(await focusedKey(page)).toBe('guides');
    await expect(page.locator('#example-files [tabindex="0"]')).toHaveCount(1);
    await expect(files(page, 'guides')).toHaveAttribute('tabindex', '0');
  });
});

test.describe('appearance', () => {
  const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

  test('a row has the small space above and below and is at least the target size', async ({ page }) => {
    const tree = page.locator('#example-files');
    const row = files(page, 'docs').locator(':scope > .armature-tree-row');
    const padding = await row.evaluate(el => [getComputedStyle(el).paddingTop, getComputedStyle(el).paddingBottom].map(parseFloat));
    expect(padding).toEqual([await px(tree, '--armature-space-1'), await px(tree, '--armature-space-1')]);
    expect((await row.boundingBox()).height).toBeGreaterThanOrEqual(await px(tree, '--armature-target-size'));
  });

  test('the chevron starts space-2 in, is text-small wide, and the words start space-2 after it', async ({ page }) => {
    const tree = page.locator('#example-files');
    const treeBox = await tree.boundingBox();
    const space2 = await px(tree, '--armature-space-2');
    const space4 = await px(tree, '--armature-space-4');
    const small = await px(tree, '--armature-text-small');
    for (const [key, level] of [['docs', 0], ['guides', 1]]) {
      const toggle = await files(page, key).locator(':scope > .armature-tree-row > .armature-tree-toggle').boundingBox();
      const words = await page.locator(`#example-files-node-${key}-words`).boundingBox();
      expect(toggle.x - treeBox.x).toBeCloseTo(space2 + level * space4, 0);
      expect(toggle.width).toBeCloseTo(small, 0);
      expect(words.x - toggle.x).toBeCloseTo(small + space2, 0);
    }
  });

  // Stacey chose full-width rows: only the contents indent.
  test('a level-3 row spans the tree: its selected surface and focus ring start at the tree\'s inline edge', async ({ page }) => {
    const tree = page.locator('#example-files');
    await focusFiles(page, 'guides');
    await press(page, 'ArrowRight');
    await expect(files(page, 'guides')).toHaveAttribute('aria-expanded', 'true');
    await press(page, 'ArrowDown', 'Enter');
    const install = files(page, 'install');
    await expect(install).toHaveAttribute('aria-selected', 'true');
    await expect(install).toHaveAttribute('aria-level', '3');
    const row = install.locator(':scope > .armature-tree-row');
    const treeBox = await tree.boundingBox();
    const rowBox = await row.boundingBox();
    expect(rowBox.x).toBeCloseTo(treeBox.x, 0);
    expect(rowBox.width).toBeCloseTo(treeBox.width, 0);
    expect(await row.evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(tree, 'color', '--armature-selected'));
    expect(await row.evaluate(el => getComputedStyle(el).outlineStyle)).toBe('solid');
    const toggle = await row.locator(':scope > .armature-tree-toggle').boundingBox();
    const space2 = await px(tree, '--armature-space-2');
    const space4 = await px(tree, '--armature-space-4');
    expect(toggle.x - treeBox.x).toBeCloseTo(space2 + 2 * space4, 0);
  });

  test('an end node keeps the chevron space, so words at one level line up', async ({ page }) => {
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

  test('the busy spinner is text-small across, in the chevron\'s place', async ({ page }) => {
    await focusFiles(page, 'archive');
    await press(page, 'ArrowRight');
    const ring = files(page, 'archive').locator('.armature-spinner-ring');
    await expect(ring).toBeVisible();
    // The ring turns, so its bounding box grows; its laid-out size does not.
    const size = await ring.evaluate(el => [el.offsetWidth, el.offsetHeight]);
    const small = await px(page.locator('#example-files'), '--armature-text-small');
    expect(size).toEqual([small, small]);
  });

  test('a selected node has the selected surface and the accent bar at its inline start', async ({ page }) => {
    await focusFiles(page, 'readme');
    await press(page, 'Enter');
    await expect(files(page, 'readme')).toHaveAttribute('aria-selected', 'true');
    const tree = page.locator('#example-files');
    const row = files(page, 'readme').locator(':scope > .armature-tree-row');
    expect(await row.evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(tree, 'background-color', '--armature-selected'));
    const accent = await tokenValue(tree, 'color', '--armature-accent');
    const cue = await tokenValue(tree, 'width', '--armature-cue-width');
    expect(await row.evaluate(el => getComputedStyle(el).boxShadow)).toBe(`${accent} ${cue} 0px 0px 0px inset`);
  });

  test('the focus ring is drawn on the row, not around the node and its children', async ({ page }) => {
    await focusFiles(page);
    await press(page, 'ArrowDown', 'ArrowUp');
    const nodeOutline = await files(page, 'docs').evaluate(el => getComputedStyle(el).outlineStyle);
    const rowOutline = await files(page, 'docs').locator(':scope > .armature-tree-row').evaluate(el => getComputedStyle(el).outlineStyle);
    expect(nodeOutline).toBe('none');
    expect(rowOutline).toBe('solid');
  });

  test('a collapsed chevron points to the inline end and flips in a right-to-left page', async ({ page }) => {
    const icon = files(page, 'lib').locator('.armature-tree-toggle .armature-icon');
    expect(await icon.evaluate(el => getComputedStyle(el).transform)).toBe('none');
    await page.locator('#example-files').evaluate(el => el.setAttribute('dir', 'rtl'));
    expect(await icon.evaluate(el => getComputedStyle(el).transform)).toBe('matrix(-1, 0, 0, 1, 0, 0)');
  });
});
