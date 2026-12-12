const { test, expect, visitLive } = require('./helpers');

// The dialog example: Rename names its field as the initial focus; Details
// starts on its first link; About has no control but Close.
const rename = page => page.locator('#example-rename');
const details = page => page.locator('#example-details');
const about = page => page.locator('#example-about');
const nameField = page => rename(page).getByRole('textbox', { name: 'Name' });

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=dialog');
  await expect(page.locator('#example-dialog-name')).toHaveText('Record name: Example record');
});

async function open(page, button, dialog) {
  await page.locator(button).focus();
  await page.keyboard.press('Enter');
  await expect(dialog).toBeVisible();
}

test.describe('semantics', () => {
  test('the dialog is named by its title', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    await expect(page.getByRole('dialog', { name: 'Rename the record' })).toBeVisible();
  });

  test('the dialog is modal', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    expect(await rename(page).evaluate(el => el.matches(':modal'))).toBe(true);
  });

  test('the page behind the dialog is inert', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    await page.locator('#example-dialog-details').evaluate(el => el.focus());
    await expect(nameField(page)).toBeFocused();
  });

  test('the Close button is named', async ({ page }) => {
    await open(page, '#example-dialog-about', about(page));
    await expect(about(page).getByRole('button', { name: 'Close' })).toBeVisible();
  });
});

test.describe('focus', () => {
  test('opening focuses the element the caller names', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    await expect(nameField(page)).toBeFocused();
  });

  test('opening focuses the first control after the title bar', async ({ page }) => {
    await open(page, '#example-dialog-details', details(page));
    await expect(details(page).getByRole('link', { name: "Read the record's history" })).toBeFocused();
  });

  test('opening a dialog with no other control focuses Close', async ({ page }) => {
    await open(page, '#example-dialog-about', about(page));
    await expect(page.locator('#example-about-close')).toBeFocused();
  });

  test('Tab wraps from the last control to the first', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    await page.locator('#example-rename-save').focus();
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-rename-close')).toBeFocused();
  });

  test('Shift+Tab wraps from the first control to the last', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    await page.locator('#example-rename-close').focus();
    await page.keyboard.press('Shift+Tab');
    await expect(page.locator('#example-rename-save')).toBeFocused();
  });
});

test.describe('closing', () => {
  test.describe('Escape', () => {
    test.beforeEach(async ({ page }) => {
      await open(page, '#example-dialog-rename', rename(page));
      await page.keyboard.press('Escape');
    });

    test('closes the dialog', async ({ page }) => {
      await expect(rename(page)).toBeHidden();
    });

    test('returns focus to the opener', async ({ page }) => {
      await expect(page.locator('#example-dialog-rename')).toBeFocused();
    });
  });

  test('Escape closes it again after it reopens', async ({ page }) => {
    await open(page, '#example-dialog-details', details(page));
    await page.keyboard.press('Escape');
    await expect(details(page)).toBeHidden();
    await open(page, '#example-dialog-details', details(page));
    await page.keyboard.press('Escape');
    await expect(details(page)).toBeHidden();
  });

  test.describe('Enter on Close', () => {
    test.beforeEach(async ({ page }) => {
      await open(page, '#example-dialog-about', about(page));
      await page.keyboard.press('Enter');
    });

    test('closes the dialog', async ({ page }) => {
      await expect(about(page)).toBeHidden();
    });

    test('returns focus to the opener', async ({ page }) => {
      await expect(page.locator('#example-dialog-about')).toBeFocused();
    });
  });

  test.describe('Enter in the field', () => {
    test.beforeEach(async ({ page }) => {
      await open(page, '#example-dialog-rename', rename(page));
      await nameField(page).fill('Renamed record');
      await page.keyboard.press('Enter');
    });

    test('submits the new name', async ({ page }) => {
      await expect(page.locator('#example-dialog-name')).toHaveText('Record name: Renamed record');
    });

    test('closes the dialog', async ({ page }) => {
      await expect(rename(page)).toBeHidden();
    });

    test('returns focus to the opener', async ({ page }) => {
      await expect(page.locator('#example-dialog-rename')).toBeFocused();
    });
  });

  test('an invalid submit keeps the dialog open with the error', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    await nameField(page).fill('');
    await page.keyboard.press('Enter');
    await expect(rename(page)).toContainText('Enter a name.');
    await expect(rename(page)).toBeVisible();
    expect(await rename(page).evaluate(el => el.matches(':modal'))).toBe(true);
  });

  test('the dialog stays open across a LiveView re-render', async ({ page }) => {
    await open(page, '#example-dialog-rename', rename(page));
    await page.evaluate(() => document.querySelector('#catalogue-theme-dark').click());
    await expect(page.locator('[data-armature-theme="dark"]')).toBeAttached();
    expect(await rename(page).evaluate(el => el.matches(':modal'))).toBe(true);
  });
});
