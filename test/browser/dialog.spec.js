const { test, expect, visitLive, tokenValue } = require('./helpers');

// The confirm_dialog example: a list of trees, each with an action menu whose
// "Remove…" item opens the confirmation dialog.
const dialog = page => page.locator('#example-confirm');
const cancel = page => page.locator('#example-confirm-cancel');
const confirm = page => page.locator('#example-confirm-confirm');
const trigger = (page, tree) => page.locator(`#example-tree-${tree}-menu-trigger`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=confirm_dialog');
  await expect(page.getByText('Nothing removed yet.')).toBeVisible();
});

async function askToRemove(page, tree) {
  await trigger(page, tree).focus();
  await page.keyboard.press('Enter');
  await expect(page.locator(`#example-tree-${tree}-remove`)).toBeFocused();
  await page.keyboard.press('Enter');
  await expect(dialog(page)).toBeVisible();
}

test.describe('semantics', () => {
  test('the dialog is a modal alert dialog named by its title', async ({ page }) => {
    await askToRemove(page, 'birch');
    await expect(page.getByRole('alertdialog', { name: 'Remove Birch?' })).toBeVisible();
    expect(await dialog(page).evaluate(el => el.matches(':modal'))).toBe(true);
  });

  test('the dialog is described by its explanation', async ({ page }) => {
    await askToRemove(page, 'birch');
    await expect(dialog(page)).toHaveAccessibleDescription(/Birch leaves the list/);
  });

  test('the page behind the dialog is inert', async ({ page }) => {
    await askToRemove(page, 'birch');
    await trigger(page, 'alder').evaluate(el => el.focus());
    await expect(cancel(page)).toBeFocused();
  });

  test('a destructive Confirm uses the error fill', async ({ page }) => {
    await askToRemove(page, 'birch');
    const error = await tokenValue(confirm(page), 'color', '--armature-error-emphasis');
    await expect(confirm(page)).toHaveCSS('background-color', error);
  });
});

test.describe('focus', () => {
  test('opening focuses Cancel', async ({ page }) => {
    await askToRemove(page, 'birch');
    await expect(cancel(page)).toBeFocused();
  });

  test('Tab moves from Cancel to Confirm', async ({ page }) => {
    await askToRemove(page, 'birch');
    await page.keyboard.press('Tab');
    await expect(confirm(page)).toBeFocused();
  });

  test('Tab wraps from Confirm to Cancel', async ({ page }) => {
    await askToRemove(page, 'birch');
    await page.keyboard.press('Tab');
    await page.keyboard.press('Tab');
    await expect(cancel(page)).toBeFocused();
  });

  test('Shift+Tab wraps from Cancel to Confirm', async ({ page }) => {
    await askToRemove(page, 'birch');
    await page.keyboard.press('Shift+Tab');
    await expect(confirm(page)).toBeFocused();
  });
});

test.describe('closing', () => {
  test.describe('Enter on Cancel', () => {
    test.beforeEach(async ({ page }) => {
      await askToRemove(page, 'birch');
      await page.keyboard.press('Enter');
    });

    test('closes the dialog', async ({ page }) => {
      await expect(dialog(page)).toBeHidden();
    });

    test('keeps the tree', async ({ page }) => {
      await expect(page.getByText('Kept Birch.')).toBeVisible();
      await expect(page.locator('#example-tree-birch')).toBeVisible();
    });

    test('returns focus to the menu button', async ({ page }) => {
      await expect(trigger(page, 'birch')).toBeFocused();
    });
  });

  test.describe('Escape', () => {
    test.beforeEach(async ({ page }) => {
      await askToRemove(page, 'birch');
      await page.keyboard.press('Escape');
    });

    test('closes the dialog', async ({ page }) => {
      await expect(dialog(page)).toBeHidden();
    });

    test('keeps the tree', async ({ page }) => {
      await expect(page.getByText('Kept Birch.')).toBeVisible();
    });

    test('returns focus to the menu button', async ({ page }) => {
      await expect(trigger(page, 'birch')).toBeFocused();
    });
  });

  test('Escape cancels a second time after the dialog reopens', async ({ page }) => {
    await askToRemove(page, 'birch');
    await page.keyboard.press('Escape');
    await expect(page.getByText('Kept Birch.')).toBeVisible();
    await askToRemove(page, 'cedar');
    await page.keyboard.press('Escape');
    await expect(page.getByText('Kept Cedar.')).toBeVisible();
    await expect(dialog(page)).toBeHidden();
  });

  test.describe('Enter on Confirm', () => {
    test.beforeEach(async ({ page }) => {
      await askToRemove(page, 'birch');
      await page.keyboard.press('Tab');
      await page.keyboard.press('Enter');
    });

    test('closes the dialog', async ({ page }) => {
      await expect(dialog(page)).toBeHidden();
    });

    test('removes the tree', async ({ page }) => {
      await expect(page.getByText('Removed Birch.')).toBeVisible();
      await expect(page.locator('#example-tree-birch')).toHaveCount(0);
    });

    test('moves focus to the list heading', async ({ page }) => {
      await expect(page.locator('#example-confirm-heading')).toBeFocused();
    });
  });

  test('a click on Cancel closes the dialog', async ({ page }) => {
    await trigger(page, 'alder').click();
    await page.locator('#example-tree-alder-remove').click();
    await expect(dialog(page)).toBeVisible();
    await cancel(page).click();
    await expect(dialog(page)).toBeHidden();
    await expect(page.getByText('Kept Alder.')).toBeVisible();
  });

  test('the dialog stays open across a LiveView re-render', async ({ page }) => {
    await askToRemove(page, 'birch');
    await page.evaluate(() => document.querySelector('#catalogue-theme-dark').click());
    await expect(page.locator('[data-armature-theme="dark"]')).toBeAttached();
    await expect(dialog(page)).toBeVisible();
    expect(await dialog(page).evaluate(el => el.matches(':modal'))).toBe(true);
  });
});
