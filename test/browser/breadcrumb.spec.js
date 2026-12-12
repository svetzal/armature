const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Breadcrumb, on the breadcrumb example: Home, Warehouses,
// a long warehouse name and Invoices are links above the current page,
// Invoice 42. A second trail is at the top page.
const trail = page => page.getByRole('navigation', { name: 'Breadcrumb', exact: true });
const items = page => trail(page).getByRole('listitem');
const current = page => trail(page).locator('[aria-current="page"]');
const ANCESTORS = ['Home', 'Warehouses', 'Northern Ontario Regional Distribution Warehouse', 'Invoices'];

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=breadcrumb');
});

test.describe('semantics', () => {
  test('a navigation landmark named Breadcrumb holds an ordered list with one item per page', async ({ page }) => {
    await expect(trail(page).locator('> ol')).toHaveCount(1);
    await expect(items(page)).toHaveCount(5);
  });

  test('the separators are hidden from a screen reader', async ({ page }) => {
    const icons = trail(page).locator('.armature-icon');
    await expect(icons).toHaveCount(ANCESTORS.length);
    for (const icon of await icons.all()) await expect(icon).toHaveAttribute('aria-hidden', 'true');
  });

  test('a screen reader reads the pages as a list in order', async ({ page }) => {
    await expect(trail(page)).toMatchAriaSnapshot(`
      - navigation "Breadcrumb":
        - list:
          - listitem:
            - link "Home"
          - listitem:
            - link "Warehouses"
          - listitem:
            - link "Northern Ontario Regional Distribution Warehouse"
          - listitem:
            - link "Invoices"
          - listitem: Invoice 42
    `);
  });

  test('the current page is plain text marked as the current page', async ({ page }) => {
    await expect(current(page)).toHaveText('Invoice 42');
    await expect(items(page).last().getByRole('link')).toHaveCount(0);
  });

  test('a trail of one item shows only the current page', async ({ page }) => {
    const top = page.getByRole('navigation', { name: 'Breadcrumb at the top page' });
    await expect(top.getByRole('listitem')).toHaveCount(1);
    await expect(top.locator('[aria-current="page"]')).toHaveText('Home');
    await expect(top.getByRole('link')).toHaveCount(0);
    await expect(top.locator('.armature-icon')).toHaveCount(0);
  });
});

test.describe('keys', () => {
  test('Tab moves through the ancestors in order', async ({ page }) => {
    await trail(page).getByRole('link').first().focus();
    const reached = [];
    for (let index = 0; index < ANCESTORS.length; index++) {
      if (index > 0) await page.keyboard.press('Tab');
      reached.push(await page.evaluate(() => document.activeElement.textContent.trim()));
    }
    expect(reached).toEqual(ANCESTORS);
  });

  test('Tab from the last ancestor passes over the current page', async ({ page }) => {
    const last = trail(page).getByRole('link').last();
    await last.focus();
    await expect(last).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(trail(page).locator(':focus')).toHaveCount(0);
  });

  test('Shift+Tab moves back through the ancestors', async ({ page }) => {
    await trail(page).getByRole('link', { name: 'Invoices' }).focus();
    await page.keyboard.press('Shift+Tab');
    await expect(trail(page).getByRole('link', { name: ANCESTORS[2] })).toBeFocused();
  });

  test('Enter follows an ancestor link', async ({ page }) => {
    await trail(page).getByRole('link', { name: 'Warehouses' }).focus();
    await page.keyboard.press('Enter');
    await expect(page).toHaveURL(/#example-breadcrumb-warehouses$/);
  });

  for (const key of ['ArrowRight', 'ArrowLeft', 'ArrowDown', 'ArrowUp']) {
    test(`${key} does not move between items`, async ({ page }) => {
      const link = trail(page).getByRole('link', { name: 'Warehouses' });
      await link.focus();
      await page.keyboard.press(key);
      await expect(link).toBeFocused();
    });
  }
});

test.describe('appearance', () => {
  for (const scheme of ['light', 'dark']) {
    test.describe(`in ${scheme}`, () => {
      test.beforeEach(async ({ page }) => {
        await page.emulateMedia({ colorScheme: scheme });
      });

      test(`an ancestor is an underlined accent link in ${scheme}`, async ({ page }) => {
        const scope = trail(page);
        const link = scope.getByRole('link', { name: 'Home' });
        await expect(link).toHaveCSS('color', await tokenValue(scope, 'color', '--armature-accent'));
        await expect(link).toHaveCSS('text-decoration-line', 'underline');
      });

      test(`the current page is emphasised ink in ${scheme}`, async ({ page }) => {
        const scope = trail(page);
        await expect(current(page)).toHaveCSS('color', await tokenValue(scope, 'color', '--armature-ink'));
        await expect(current(page)).toHaveCSS('font-weight', await tokenValue(scope, 'font-weight', '--armature-weight-emphasis'));
      });

      test(`the current page has no underline in ${scheme}`, async ({ page }) => {
        await expect(current(page)).toHaveCSS('text-decoration-line', 'none');
      });

      test(`a separator is muted in ${scheme}`, async ({ page }) => {
        const scope = trail(page);
        await expect(scope.locator('.armature-icon').first()).toHaveCSS('color', await tokenValue(scope, 'color', '--armature-muted'));
      });
    });
  }

  test('on a wide screen the items stand in one line', async ({ page }) => {
    await page.setViewportSize({ width: 1600, height: 900 });
    const middles = new Set();
    for (const item of await items(page).all()) {
      const box = await item.boundingBox();
      middles.add(Math.round(box.y + box.height / 2));
    }
    expect(middles.size).toBe(1);
  });

  test('each ancestor is at least the target size tall', async ({ page }) => {
    const target = parseFloat(await tokenValue(trail(page), 'height', '--armature-target-size'));
    for (const link of await trail(page).getByRole('link').all()) {
      expect((await link.boundingBox()).height).toBeGreaterThanOrEqual(target);
    }
  });

  test('the items are base-size Barlow 400', async ({ page }) => {
    const scope = trail(page);
    const link = scope.getByRole('link', { name: 'Home' });
    await expect(link).toHaveCSS('font-size', await tokenValue(scope, 'font-size', '--armature-text-base'));
    await expect(link).toHaveCSS('font-weight', '400');
    await expect(link).toHaveCSS('font-family', /Barlow/);
  });

  test('a chevron sits after each ancestor', async ({ page }) => {
    await expect(trail(page).locator('.armature-icon')).toHaveCount(ANCESTORS.length);
    await expect(items(page).first().locator('.armature-icon')).toHaveCount(1);
  });

  test('no chevron follows the current page', async ({ page }) => {
    await expect(items(page).last().locator('.armature-icon')).toHaveCount(0);
  });

  test('a chevron is the size of small text', async ({ page }) => {
    const small = parseFloat(await tokenValue(trail(page), 'width', '--armature-text-small'));
    const icons = trail(page).locator('.armature-icon');
    await expect(icons).toHaveCount(ANCESTORS.length);
    for (const icon of await icons.all()) {
      const box = await icon.locator('svg').boundingBox();
      expect(box.width).toBeCloseTo(small, 1);
      expect(box.height).toBeCloseTo(small, 1);
    }
  });

  test('a chevron has the small space on each side', async ({ page }) => {
    const space = await tokenValue(trail(page), 'margin-left', '--armature-space-1');
    const icons = trail(page).locator('.armature-icon');
    await expect(icons).toHaveCount(ANCESTORS.length);
    for (const icon of await icons.all()) {
      await expect(icon).toHaveCSS('margin-left', space);
      await expect(icon).toHaveCSS('margin-right', space);
    }
  });

  test('the chevron points right in a left-to-right page', async ({ page }) => {
    await expect(trail(page).locator('.armature-icon').first()).toHaveCSS('transform', 'none');
  });

  test('the chevron points left in a right-to-left page', async ({ page }) => {
    await trail(page).evaluate(el => el.setAttribute('dir', 'rtl'));
    await expect(trail(page).locator('.armature-icon').first()).toHaveCSS('transform', 'matrix(-1, 0, 0, 1, 0, 0)');
  });
});

test.describe('a narrow screen', () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 640 });
  });

  test('the trail wraps onto more lines between items', async ({ page }) => {
    const tops = new Set();
    for (const item of await items(page).all()) tops.add(Math.round((await item.boundingBox()).y));
    expect(tops.size).toBeGreaterThan(1);
  });

  test('the trail never scrolls sideways', async ({ page }) => {
    const { scroll, client } = await trail(page).locator('> ol').evaluate(el => ({ scroll: el.scrollWidth, client: el.clientWidth }));
    expect(scroll).toBeLessThanOrEqual(client);
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);
  });

  test("a long item's words wrap within it", async ({ page }) => {
    const long = trail(page).getByRole('link', { name: ANCESTORS[2] });
    const lineHeight = await long.evaluate(el => parseFloat(getComputedStyle(el).lineHeight));
    expect((await long.boundingBox()).height).toBeGreaterThan(lineHeight * 1.5);
  });

  test('every item shows whole', async ({ page }) => {
    const list = await trail(page).locator('> ol').boundingBox();
    for (const item of await items(page).all()) {
      await expect(item).toBeVisible();
      const box = await item.boundingBox();
      expect(box.x).toBeGreaterThanOrEqual(list.x - 0.5);
      expect(box.x + box.width).toBeLessThanOrEqual(list.x + list.width + 0.5);
      expect(await item.evaluate(el => el.scrollWidth <= el.clientWidth)).toBe(true);
    }
  });
});

test.describe('a coarse pointer', () => {
  test.use({ hasTouch: true });

  const ancestorItems = async page => (await items(page).all()).slice(0, ANCESTORS.length);

  test('each link is as wide as its words', async ({ page }) => {
    for (const item of await ancestorItems(page)) {
      const link = item.getByRole('link');
      const words = await link.evaluate(el => {
        const range = document.createRange();
        range.selectNodeContents(el);
        return range.getBoundingClientRect().width;
      });
      expect((await link.boundingBox()).width).toBeCloseTo(words, 0);
    }
  });

  test('each link is at least the larger target size tall', async ({ page }) => {
    const target = parseFloat(await tokenValue(trail(page), 'height', '--armature-target-size'));
    expect(target).toBe(44);
    for (const item of await ancestorItems(page)) {
      expect((await item.getByRole('link').boundingBox()).height).toBeGreaterThanOrEqual(target);
    }
  });

  test('the gaps between items are equal', async ({ page }) => {
    const gaps = [];
    for (const item of await ancestorItems(page)) {
      const box = await item.getByRole('link').boundingBox();
      const icon = await item.locator('.armature-icon').boundingBox();
      gaps.push(Math.round((icon.x - (box.x + box.width)) * 10) / 10);
    }
    expect(new Set(gaps).size).toBe(1);
  });
});
