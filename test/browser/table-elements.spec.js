const { test, expect, visitLive } = require('./helpers');

const toggle = (page, name) => page.getByRole('button', { name: 'Notes for ' + name });
const sort = page => page.getByRole('button', { name: 'Sort by Name' });

test.describe('table with independent forms', () => {
  test.beforeEach(async ({ page }) => {
    await visitLive(page, '/ui?node=table_detail');
  });

  test('Tab reaches each native control in reading order', async ({ page }) => {
    await page.locator('#example-notes-scroll').focus();
    await page.keyboard.press('Tab');
    await expect(sort(page)).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(page.getByRole('link', { name: 'Alder' })).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(toggle(page, 'Alder')).toBeFocused();
    await page.keyboard.press('Space');
    await expect(toggle(page, 'Alder')).toHaveAttribute('aria-expanded', 'true');
    await page.keyboard.press('Tab');
    await expect(page.getByRole('textbox', { name: 'Note for Alder' })).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await page.keyboard.press('Enter');
    await expect(page.locator('#note-Alder')).toBeHidden();
    await expect(toggle(page, 'Alder')).toBeFocused();
  });

  test('sorting keeps a draft with its record', async ({ page }) => {
    await toggle(page, 'Alder').click();
    await page.locator('#text-Alder').fill('Draft');
    await sort(page).press('Enter');
    await expect(page.locator('#example-notes th[aria-sort]')).toHaveAttribute('aria-sort', 'descending');
    await expect(page.getByRole('rowheader').first()).toHaveText('Cedar');
    await expect(page.locator('#text-Alder')).toHaveValue('Draft');
    await sort(page).press('Space');
    await expect(page.getByRole('rowheader').first()).toHaveText('Alder');
  });

  test('saving one note leaves the other form open', async ({ page }) => {
    await toggle(page, 'Alder').click();
    await toggle(page, 'Birch').click();
    await page.locator('#text-Birch').fill('East bank');
    await page.locator('#text-Birch').press('Enter');
    await expect(page.locator('#edit-Birch [role=status]')).toHaveText('Saved for Birch: East bank');
    await toggle(page, 'Birch').click();
    await expect(page.locator('#edit-Birch')).toHaveCount(0);
    await expect(page.locator('#text-Alder')).toBeVisible();
  });

  test('a reader has no editing controls or detail target', async ({ page }) => {
    await expect(page.locator('#notes-Cedar')).toBeVisible();
    await expect(page.locator('#notes-Cedar button, #note-Cedar')).toHaveCount(0);
  });

  test('row headers share cell spacing', async ({ page }) => {
    const styles = await page.locator('#notes-Alder tr:first-child > *').evaluateAll(cells =>
      cells.map(cell => [getComputedStyle(cell).padding, getComputedStyle(cell).borderBottom]));
    expect(styles[0]).toEqual(styles[1]);
  });

  test('a narrow table keeps the form inside the visible scroll region', async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 800 });
    await toggle(page, 'Alder').click();
    await expect(page.locator('#text-Alder')).toBeVisible();
    await expect(page.locator('#example-notes th.armature-note-access')).toBeHidden();
    await expect(page.locator('#notes-Alder td.armature-note-access')).toBeHidden();
    const scroll = page.locator('#example-notes-scroll');
    await scroll.evaluate(el => { el.scrollLeft = el.scrollWidth; });
    const region = await scroll.boundingBox();
    const form = await page.locator('#edit-Alder').boundingBox();
    expect(form.x).toBeGreaterThanOrEqual(region.x);
    expect(form.x + form.width).toBeLessThanOrEqual(region.x + region.width);
    await expect(page.locator('#edit-Alder')).toHaveCSS('white-space', 'normal');
  });
});

test('toolbar delays filtering until typing pauses', async ({ page }) => {
  await visitLive(page, '/ui?node=table_toolbar');
  const input = page.locator('#example-toolbar-search');
  await expect(input).toHaveAccessibleName('Search records');
  await expect(input).toHaveAttribute('placeholder', 'Name or identifier');
  await expect(input).toHaveAttribute('maxlength', '80');
  await input.fill('R-001');
  expect(await page.locator('#example-toolbar-count').textContent()).toBe('200 results');
  await expect(page.locator('#example-toolbar-count')).toHaveText('1 results');
});
