const { test, expect, visitLive } = require('./helpers');

const stops = page => page.locator('#example-toolbar-actions [tabindex="0"]');

test('without the hook every toolbar control is its own Tab stop', async ({ page }) => {
  await page.goto('/fixtures');
  await expect(page.locator('#plain-toolbar [tabindex]')).toHaveCount(0);
  await page.locator('#theme-three-auto').focus();
  await page.keyboard.press('Tab');
  await expect(page.locator('#plain-add')).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(page.locator('#plain-more')).toBeFocused();
});

test.describe('with the hook', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/ui?node=toolbar');
    await expect(stops(page)).toHaveCount(1);
  });

  test('the toolbar is one tab stop', async ({ page }) => {
    await expect(stops(page)).toHaveAttribute('id', 'example-toolbar-add');
    await expect(page.locator('#example-toolbar-actions button[tabindex="-1"]')).toHaveCount(3);
  });

  test('Right moves to the next control', async ({ page }) => {
    await page.locator('#example-toolbar-add').focus();
    await page.keyboard.press('ArrowRight');
    await expect(page.locator('#example-toolbar-edit')).toBeFocused();
  });

  test('Right skips a disabled control', async ({ page }) => {
    await expect(page.locator('#example-toolbar-delete')).toBeDisabled();
    await page.locator('#example-toolbar-edit').focus();
    await page.keyboard.press('ArrowRight');
    await expect(page.locator('#example-toolbar-hidden')).toBeFocused();
  });

  test('the control an arrow key reaches becomes the tab stop', async ({ page }) => {
    await page.locator('#example-toolbar-add').focus();
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('ArrowRight');
    await expect(stops(page)).toHaveAttribute('id', 'example-toolbar-hidden');
  });

  test('arrow keys wrap at the ends', async ({ page }) => {
    await page.locator('#example-toolbar-add').focus();
    await page.keyboard.press('ArrowLeft');
    await expect(page.locator('#example-toolbar-more')).toBeFocused();
    await page.keyboard.press('ArrowRight');
    await expect(page.locator('#example-toolbar-add')).toBeFocused();
  });

  test('End reaches the last control', async ({ page }) => {
    await page.locator('#example-toolbar-edit').focus();
    await page.keyboard.press('End');
    await expect(page.locator('#example-toolbar-more')).toBeFocused();
  });

  test('Home reaches the first control', async ({ page }) => {
    await page.locator('#example-toolbar-edit').focus();
    await page.keyboard.press('Home');
    await expect(page.locator('#example-toolbar-add')).toBeFocused();
  });

  test('Tab leaves the toolbar from its tab stop', async ({ page }) => {
    await page.locator('#example-toolbar-edit').focus();
    await page.keyboard.press('Tab');
    const inside = await page.evaluate(() =>
      document.querySelector('#example-toolbar-actions').contains(document.activeElement));
    expect(inside).toBe(false);
    await page.keyboard.press('Shift+Tab');
    await expect(page.locator('#example-toolbar-edit')).toBeFocused();
  });

  test.describe('a LiveView patch that enables a control', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-toolbar-add').focus();
      await page.keyboard.press('Enter');
      await expect(page.getByText('Added an item. Items: 1.')).toBeVisible();
      await expect(page.locator('#example-toolbar-delete')).toBeEnabled();
    });

    test('keeps the toolbar one tab stop', async ({ page }) => {
      await expect(stops(page)).toHaveCount(1);
    });

    test('keeps the tab stop on its control', async ({ page }) => {
      await expect(stops(page)).toHaveAttribute('id', 'example-toolbar-add');
    });

    test('keeps the enabled control out of the tab order', async ({ page }) => {
      await expect(page.locator('#example-toolbar-delete')).toHaveAttribute('tabindex', '-1');
    });

    test('lets the arrow keys reach the enabled control', async ({ page }) => {
      await page.keyboard.press('End');
      await page.keyboard.press('ArrowLeft');
      await page.keyboard.press('ArrowLeft');
      await expect(page.locator('#example-toolbar-delete')).toBeFocused();
    });
  });

  test.describe('Space on a toggle', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-toolbar-hidden').focus();
      await page.keyboard.press('Space');
    });

    test('exposes its pressed state', async ({ page }) => {
      await expect(page.locator('#example-toolbar-hidden')).toHaveAttribute('aria-pressed', 'true');
    });

    test('tells the application', async ({ page }) => {
      await expect(page.getByText('Hidden items shown.')).toBeVisible();
    });

    test('keeps it the tab stop', async ({ page }) => {
      await expect(page.locator('#example-toolbar-hidden')).toHaveAttribute('aria-pressed', 'true');
      await expect(stops(page)).toHaveAttribute('id', 'example-toolbar-hidden');
    });
  });

  test.describe('in a vertical toolbar', () => {
    const control = (page, n) => page.locator('#example-toolbar-vertical').locator('button').nth(n);

    test('Right does not move focus', async ({ page }) => {
      await control(page, 0).focus();
      await page.keyboard.press('ArrowRight');
      await expect(control(page, 0)).toBeFocused();
    });

    test('Down moves to the next control', async ({ page }) => {
      await control(page, 0).focus();
      await page.keyboard.press('ArrowDown');
      await expect(control(page, 1)).toBeFocused();
    });

    test('Up moves to the previous control', async ({ page }) => {
      await control(page, 1).focus();
      await page.keyboard.press('ArrowUp');
      await expect(control(page, 0)).toBeFocused();
    });
  });
});

test.describe('icon button size', () => {
  const size = page => page.locator('#example-icon-add').evaluate(el => {
    const r = el.getBoundingClientRect();
    return [Math.round(r.width), Math.round(r.height)];
  });

  test.beforeEach(async ({ page }) => {
    await page.goto('/ui?node=icon_button');
  });

  test('an icon button is 32px square', async ({ page }) => {
    expect(await size(page)).toEqual([32, 32]);
  });

  test('an icon button is 44px square on a narrow viewport', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 800 });
    expect(await size(page)).toEqual([44, 44]);
  });
});

test('a pressed icon button differs by shape', async ({ page }) => {
  // The click goes to the server, so the page must be connected first.
  await visitLive(page, '/ui?node=icon_button');
  const toggle = page.locator('#example-icon-toggle');
  const shadow = () => toggle.evaluate(el => getComputedStyle(el).boxShadow);
  const before = await shadow();
  await toggle.click();
  await expect(toggle).toHaveAttribute('aria-pressed', 'true');
  await page.mouse.move(0, 0);
  // An inset line shows the state without relying on colour.
  await expect.poll(shadow).not.toBe(before);
  expect(await shadow()).toContain('inset');
});
