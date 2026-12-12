const { test, expect, visitLive, tokenValue } = require('./helpers');

// The action_menu example: Rename, Duplicate and a disabled Download in an
// "Edit" group, then Archive (error tone) in a "Remove" group.
const trigger = page => page.locator('#example-menu-trigger');
const menu = page => page.locator('#example-menu-menu');
const item = (page, name) => page.locator(`#example-menu-${name}`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=action_menu');
  await expect(page.getByText('No menu action yet.')).toBeVisible();
});

async function openWith(page, key) {
  await trigger(page).focus();
  await page.keyboard.press(key);
  await expect(menu(page)).toBeVisible();
}

test.describe('semantics', () => {
  test('the trigger is a named menu button', async ({ page }) => {
    await expect(trigger(page)).toHaveAccessibleName('Actions for the example record');
    await expect(trigger(page)).toHaveAttribute('aria-haspopup', 'menu');
    await expect(trigger(page)).toHaveAttribute('aria-expanded', 'false');
  });

  test('the open menu is named by its trigger', async ({ page }) => {
    await openWith(page, 'Enter');
    await expect(page.getByRole('menu', { name: 'Actions for the example record' })).toBeVisible();
    await expect(menu(page).getByRole('menuitem')).toHaveCount(4);
  });

  test('the trigger reports the open menu as expanded', async ({ page }) => {
    await openWith(page, 'Enter');
    await expect(trigger(page)).toHaveAttribute('aria-expanded', 'true');
    await page.keyboard.press('Escape');
    await expect(trigger(page)).toHaveAttribute('aria-expanded', 'false');
  });

  test('the menu stays expanded across a LiveView re-render', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.evaluate(() => document.querySelector('#catalogue-theme-dark').click());
    await expect(page.locator('[data-armature-theme="dark"]')).toBeAttached();
    await expect(menu(page)).toBeVisible();
    await expect(trigger(page)).toHaveAttribute('aria-expanded', 'true');
  });

  test('a separator divides the groups', async ({ page }) => {
    await openWith(page, 'Enter');
    await expect(menu(page).getByRole('separator')).toHaveCount(1);
    await expect(menu(page).getByRole('group', { name: 'Remove' })).toContainText('Archive');
  });
});

test.describe('opening', () => {
  test('Enter opens the menu on the first item', async ({ page }) => {
    await openWith(page, 'Enter');
    await expect(item(page, 'rename')).toBeFocused();
  });

  test('Space opens the menu on the first item', async ({ page }) => {
    await openWith(page, 'Space');
    await expect(item(page, 'rename')).toBeFocused();
  });

  test('Down opens the menu on the first item', async ({ page }) => {
    await openWith(page, 'ArrowDown');
    await expect(item(page, 'rename')).toBeFocused();
  });

  test('Up opens the menu on the last item', async ({ page }) => {
    await openWith(page, 'ArrowUp');
    await expect(item(page, 'archive')).toBeFocused();
  });

  test('a click opens the menu below its trigger', async ({ page }) => {
    await trigger(page).click();
    await expect(menu(page)).toBeVisible();
    const button = await trigger(page).boundingBox();
    const list = await menu(page).boundingBox();
    expect(list.y).toBeGreaterThanOrEqual(button.y + button.height);
    expect(Math.round(list.x)).toBe(Math.round(button.x));
  });

  test('in a right-to-left page the menu aligns to its trigger\'s start edge', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    await trigger(page).click();
    await expect(menu(page)).toBeVisible();
    const button = await trigger(page).boundingBox();
    const list = await menu(page).boundingBox();
    expect(Math.round(list.x + list.width)).toBe(Math.round(button.x + button.width));
  });
});

test.describe('moving', () => {
  test.beforeEach(async ({ page }) => {
    await openWith(page, 'Enter');
  });

  test('Down moves to the next item', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await expect(item(page, 'duplicate')).toBeFocused();
  });

  test('Down wraps from the last item to the first', async ({ page }) => {
    await page.keyboard.press('End');
    await page.keyboard.press('ArrowDown');
    await expect(item(page, 'rename')).toBeFocused();
  });

  test('Up wraps from the first item to the last', async ({ page }) => {
    await page.keyboard.press('ArrowUp');
    await expect(item(page, 'archive')).toBeFocused();
  });

  test('End goes to the last item', async ({ page }) => {
    await page.keyboard.press('End');
    await expect(item(page, 'archive')).toBeFocused();
  });

  test('Home goes to the first item', async ({ page }) => {
    await page.keyboard.press('End');
    await expect(item(page, 'archive')).toBeFocused();
    await page.keyboard.press('Home');
    await expect(item(page, 'rename')).toBeFocused();
  });

  test('a disabled item is reached by the arrows', async ({ page }) => {
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await expect(item(page, 'download')).toBeFocused();
    await expect(item(page, 'download')).toHaveAttribute('aria-disabled', 'true');
  });

  test('a character moves to the next item that starts with it', async ({ page }) => {
    await page.keyboard.press('d');
    await expect(item(page, 'duplicate')).toBeFocused();
    await page.keyboard.press('d');
    await expect(item(page, 'download')).toBeFocused();
    await page.keyboard.press('d');
    await expect(item(page, 'duplicate')).toBeFocused();
  });

  test('a character no item starts with leaves focus alone', async ({ page }) => {
    await page.keyboard.press('z');
    await expect(item(page, 'rename')).toBeFocused();
  });

  test('a focused item shows a visible focus ring', async ({ page }) => {
    const outline = await item(page, 'rename').evaluate(el => getComputedStyle(el).outlineStyle);
    expect(outline).not.toBe('none');
  });
});

test.describe('acting and closing', () => {
  test.describe('Enter on an item', () => {
    test.beforeEach(async ({ page }) => {
      await openWith(page, 'Enter');
    });

    test('activates the item', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(page.getByText('Renamed the example record.')).toBeVisible();
    });

    test('closes the menu', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(menu(page)).toBeHidden();
    });

    test('returns focus to the trigger', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(trigger(page)).toBeFocused();
    });
  });

  test('Space activates the item', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Space');
    await expect(page.getByText('Duplicated the example record.')).toBeVisible();
    await expect(menu(page)).toBeHidden();
  });

  test.describe('Enter on a disabled item', () => {
    test.beforeEach(async ({ page }) => {
      await openWith(page, 'Enter');
      await page.keyboard.press('d');
      await page.keyboard.press('d');
      await expect(item(page, 'download')).toBeFocused();
    });

    test('leaves the menu open', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(menu(page)).toBeVisible();
    });

    test('keeps focus on the item', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(item(page, 'download')).toBeFocused();
    });

    test('runs no action', async ({ page }) => {
      await page.keyboard.press('Enter');
      await expect(menu(page)).toBeVisible();
      await expect(item(page, 'download')).toBeFocused();
      await expect(page.getByText('No menu action yet.')).toBeVisible();
    });
  });

  test('Escape closes the menu', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('Escape');
    await expect(menu(page)).toBeHidden();
  });

  test('Escape returns focus to the trigger', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('Escape');
    await expect(trigger(page)).toBeFocused();
  });

  test('Tab closes the menu', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('Tab');
    await expect(menu(page)).toBeHidden();
  });

  test('Tab moves focus to the control after the trigger', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-menu-text-trigger')).toBeFocused();
  });

  test('a click outside closes the menu', async ({ page }) => {
    await trigger(page).click();
    await expect(item(page, 'rename')).toBeFocused();
    await page.locator('main h1').click();
    await expect(menu(page)).toBeHidden();
    await expect(trigger(page)).toHaveAttribute('aria-expanded', 'false');
  });

  test('a click on an item activates it', async ({ page }) => {
    await trigger(page).click();
    await item(page, 'archive').click();
    await expect(page.getByText('Archived the example record.')).toBeVisible();
    await expect(menu(page)).toBeHidden();
  });
});

test('a destructive item uses the error colour', async ({ page }) => {
  await openWith(page, 'Enter');
  const expected = await tokenValue(page.locator('#example-menu-menu'), 'color', '--armature-error-emphasis');
  await expect(page.locator('#example-menu-archive')).toHaveCSS('color', expected);
});

test('a text trigger is named by its visible words', async ({ page }) => {
  await expect(page.locator('#example-menu-text-trigger')).toHaveAccessibleName('Sort');
});

test("a text trigger's visible words name its menu", async ({ page }) => {
  await page.locator('#example-menu-text-trigger').focus();
  await page.keyboard.press('Enter');
  await expect(page.getByRole('menu', { name: 'Sort' })).toBeVisible();
});

test('a disabled item uses the muted colour', async ({ page }) => {
  await openWith(page, 'Enter');
  const expected = await tokenValue(page.locator('#example-menu-menu'), 'color', '--armature-muted');
  await expect(page.locator('#example-menu-download')).toHaveCSS('color', expected);
});
