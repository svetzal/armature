const { test, expect, visitLive, tokenValue } = require('./helpers');

// The tabs example: Overview, Growth and Notes in a horizontal tab list, a
// Refresh button that redraws the Overview panel, and Alder, Birch and Cedar
// in a vertical tab list.
const tab = (page, key) => page.locator(`#example-tabs-tab-${key}`);
const panel = (page, key) => page.locator(`#example-tabs-panel-${key}`);
const treeTab = (page, key) => page.locator(`#example-tree-tabs-tab-${key}`);
const refresh = page => page.locator('#example-tabs-refresh');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=tabs');
});

async function focusOn(page, locator, ...keys) {
  await locator.focus();
  for (const key of keys) await page.keyboard.press(key);
}


test.describe('semantics', () => {
  test('the tab list is named', async ({ page }) => {
    await expect(page.getByRole('tablist', { name: 'Example record' })).toBeVisible();
  });

  test('each tab reports whether it is selected', async ({ page }) => {
    await expect(page.getByRole('tab', { name: 'Overview', selected: true })).toBeVisible();
    await expect(page.getByRole('tab', { name: 'Growth', selected: false })).toBeVisible();
  });

  test('a tab panel is named by its tab', async ({ page }) => {
    await expect(page.getByRole('tabpanel', { name: 'Overview' })).toBeVisible();
  });

  test('only the selected tab panel shows', async ({ page }) => {
    await expect(panel(page, 'overview')).toBeVisible();
    await expect(panel(page, 'growth')).toBeHidden();
    await expect(panel(page, 'notes')).toBeHidden();
  });
});

test.describe('Tab', () => {
  test('Tab enters the tab list on the selected tab', async ({ page }) => {
    await focusOn(page, refresh(page), 'Tab');
    await expect(tab(page, 'overview')).toBeFocused();
  });

  test('Tab from the selected tab moves into the panel', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'Tab');
    await expect(panel(page, 'overview')).toBeFocused();
  });

  test('Tab from a focused tab that is not selected moves into the panel', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'Tab');
    await expect(panel(page, 'overview')).toBeFocused();
  });

  test('Shift+Tab from the panel returns to the selected tab', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'Tab', 'Shift+Tab');
    await expect(tab(page, 'overview')).toBeFocused();
  });

  test('Shift+Tab from a focused tab leaves the tab list', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'Shift+Tab');
    await expect(refresh(page)).toBeFocused();
  });
});

test.describe('arrow keys', () => {
  test('Right moves focus to the next tab without selecting it', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight');
    await expect(tab(page, 'growth')).toBeFocused();
    await expect(tab(page, 'overview')).toHaveAttribute('aria-selected', 'true');
    await expect(panel(page, 'overview')).toBeVisible();
  });

  test('Left moves focus to the previous tab', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'ArrowRight', 'ArrowLeft');
    await expect(tab(page, 'growth')).toBeFocused();
  });

  test('Right wraps from the last tab to the first', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'End', 'ArrowRight');
    await expect(tab(page, 'overview')).toBeFocused();
  });

  test('Left wraps from the first tab to the last', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowLeft');
    await expect(tab(page, 'notes')).toBeFocused();
  });

  for (const key of ['ArrowUp', 'ArrowDown']) {
    test(`${key} does nothing in a horizontal tab list`, async ({ page }) => {
      await focusOn(page, tab(page, 'overview'), key);
      await expect(tab(page, 'overview')).toBeFocused();
    });
  }

  test('End goes to the last tab', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'End');
    await expect(tab(page, 'notes')).toBeFocused();
  });

  test('Home goes to the first tab', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'End');
    await expect(tab(page, 'notes')).toBeFocused();
    await page.keyboard.press('Home');
    await expect(tab(page, 'overview')).toBeFocused();
  });

  test('a modified arrow key keeps its browser meaning', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'Alt+ArrowRight');
    await expect(tab(page, 'overview')).toBeFocused();
  });
});

test.describe('activation', () => {
  test.describe('Enter on a focused tab', () => {
    test.beforeEach(async ({ page }) => {
      await focusOn(page, tab(page, 'overview'), 'ArrowRight');
    });

    test('selects the tab', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(tab(page, 'growth')).toHaveAttribute('aria-selected', 'true');
      await expect(tab(page, 'overview')).toHaveAttribute('aria-selected', 'false');
    });

    test("shows the tab's panel in place of the last one", async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(panel(page, 'growth')).toBeVisible();
      await expect(panel(page, 'overview')).toBeHidden();
    });

    test('keeps focus on the tab', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(panel(page, 'growth')).toBeVisible();
      await expect(tab(page, 'growth')).toBeFocused();
    });
  });

  test('Space selects the focused tab', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'End', 'Space');
    await expect(tab(page, 'notes')).toHaveAttribute('aria-selected', 'true');
    await expect(panel(page, 'notes')).toHaveText('No notes yet.');
    await expect(tab(page, 'notes')).toBeFocused();
  });

  test.describe('Tab after a new selection', () => {
    test.beforeEach(async ({ page }) => {
      await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'Enter');
      await expect(panel(page, 'growth')).toBeVisible();
    });

    test('moves from the selected tab into its panel', async ({ page }) => {
      await page.keyboard.press('Tab');
      await expect(panel(page, 'growth')).toBeFocused();
    });

    test("moves from the panel to the panel's content", async ({ page }) => {
      await page.keyboard.press('Tab');
      await expect(panel(page, 'growth')).toBeFocused();
      await page.keyboard.press('Tab');
      await expect(page.getByRole('link', { name: 'Read about growth' })).toBeFocused();
    });

    test('enters the tab list on the newly selected tab', async ({ page }) => {
      await focusOn(page, refresh(page), 'Tab');
      await expect(tab(page, 'growth')).toBeFocused();
    });
  });

  test('a click selects a tab', async ({ page }) => {
    await tab(page, 'notes').click();
    await expect(tab(page, 'notes')).toHaveAttribute('aria-selected', 'true');
    await expect(panel(page, 'notes')).toBeVisible();
  });

  test('leaving the tab list makes the selected tab the Tab stop again', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'Tab');
    await expect(tab(page, 'growth')).toHaveAttribute('tabindex', '-1');
    await expect(tab(page, 'overview')).toHaveAttribute('tabindex', '0');
  });

  test('a redraw keeps the focused tab as the Tab stop', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight');
    await refresh(page).evaluate(button => button.click());
    await expect(panel(page, 'overview')).toHaveText('Refreshed 1 times.');
    await expect(tab(page, 'growth')).toBeFocused();
    await expect(tab(page, 'growth')).toHaveAttribute('tabindex', '0');
    await page.keyboard.press('Shift+Tab');
    await expect(refresh(page)).toBeFocused();
  });
});

test('a redraw while focus is elsewhere keeps the selected tab as the Tab stop', async ({ page }) => {
  await focusOn(page, refresh(page), 'Enter');
  await expect(panel(page, 'overview')).toHaveText('Refreshed 1 times.');
  await page.keyboard.press('Tab');
  await expect(tab(page, 'overview')).toBeFocused();
});

test.describe('vertical', () => {
  test('Down moves focus to the next tab', async ({ page }) => {
    await focusOn(page, treeTab(page, 'alder'), 'ArrowDown');
    await expect(treeTab(page, 'birch')).toBeFocused();
  });

  test('Up moves focus to the previous tab', async ({ page }) => {
    await focusOn(page, treeTab(page, 'alder'), 'ArrowDown', 'ArrowDown', 'ArrowUp');
    await expect(treeTab(page, 'birch')).toBeFocused();
  });

  test('Up wraps from the first tab to the last', async ({ page }) => {
    await focusOn(page, treeTab(page, 'alder'), 'ArrowUp');
    await expect(treeTab(page, 'cedar')).toBeFocused();
  });

  test('Down wraps from the last tab to the first', async ({ page }) => {
    await focusOn(page, treeTab(page, 'alder'), 'ArrowUp', 'ArrowDown');
    await expect(treeTab(page, 'alder')).toBeFocused();
  });

  for (const key of ['ArrowLeft', 'ArrowRight']) {
    test(`${key} does nothing in a vertical tab list`, async ({ page }) => {
      await focusOn(page, treeTab(page, 'alder'), key);
      await expect(treeTab(page, 'alder')).toBeFocused();
    });
  }

  test('the tab list stands at the panel inline start', async ({ page }) => {
    const list = await page.getByRole('tablist', { name: 'Trees' }).boundingBox();
    const shown = await page.locator('#example-tree-tabs-panel-alder').boundingBox();
    expect(list.x + list.width).toBeLessThanOrEqual(shown.x);
  });
});

test.describe('appearance', () => {
  // Overview is the selected tab and Growth another one.
  async function look(page, key) {
    return tab(page, key).evaluate(element => {
      const bar = getComputedStyle(element, '::after');
      return {
        words: getComputedStyle(element).color,
        bar: bar.content,
        barColour: bar.backgroundColor,
        barHeight: bar.height,
        barWidth: parseFloat(bar.width),
        tabWidth: element.getBoundingClientRect().width,
      };
    });
  }

  test('the selected tab has ink words', async ({ page }) => {
    const ink = await tokenValue(page.locator('#example-tabs'), 'color', '--armature-ink');
    expect((await look(page, 'overview')).words).toBe(ink);
  });

  test('the selected tab has a selected-cue bar across its width', async ({ page }) => {
    const cue = await tokenValue(page.locator('#example-tabs'), 'color', '--armature-selected-cue');
    const selected = await look(page, 'overview');
    expect(selected.barColour).toBe(cue);
    expect(selected.barHeight).toBe('3px');
    expect(selected.barWidth).toBeCloseTo(selected.tabWidth, 0);
  });

  test('an unselected tab has muted words', async ({ page }) => {
    const muted = await tokenValue(page.locator('#example-tabs'), 'color', '--armature-muted');
    expect((await look(page, 'growth')).words).toBe(muted);
  });

  test('an unselected tab has no bar', async ({ page }) => {
    expect((await look(page, 'growth')).bar).toBe('none');
  });

  test('a vertical tab list puts the bar along the inline-end edge', async ({ page }) => {
    const bar = await treeTab(page, 'alder').evaluate(element => {
      const style = getComputedStyle(element, '::after');
      return { width: style.width, height: parseFloat(style.height), tab: element.getBoundingClientRect().height };
    });
    expect(bar.width).toBe('3px');
    expect(bar.height).toBeCloseTo(bar.tab, 0);
  });

  test('a tab is at least the target size tall', async ({ page }) => {
    const box = await tab(page, 'overview').boundingBox();
    expect(box.height).toBeGreaterThanOrEqual(24);
  });
});
