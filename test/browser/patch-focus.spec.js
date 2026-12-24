const { test, expect, visitLive } = require('./helpers');

// A LiveView patch that moves the focused element, such as rows reordered
// or inserted around it, takes focus away from it unless the component gives
// focus back. Each case below changes the page from the server while focus
// stays where a person left it: the server event comes from a script click,
// which does not move focus.
const activeId = page => page.evaluate(() => {
  const element = document.activeElement;
  return element.id || (element.closest('[id]') ? `in:${element.closest('[id]').id}` : element.tagName);
});

async function serverClick(page, selector) {
  await page.locator(selector).first().evaluate(element => element.click());
}

// data_table and table_inspector share the ArmatureGrid hook. The
// table_inspector example can filter to one page of rows, so a sort reorders
// the same rows around the focused cell; the data_table example sorts all
// two hundred records, so a sort replaces the page.
test.describe('table_inspector', () => {
  test('a sort while a body cell has focus keeps focus on that cell', async ({ page }) => {
    const table = 'example-records-table';
    const ids = () => page.locator(`#${table} tbody tr`).evaluateAll(rows => rows.map(r => r.id));
    await visitLive(page, '/ui?node=table_inspector');
    await page.locator('#example-records-toolbar-search').fill('R-01');
    await expect(page.locator(`#${table} tbody tr`)).toHaveCount(10);
    const before = await ids();
    const kept = before[2];
    await page.locator(`#${kept} > td`).nth(2).focus();
    await serverClick(page, `#${table} thead button`);
    await expect.poll(ids).not.toEqual(before);
    expect((await ids()).indexOf(kept)).not.toBe(2);
    expect(await page.evaluate(() => document.activeElement.closest('tr')?.id)).toBe(kept);
    expect(await page.evaluate(() => document.activeElement.tagName)).toBe('TD');
  });
});

test.describe('data_table', () => {
  test('a sort while a body cell has focus keeps focus on a row still on the page', async ({ page }) => {
    const table = 'example-table';
    const ids = () => page.locator(`#${table} tbody tr`).evaluateAll(rows => rows.map(r => r.id));
    const sortSecond = () => serverClick(page, `#${table} thead th:nth-child(2) button`);
    await visitLive(page, '/ui?node=data_table');
    const before = await ids();
    await sortSecond();
    await expect.poll(ids).not.toEqual(before);
    const sorted = await ids();
    const kept = before.find((id, index) => sorted.includes(id) && sorted.indexOf(id) !== index);
    expect(kept).toBeTruthy();
    await visitLive(page, '/ui?node=data_table');
    expect(await ids()).toEqual(before);
    await page.locator(`#${kept} > td`).nth(1).focus();
    await sortSecond();
    await expect.poll(ids).toEqual(sorted);
    expect(await page.evaluate(() => document.activeElement.closest('tr')?.id)).toBe(kept);
  });
});

test.describe('tree_grid', () => {
  // The row is taken out of the page before the server redraws it, so focus
  // has already fallen to the body when the patch begins.
  test('a row whose element is replaced keeps focus on its cell', async ({ page }) => {
    await visitLive(page, '/ui?node=tree_grid');
    const cell = page.locator('#example-grid-row-readme > :nth-child(2)');
    await cell.focus();
    await expect(cell).toBeFocused();
    await page.locator('#example-grid-row-readme').evaluate(row => row.remove());
    await serverClick(page, '#example-grid thead button');
    await expect(cell).toBeFocused();
  });
});

test.describe('list_inspector', () => {
  // Widening the search keeps its clear button, so nothing but the inserted
  // rows can move focus.
  test('rows inserted above the focused row keep focus on it', async ({ page }) => {
    await visitLive(page, '/ui?node=list_inspector');
    const search = page.locator('#example-list-toolbar-search');
    await search.fill('R-1');
    await expect(page.locator('#example-list-item-R-200')).toHaveCount(0);
    const row = page.locator('#example-list-item-R-130');
    await row.focus();
    await search.evaluate(input => {
      input.value = 'R-';
      input.dispatchEvent(new Event('input', { bubbles: true }));
    });
    await expect(page.locator('#example-list-item-R-200')).toHaveCount(1);
    expect(await activeId(page)).toBe('example-list-item-R-130');
  });
});

// The toolbar's clear button disappears whenever the query empties. Focus
// moves to the search only when a person used a clear action.
test.describe('table_toolbar', () => {
  test('Clear search from the keyboard returns focus to an empty search field', async ({ page }) => {
    await visitLive(page, '/ui?node=list_inspector');
    const search = page.locator('#example-list-toolbar-search');
    await search.fill('R-1');
    await page.locator('#example-list-toolbar-clear').focus();
    await page.keyboard.press('Enter');
    await expect(page.locator('#example-list-toolbar-clear')).toHaveCount(0);
    await expect(search).toBeFocused();
    await expect(search).toHaveValue('');
  });

  test('a query emptied while focus is elsewhere leaves focus where it is', async ({ page }) => {
    await visitLive(page, '/ui?node=list_inspector');
    const search = page.locator('#example-list-toolbar-search');
    await search.fill('R-1');
    await page.locator('#example-list-item-R-130').focus();
    await search.evaluate(input => {
      input.value = '';
      input.dispatchEvent(new Event('input', { bubbles: true }));
    });
    await expect(page.locator('#example-list-toolbar-clear')).toHaveCount(0);
    expect(await activeId(page)).toBe('example-list-item-R-130');
  });
});

test.describe('toast_group', () => {
  test('new toasts keep focus on the dismiss button that has it', async ({ page }) => {
    await visitLive(page, '/ui?node=toast_group');
    await serverClick(page, '#example-toast-error');
    const dismiss = page.locator('#example-toasts button').first();
    await expect(dismiss).toBeVisible();
    await dismiss.focus();
    const focusedBefore = await activeId(page);
    for (const kind of ['warning', 'info', 'success']) {
      await serverClick(page, `#example-toast-${kind}`);
    }
    await expect(page.locator('#example-toasts button')).toHaveCount(4);
    expect(await activeId(page)).toBe(focusedBefore);
  });
});

test.describe('tabs', () => {
  test.beforeEach(async ({ page }) => {
    await visitLive(page, '/ui?node=tabs');
    await page.locator('#example-tabs-tab-growth').focus();
  });

  test('a redraw keeps focus on the tab', async ({ page }) => {
    await serverClick(page, '#example-tabs-refresh');
    await expect(page.locator('#example-tabs-panel-overview')).toContainText('Refreshed 1 times');
    expect(await activeId(page)).toBe('example-tabs-tab-growth');
  });

  test('a selection from the server keeps focus on the tab', async ({ page }) => {
    await serverClick(page, '#example-tabs-tab-notes');
    await expect(page.locator('#example-tabs-tab-notes')).toHaveAttribute('aria-selected', 'true');
    expect(await activeId(page)).toBe('example-tabs-tab-growth');
  });
});
