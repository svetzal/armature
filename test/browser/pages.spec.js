const { test, expect } = require('./helpers');
const { buildPages } = require('../../scripts/pages/build');

test.describe.configure({ mode: 'default' });
test.beforeAll(async ({ browser, request }) => {
  test.setTimeout(120000);
  await buildPages(browser, request);
});

test('every registered component has a standalone page', async ({ page, request }) => {
  await page.goto('/armature/index.html');
  const links = await page.locator('[id^="catalogue-node-"]').evaluateAll(nodes =>
    nodes.map(a => [a.href, a.textContent.trim()]));
  expect(links.length).toBeGreaterThan(0);
  for (const [url, id] of links) {
    const response = await request.get(url);
    expect(response.ok(), url).toBeTruthy();
    const html = await response.text();
    expect(html).toContain(`<title>${id} · Armature</title>`);
    expect(html).not.toMatch(/data-phx-session|csrf-token|\/browser\/|\/ui\?/);
  }
});

test('relationship links navigate across levels', async ({ page }) => {
  await page.goto('/armature/index.html');
  await page.locator('#catalogue-level-template').click();
  await page.locator('#catalogue-node-table_inspector').click();
  await page.locator('#catalogue-uses a').first().click();
  await page.locator('#catalogue-used-by').getByText('table_inspector', { exact: true }).click();
  await expect(page.locator('h1').first()).toHaveText('table_inspector');
});

for (const action of ['Enter', 'Go']) {
  test(`mobile component navigation with ${action}`, async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 800 });
    await page.goto('/armature/index.html');
    const picker = page.locator('#catalogue-components-choice');
    await picker.selectOption('component-button.html');
    if (action === 'Enter') await picker.press('Enter');
    else await page.locator('#catalogue-components-go').click();
    await expect(page).toHaveURL(/\/armature\/component-button.html$/);
  });
}

test('isolated previews follow the chosen theme across pages', async ({ page }) => {
  await page.goto('/armature/tokens.html');
  await page.locator('#catalogue-theme-dark').check();
  await page.goto('/armature/component-app_shell.html');
  const root = page.frameLocator('iframe').first().locator('html');
  await expect(root).toHaveAttribute('data-armature-theme', 'dark');
  await page.locator('#catalogue-theme-auto').check();
  await expect(root).not.toHaveAttribute('data-armature-theme');
});

test('preview width updates the embedded document', async ({ page }) => {
  await page.goto('/armature/component-app_shell.html');
  await page.locator('#catalogue-preview-width').selectOption('375');
  await expect(page.locator('iframe').first()).toHaveAttribute('width', '375');
  await expect(page.locator('#catalogue-preview-status')).toHaveText('Preview width: 375px');
});

test('example form submissions stay on the static page', async ({ page }) => {
  await page.goto('/armature/component-table_toolbar.html');
  const search = page.locator('#example-toolbar-search');
  await search.fill('local draft');
  await search.press('Enter');
  await expect(search).toHaveValue('local draft');
  await expect(page).toHaveURL(/component-table_toolbar.html$/);
});
