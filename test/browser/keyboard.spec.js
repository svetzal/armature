const { test, expect, visitLive } = require('./helpers');

// Keys documented in the guide's keyboard table that no component-specific
// spec presses: the skip links and the pagination buttons.

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=table_inspector');
  await expect(page.locator('#example-records-toolbar-count')).toHaveText('200 results');
});

test('Enter on the shell skip link moves focus to the page heading', async ({ page }) => {
  await page.locator('.armature-skip-link').first().focus();
  await page.keyboard.press('Enter');
  await expect(page.locator('main h1')).toBeFocused();
});

test('Enter on the inspector skip link moves focus to the inspector', async ({ page }) => {
  await page.locator('#example-records a[href="#example-records-inspector"]').focus();
  await page.keyboard.press('Enter');
  await expect(page.locator('#example-records-inspector')).toBeFocused();
});

test.describe('pagination', () => {
  const range = page => page.locator('#example-records-pagination-range');
  const previous = page => page.locator('#example-records-pagination-previous');
  const next = page => page.locator('#example-records-pagination-next');

  test('Enter on Next shows the next page', async ({ page }) => {
    await next(page).focus();
    await page.keyboard.press('Enter');
    await expect(range(page)).toHaveText('26–50 of 200');
  });

  test('Enter on Next keeps focus', async ({ page }) => {
    await next(page).focus();
    await page.keyboard.press('Enter');
    await expect(range(page)).toHaveText('26–50 of 200');
    await expect(next(page)).toBeFocused();
  });

  test('Space on Previous shows the previous page', async ({ page }) => {
    await next(page).click();
    await expect(range(page)).toHaveText('26–50 of 200');
    await previous(page).focus();
    await page.keyboard.press('Space');
    await expect(range(page)).toHaveText('1–25 of 200');
  });

  test('Previous is marked disabled on the first page', async ({ page }) => {
    await expect(previous(page)).toHaveAttribute('aria-disabled', 'true');
  });

  test('Tab reaches Previous on the first page', async ({ page }) => {
    await page.locator('#example-records-pagination-size').focus();
    await page.keyboard.press('Tab');
    await expect(previous(page)).toBeFocused();
  });

  test.describe('onto the last page', () => {
    // "Group 2" lists 50 records: two pages of 25.
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-records-toolbar-search').fill('Group 2');
      await expect(page.locator('#example-records-toolbar-count')).toHaveText('50 results');
      await next(page).focus();
      await page.keyboard.press('Enter');
      await expect(range(page)).toHaveText('26–50 of 50');
    });

    test('Next keeps focus', async ({ page }) => {
      await expect(next(page)).toHaveAttribute('aria-disabled', 'true');
      await expect(next(page)).toBeFocused();
    });

    test('Enter on the disabled Next does nothing', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(range(page)).toHaveText('26–50 of 50');
      await expect(next(page)).toBeFocused();
    });

    test('Space on the disabled Next does nothing', async ({ page }) => {
      await page.keyboard.press('Space');
      await expect(range(page)).toHaveText('26–50 of 50');
      await expect(next(page)).toBeFocused();
    });

    test('the disabled Next keeps the disabled look', async ({ page }) => {
      const border = await next(page).evaluate(el => getComputedStyle(el).borderTopStyle);
      expect(border).toBe('dashed');
    });
  });
});

// The UX contract's Skip links: each is visible only while it has focus.
for (const [node, id] of [['table_inspector', 'example-records'], ['list_inspector', 'example-list']]) {
  test.describe(`${node} skip link`, () => {
    const link = page => page.locator(`#${id} a[href="#${id}-inspector"]`);

    test.beforeEach(async ({ page }) => {
      await visitLive(page, `/ui?node=${node}`);
    });

    async function drawn(locator) {
      return locator.evaluate(el => {
        const style = getComputedStyle(el);
        const box = el.getBoundingClientRect();
        return { clip: style.clipPath, position: style.position, width: box.width, height: box.height };
      });
    }

    test('is clipped away at rest', async ({ page }) => {
      expect((await drawn(link(page))).clip).not.toBe('none');
    });

    test('is out of the flow at rest', async ({ page }) => {
      expect((await drawn(link(page))).position).toBe('absolute');
    });

    test('shows while it has focus', async ({ page }) => {
      await link(page).focus();
      const focused = await drawn(link(page));
      expect(focused.clip).toBe('none');
      expect(focused.width).toBeGreaterThan(0);
    });

    test('stays inside its inspector workflow while it has focus', async ({ page }) => {
      await link(page).focus();
      const inside = await link(page).evaluate((el, workflow) => {
        const outer = document.getElementById(workflow).getBoundingClientRect();
        const box = el.getBoundingClientRect();
        return box.left >= outer.left && box.right <= outer.right && box.top >= outer.top && box.bottom <= outer.bottom;
      }, id);
      expect(inside).toBe(true);
    });

    test('Enter moves focus to the details region', async ({ page }) => {
      await link(page).focus();
      await page.keyboard.press('Enter');
      await expect(page.locator(`#${id}-inspector`)).toBeFocused();
    });
  });
}
