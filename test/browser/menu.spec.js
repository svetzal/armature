const { test, expect } = require('./helpers');

// The action_menu example: Rename, Duplicate and a disabled Download in an
// "Edit" group, then Archive (error tone) in a "Remove" group.
const trigger = page => page.locator('#example-menu-trigger');
const menu = page => page.locator('#example-menu-menu');
const item = (page, name) => page.locator(`#example-menu-${name}`);

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=action_menu');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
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

  test('End and Home go to the last and first items', async ({ page }) => {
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
  test('Enter activates the item, closes the menu and returns focus', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('Enter');
    await expect(page.getByText('Renamed the example record.')).toBeVisible();
    await expect(menu(page)).toBeHidden();
    await expect(trigger(page)).toBeFocused();
  });

  test('Space activates the item', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Space');
    await expect(page.getByText('Duplicated the example record.')).toBeVisible();
    await expect(menu(page)).toBeHidden();
  });

  test('a disabled item does nothing and leaves the menu open', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('d');
    await page.keyboard.press('d');
    await expect(item(page, 'download')).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(menu(page)).toBeVisible();
    await expect(item(page, 'download')).toBeFocused();
    await expect(page.getByText('No menu action yet.')).toBeVisible();
  });

  test('Escape closes the menu and returns focus to the trigger', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('Escape');
    await expect(menu(page)).toBeHidden();
    await expect(trigger(page)).toBeFocused();
  });

  test('Tab closes the menu and moves on', async ({ page }) => {
    await openWith(page, 'Enter');
    await page.keyboard.press('Tab');
    await expect(menu(page)).toBeHidden();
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
  const colours = await page.evaluate(() => {
    const probe = document.createElement('span');
    probe.style.color = 'var(--armature-error-emphasis)';
    document.querySelector('#example-menu-menu').appendChild(probe);
    const expected = getComputedStyle(probe).color;
    probe.remove();
    return { expected, actual: getComputedStyle(document.querySelector('#example-menu-archive')).color };
  });
  expect(colours.actual).toBe(colours.expected);
});

test('a text trigger and its menu are named by the visible words', async ({ page }) => {
  const sort = page.locator('#example-menu-text-trigger');
  await expect(sort).toHaveAccessibleName('Sort');
  await sort.focus();
  await page.keyboard.press('Enter');
  await expect(page.getByRole('menu', { name: 'Sort' })).toBeVisible();
});

test('a disabled item uses the muted colour', async ({ page }) => {
  await openWith(page, 'Enter');
  const colours = await page.evaluate(() => {
    const probe = document.createElement('span');
    probe.style.color = 'var(--armature-muted)';
    document.querySelector('#example-menu-menu').appendChild(probe);
    const expected = getComputedStyle(probe).color;
    probe.remove();
    return { expected, actual: getComputedStyle(document.querySelector('#example-menu-download')).color };
  });
  expect(colours.actual).toBe(colours.expected);
});
