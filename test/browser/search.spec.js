const { test, expect, visitLive, tokenValue } = require('./helpers');

const search = page => page.locator('#example-records-toolbar-search');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=table_inspector');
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

  test('the empty state names the query', async ({ page }) => {
    await expect(page.locator('#example-records-no-results')).toContainText('No records match “no match”.');
  });

  test('the empty state offers a named clear action', async ({ page }) => {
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

  test.describe('typing after a clear', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-records-no-results-clear').focus();
      await page.keyboard.press('Enter');
      await expect(search(page)).toBeFocused();
      await page.keyboard.type('R-173');
    });

    test('searches again', async ({ page }) => {
      await expect(page.locator('#example-records-toolbar-count')).toHaveText('1 results');
    });

    test('keeps the selection', async ({ page }) => {
      await expect(page.locator('#example-records-toolbar-count')).toHaveText('1 results');
      await expect(page.locator('#example-records-selection')).toHaveText('Selected R-001, Example 037.');
    });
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
  const options = page => page.locator('#example-list-items [role=option]');
  const option = (page, id) => page.locator(`#example-list-item-${id}`);
  const selection = page => page.locator('#example-list-selection');

  test.beforeEach(async ({ page }) => {
    await visitLive(page, '/ui?node=list_inspector');
    await expect(page.locator('#example-list-toolbar-count')).toHaveText('200 results');
  });

  // "Group 2" lists 50 records by name: Example 001 (R-173), Example 005 (R-065), ...
  async function narrow(page) {
    await listSearch(page).fill('Group 2');
    await expect(page.locator('#example-list-toolbar-count')).toHaveText('50 results');
    await expect(page.locator('#example-list-items [role=option][tabindex="0"]')).toHaveCount(1);
  }

  async function tabIntoList(page) {
    await listSearch(page).focus();
    for (let step = 0; step < 4; step++) {
      await page.keyboard.press('Tab');
      const inList = await page.evaluate(() =>
        document.querySelector('#example-list-items').contains(document.activeElement));
      if (inList) return;
    }
    throw new Error('Tab did not reach the list');
  }

  test('the search input has an accessible name', async ({ page }) => {
    await expect(listSearch(page)).toHaveAccessibleName('Search records');
  });

  test('the list is one tab stop', async ({ page }) => {
    await narrow(page);
    await expect(page.locator('#example-list-items [role=option][tabindex="-1"]')).toHaveCount(49);
  });

  test('Tab enters the list on the selected option', async ({ page }) => {
    await narrow(page);
    await option(page, 'R-065').click();
    await expect(option(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
    await tabIntoList(page);
    await expect(option(page, 'R-065')).toBeFocused();
  });

  test('Tab enters the list on the first option when the selection is not listed', async ({ page }) => {
    await narrow(page);
    await tabIntoList(page);
    await expect(options(page).first()).toBeFocused();
  });

  test('Shift+Tab leaves the list', async ({ page }) => {
    await narrow(page);
    await tabIntoList(page);
    await page.keyboard.press('Shift+Tab');
    const inList = await page.evaluate(() =>
      document.querySelector('#example-list-items').contains(document.activeElement));
    expect(inList).toBe(false);
  });

  test('an option is named by its label', async ({ page }) => {
    await narrow(page);
    await expect(option(page, 'R-173')).toHaveAccessibleName('Example 001');
  });

  test('an option is described by its second line', async ({ page }) => {
    await narrow(page);
    await expect(option(page, 'R-173')).toHaveAccessibleDescription('R-173 · Group 2');
  });

  test.describe('moving from the first option', () => {
    test.beforeEach(async ({ page }) => {
      await narrow(page);
      await tabIntoList(page);
    });

    test('Down moves to the next option', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(option(page, 'R-065')).toBeFocused();
    });

    test('Down selects the next option', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(option(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
      await expect(selection(page)).toHaveText('Selected R-065, Example 005.');
    });

    test('Down shows the next option in the inspector', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(page.locator('#example-list-inspector #example-selected-record')).toContainText('R-065');
    });

    test('Up moves to the previous option', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(option(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
      await page.keyboard.press('ArrowUp');
      await expect(option(page, 'R-173')).toBeFocused();
    });

    test('Up selects the previous option', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(option(page, 'R-065')).toHaveAttribute('aria-selected', 'true');
      await page.keyboard.press('ArrowUp');
      await expect(option(page, 'R-173')).toHaveAttribute('aria-selected', 'true');
    });

    test('rapid arrows leave the focused option as the only selected one', async ({ page }) => {
      for (let step = 0; step < 3; step++) await page.keyboard.press('ArrowDown');
      await expect(options(page).nth(3)).toBeFocused();
      await expect(options(page).nth(3)).toHaveAttribute('aria-selected', 'true');
      await expect(page.locator('#example-list-items [aria-selected="true"]')).toHaveCount(1);
    });

    test('End moves to the last option', async ({ page }) => {
      await page.keyboard.press('End');
      await expect(options(page).last()).toBeFocused();
    });

    test('End selects the last option', async ({ page }) => {
      await page.keyboard.press('End');
      await expect(options(page).last()).toHaveAttribute('aria-selected', 'true');
    });

    test('End scrolls the last option into view', async ({ page }) => {
      await page.keyboard.press('End');
      await expect(options(page).last()).toBeInViewport();
    });

    test('Home moves to the first option', async ({ page }) => {
      await page.keyboard.press('End');
      await expect(options(page).last()).toHaveAttribute('aria-selected', 'true');
      await page.keyboard.press('Home');
      await expect(options(page).first()).toBeFocused();
    });

    test('Home selects the first option', async ({ page }) => {
      await page.keyboard.press('End');
      await expect(options(page).last()).toHaveAttribute('aria-selected', 'true');
      await page.keyboard.press('Home');
      await expect(options(page).first()).toHaveAttribute('aria-selected', 'true');
    });
  });

  test('focus stays on the moved-to option across the re-render', async ({ page }) => {
    await narrow(page);
    await tabIntoList(page);
    await page.keyboard.press('ArrowDown');
    await expect(selection(page)).toHaveText('Selected R-065, Example 005.');
    await expect(option(page, 'R-065')).toBeFocused();
    await expect(option(page, 'R-065')).toHaveAttribute('tabindex', '0');
  });

  test('the arrows do not wrap at the ends', async ({ page }) => {
    await narrow(page);
    await tabIntoList(page);
    await page.keyboard.press('ArrowUp');
    await expect(options(page).first()).toBeFocused();
    await page.keyboard.press('End');
    await expect(options(page).last()).toHaveAttribute('aria-selected', 'true');
    await page.keyboard.press('ArrowDown');
    await expect(options(page).last()).toBeFocused();
    await expect(options(page).last()).toHaveAttribute('aria-selected', 'true');
  });

  test('Space selects the focused option', async ({ page }) => {
    await narrow(page);
    await tabIntoList(page);
    await expect(options(page).first()).toHaveAttribute('aria-selected', 'false');
    await page.keyboard.press('Space');
    await expect(options(page).first()).toHaveAttribute('aria-selected', 'true');
  });

  test('a focused option shows a visible focus ring', async ({ page }) => {
    await narrow(page);
    await tabIntoList(page);
    const outline = await options(page).first().evaluate(el => getComputedStyle(el).outlineStyle);
    expect(outline).not.toBe('none');
  });

  test('a selected option uses the selected-row surface', async ({ page }) => {
    await narrow(page);
    await option(page, 'R-173').click();
    const selected = option(page, 'R-173');
    await expect(selected).toHaveAttribute('aria-selected', 'true');
    const surface = await tokenValue(selected, 'background-color', '--armature-selected');
    await expect(selected).toHaveCSS('background-color', surface);
  });

  test('a selected option has a marker bar', async ({ page }) => {
    await narrow(page);
    await option(page, 'R-173').click();
    const selected = option(page, 'R-173');
    await expect(selected).toHaveAttribute('aria-selected', 'true');
    await expect(selected).toHaveCSS('box-shadow', /inset/);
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

test.describe('list_row options in a listbox', () => {
  const rows = page => page.locator('#example-list-rows [role=option]');

  test.beforeEach(async ({ page }) => {
    await visitLive(page, '/ui?node=list_row');
    await expect(page.locator('#example-list-rows [role=option][tabindex="0"]')).toHaveCount(1);
    await rows(page).first().focus();
  });

  test('End moves to the last option', async ({ page }) => {
    await page.keyboard.press('End');
    await expect(rows(page).last()).toBeFocused();
  });

  test('End selects the last option', async ({ page }) => {
    await page.keyboard.press('End');
    await expect(rows(page).last()).toHaveAttribute('aria-selected', 'true');
  });
});
