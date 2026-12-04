const { test, expect } = require('./helpers');

// The tabs example: Overview, Growth and Notes in a horizontal tab list, a
// Refresh button that redraws the Overview panel, and Alder, Birch and Cedar
// in a vertical tab list.
const tab = (page, key) => page.locator(`#example-tabs-tab-${key}`);
const panel = (page, key) => page.locator(`#example-tabs-panel-${key}`);
const treeTab = (page, key) => page.locator(`#example-tree-tabs-tab-${key}`);
const refresh = page => page.locator('#example-tabs-refresh');

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=tabs');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
});

async function focusOn(page, locator, ...keys) {
  await locator.focus();
  for (const key of keys) await page.keyboard.press(key);
}

async function tokenColour(page, token) {
  return page.evaluate(name => {
    const probe = document.createElement('span');
    probe.style.color = `var(${name})`;
    document.querySelector('#example-tabs').appendChild(probe);
    const colour = getComputedStyle(probe).color;
    probe.remove();
    return colour;
  }, token);
}

test.describe('semantics', () => {
  test('a named tab list of tabs, each controlling its panel', async ({ page }) => {
    await expect(page.getByRole('tablist', { name: 'Example record' })).toBeVisible();
    await expect(page.getByRole('tab', { name: 'Overview', selected: true })).toBeVisible();
    await expect(page.getByRole('tab', { name: 'Growth', selected: false })).toBeVisible();
    await expect(page.getByRole('tabpanel', { name: 'Overview' })).toBeVisible();
  });

  test('only the selected tab panel shows', async ({ page }) => {
    await expect(panel(page, 'overview')).toBeVisible();
    await expect(panel(page, 'growth')).toBeHidden();
    await expect(panel(page, 'notes')).toBeHidden();
  });
});

test.describe('Tab', () => {
  test('the tab list is one Tab stop, on the selected tab', async ({ page }) => {
    await focusOn(page, refresh(page), 'Tab');
    await expect(tab(page, 'overview')).toBeFocused();
  });

  test('Tab from the selected tab moves into the panel', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'Tab');
    await expect(panel(page, 'overview')).toBeFocused();
  });

  test('Tab from a tab that is focused, not selected, moves into the panel', async ({ page }) => {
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

  test('Up and Down do nothing in a horizontal tab list', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowDown', 'ArrowUp');
    await expect(tab(page, 'overview')).toBeFocused();
  });

  test('Home and End go to the first and last tab', async ({ page }) => {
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
  test('Enter selects the focused tab and shows its panel', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'Enter');
    await expect(tab(page, 'growth')).toHaveAttribute('aria-selected', 'true');
    await expect(tab(page, 'overview')).toHaveAttribute('aria-selected', 'false');
    await expect(panel(page, 'growth')).toBeVisible();
    await expect(panel(page, 'overview')).toBeHidden();
    await expect(tab(page, 'growth')).toBeFocused();
  });

  test('Space selects the focused tab', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'End', 'Space');
    await expect(tab(page, 'notes')).toHaveAttribute('aria-selected', 'true');
    await expect(panel(page, 'notes')).toHaveText('No notes yet.');
    await expect(tab(page, 'notes')).toBeFocused();
  });

  test('the newly selected tab is the Tab stop, and Tab reaches its panel and content', async ({ page }) => {
    await focusOn(page, tab(page, 'overview'), 'ArrowRight', 'Enter');
    await expect(panel(page, 'growth')).toBeVisible();
    await page.keyboard.press('Tab');
    await expect(panel(page, 'growth')).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(page.getByRole('link', { name: 'Read about growth' })).toBeFocused();
    await focusOn(page, refresh(page), 'Tab');
    await expect(tab(page, 'growth')).toBeFocused();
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
  test('Down and Up move focus and wrap', async ({ page }) => {
    await focusOn(page, treeTab(page, 'alder'), 'ArrowDown');
    await expect(treeTab(page, 'birch')).toBeFocused();
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('ArrowUp');
    await expect(treeTab(page, 'cedar')).toBeFocused();
    await page.keyboard.press('ArrowDown');
    await expect(treeTab(page, 'alder')).toBeFocused();
  });

  test('Left and Right do nothing', async ({ page }) => {
    await focusOn(page, treeTab(page, 'alder'), 'ArrowRight', 'ArrowLeft');
    await expect(treeTab(page, 'alder')).toBeFocused();
  });

  test('the tab list stands at the panel inline start', async ({ page }) => {
    const list = await page.getByRole('tablist', { name: 'Trees' }).boundingBox();
    const shown = await page.locator('#example-tree-tabs-panel-alder').boundingBox();
    expect(list.x + list.width).toBeLessThanOrEqual(shown.x);
  });
});

test.describe('appearance', () => {
  test('the selected tab has ink words and a selected-cue bar; the others are muted', async ({ page }) => {
    const ink = await tokenColour(page, '--armature-ink');
    const muted = await tokenColour(page, '--armature-muted');
    const cue = await tokenColour(page, '--armature-selected-cue');
    const style = await page.evaluate(() => {
      const selected = document.querySelector('#example-tabs-tab-overview');
      const other = document.querySelector('#example-tabs-tab-growth');
      const bar = getComputedStyle(selected, '::after');
      const box = selected.getBoundingClientRect();
      return {
        selected: getComputedStyle(selected).color,
        other: getComputedStyle(other).color,
        bar: bar.backgroundColor,
        barHeight: bar.height,
        barWidth: parseFloat(bar.width),
        tabWidth: box.width,
        otherBar: getComputedStyle(other, '::after').content,
      };
    });
    expect(style.selected).toBe(ink);
    expect(style.other).toBe(muted);
    expect(style.bar).toBe(cue);
    expect(style.barHeight).toBe('3px');
    expect(style.barWidth).toBeCloseTo(style.tabWidth, 0);
    expect(style.otherBar).toBe('none');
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
