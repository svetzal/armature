const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Attachments, on the attachments example: a message
// from Ada Lovelace with two ready files in its note, and a group of files
// to send with remove buttons: a ready invoice, a photo 40% uploaded with a
// long name, and a spreadsheet that failed. Add a file starts an upload with
// no known amount; Continue uploads moves each upload on by 30%.
const group = page => page.locator('#example-attachments');
const file = (page, id) => page.locator(`#example-attached-${id}`);
const remove = (page, id) => page.locator(`#example-attached-${id}-remove`);
const style = (locator, ...names) => locator.evaluate((el, names) => {
  const s = getComputedStyle(el);
  return Object.fromEntries(names.map(name => [name, s.getPropertyValue(name)]));
}, names);
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=attachments');
});

test.describe('semantics', () => {
  test('a group named by its label holds a list of the files', async ({ page }) => {
    const named = page.getByRole('group', { name: 'Files to send' });
    await expect(named.getByRole('list')).toHaveCount(1);
    await expect(named.getByRole('listitem')).toHaveCount(3);
    const message = page.getByRole('group', { name: 'Files from Ada Lovelace' });
    await expect(message.getByRole('listitem')).toHaveCount(2);
  });

  test('a ready file with somewhere to open is a link named by the file name', async ({ page }) => {
    const link = page.getByRole('link', { name: 'signed-agreement.pdf' });
    await expect(link).toHaveAttribute('href', 'https://example.com/files/signed-agreement.pdf');
    await expect(file(page, 'invoice').getByRole('link', { name: 'march-invoice.pdf' })).toBeVisible();
    await expect(file(page, 'schedule').getByRole('link')).toHaveCount(0);
  });

  test('a failed file reads from its name to its remove button in order', async ({ page }) => {
    expect(await file(page, 'schedule').textContent()).toMatch(/panel-schedule\.xlsx\s+Spreadsheet\s+18 MB\s+Not uploaded\. A file can be up to 10 MB\.\s+Remove panel-schedule\.xlsx/);
  });

  test('an uploading file reads from its progress to its remove button in order', async ({ page }) => {
    expect(await file(page, 'photos').textContent()).toMatch(/Uploading north-wall-before-the-panel-upgrade-site-photos-batch-one\.jpg[\s\S]*JPEG\s+4\.1 MB\s+Remove north-wall/);
  });

  test('an upload is progress named for the file it uploads', async ({ page }) => {
    await expect(page.getByRole('progressbar', { name: 'Uploading north-wall-before-the-panel-upgrade-site-photos-batch-one.jpg' })).toBeVisible();
  });

  test('upload progress gives its percentage', async ({ page }) => {
    const bar = file(page, 'photos').getByRole('progressbar');
    await expect(bar).toHaveAttribute('value', '40');
    await expect(bar).toHaveAttribute('aria-valuetext', '40%');
  });

  test('each remove button is named for its file', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Remove march-invoice.pdf' })).toBeVisible();
    await expect(page.getByRole('button', { name: /^Remove / })).toHaveCount(3);
  });

  test('icons are hidden from assistive technology', async ({ page }) => {
    for (const icon of await group(page).locator('.armature-icon').all()) {
      await expect(icon).toHaveAttribute('aria-hidden', 'true');
    }
  });

  test('files in a message have no remove buttons', async ({ page }) => {
    await expect(page.locator('#example-message-files').getByRole('button')).toHaveCount(0);
  });

  test('nothing is a live region', async ({ page }) => {
    await expect(group(page).locator('[aria-live], [role=status], [role=alert], [role=log]')).toHaveCount(0);
    expect(await group(page).evaluate(el => !!el.closest('[aria-live], [role=status], [role=alert], [role=log]'))).toBe(false);
  });
});

test.describe('keys', () => {
  test('the group is not a Tab stop', async ({ page }) => {
    await expect(group(page)).toHaveAttribute('tabindex', '-1');
  });

  test('Tab moves from a link through the remove buttons in page order', async ({ page }) => {
    await page.getByRole('link', { name: 'march-invoice.pdf' }).focus();
    for (const id of ['invoice', 'photos', 'schedule']) {
      await page.keyboard.press('Tab');
      await expect(remove(page, id)).toBeFocused();
    }
  });

  test('Shift+Tab moves back to the remove button before', async ({ page }) => {
    await remove(page, 'schedule').focus();
    await page.keyboard.press('Shift+Tab');
    await expect(remove(page, 'photos')).toBeFocused();
  });

  test('Enter on a remove button removes the file', async ({ page }) => {
    await remove(page, 'invoice').focus();
    await page.keyboard.press('Enter');
    await expect(file(page, 'invoice')).toHaveCount(0);
  });

  test('Enter on a remove button moves focus to the same button on the file in its place', async ({ page }) => {
    await remove(page, 'invoice').focus();
    await page.keyboard.press('Enter');
    await expect(remove(page, 'photos')).toBeFocused();
  });

  test('the same control means the remove button even when the file in its place also has a link', async ({ page }) => {
    for (let n = 0; n < 2; n++) await page.locator('#example-attachment-continue').click();
    await expect(file(page, 'photos').getByRole('link')).toBeVisible();
    await remove(page, 'invoice').focus();
    await page.keyboard.press('Enter');
    await expect(file(page, 'invoice')).toHaveCount(0);
    await expect(remove(page, 'photos')).toBeFocused();
  });

  test('Space on a remove button removes the file', async ({ page }) => {
    await remove(page, 'schedule').focus();
    await page.keyboard.press('Space');
    await expect(file(page, 'schedule')).toHaveCount(0);
  });

  test('removing the last file moves focus to the file before it', async ({ page }) => {
    await remove(page, 'schedule').focus();
    await page.keyboard.press('Space');
    await expect(remove(page, 'photos')).toBeFocused();
  });

  test('a file in its place without that control gives focus to its first control', async ({ page }) => {
    // Focus on the invoice's link when it leaves: the upload in its place
    // has no link, so its remove button takes focus.
    const link = page.getByRole('link', { name: 'march-invoice.pdf' });
    await link.focus();
    await remove(page, 'invoice').evaluate(el => el.click());
    await expect(file(page, 'invoice')).toHaveCount(0);
    await expect(remove(page, 'photos')).toBeFocused();
  });

  test.describe('when no file is left', () => {
    test.beforeEach(async ({ page }) => {
      for (const id of ['invoice', 'photos', 'schedule']) {
        await remove(page, id).focus();
        await page.keyboard.press('Enter');
        await expect(file(page, id)).toHaveCount(0);
      }
    });

    test('focus moves to the group', async ({ page }) => {
      await expect(group(page)).toBeFocused();
    });

    test('the focused group counts as visibly focused', async ({ page }) => {
      await expect(group(page)).toBeFocused();
      expect(await group(page).evaluate(el => el.matches(':focus-visible'))).toBe(true);
    });

    test('the group says No files attached', async ({ page }) => {
      await expect(page.locator('#example-attachments-empty')).toHaveText('No files attached.');
      await expect(page.getByRole('group', { name: 'Files to send' })).toContainText('No files attached.');
    });
  });

  test('a click on a remove button removes the file', async ({ page }) => {
    await remove(page, 'photos').click();
    await expect(file(page, 'photos')).toHaveCount(0);
  });

  test('a click on a remove button keeps focus in the list', async ({ page }) => {
    await remove(page, 'photos').click();
    await expect(remove(page, 'schedule')).toBeFocused();
  });

  test('focus elsewhere stays where it is when a file leaves', async ({ page }) => {
    await page.locator('#example-attachment-add').focus();
    await remove(page, 'invoice').evaluate(el => el.click());
    await expect(file(page, 'invoice')).toHaveCount(0);
    await expect(page.locator('#example-attachment-add')).toBeFocused();
  });
});

test.describe('states', () => {
  test.describe('a new upload', () => {
    const added = page => page.locator('#example-attached-new-1');
    const bar = page => added(page).getByRole('progressbar', { name: 'Uploading scan-1.pdf' });

    test.beforeEach(async ({ page }) => {
      await page.locator('#example-attachment-add').click();
      await expect(bar(page)).toBeVisible();
    });

    test('has no value while its amount is unknown', async ({ page }) => {
      expect(await bar(page).evaluate(el => el.hasAttribute('value'))).toBe(false);
    });

    test('fills once its amount is known', async ({ page }) => {
      await page.locator('#example-attachment-continue').click();
      await expect(bar(page)).toHaveAttribute('aria-valuetext', '30%');
    });

    test('becomes a ready file that opens', async ({ page }) => {
      for (let n = 0; n < 4; n++) await page.locator('#example-attachment-continue').click();
      await expect(added(page).getByRole('link', { name: 'scan-1.pdf' })).toBeVisible();
      await expect(added(page).getByRole('progressbar')).toHaveCount(0);
    });
  });

  test('a long name wraps instead of widening the list', async ({ page }) => {
    await group(page).evaluate(el => { el.style.inlineSize = '320px'; });
    const sizes = await file(page, 'photos').evaluate(el => ({ scroll: el.scrollWidth, client: el.clientWidth, outer: el.getBoundingClientRect().width }));
    expect(sizes.scroll).toBeLessThanOrEqual(sizes.client);
    expect(sizes.outer).toBeLessThanOrEqual(320);
  });
});

test.describe('appearance', () => {
  test('a file sits on paper', async ({ page }) => {
    const scope = file(page, 'invoice');
    const s = await style(scope, 'background-color');
    expect(s['background-color']).toBe(await tokenValue(scope, 'background-color', '--armature-paper'));
  });

  test('a file has a line border', async ({ page }) => {
    const scope = file(page, 'invoice');
    const s = await style(scope, 'border-top-width', 'border-top-style', 'border-top-color');
    expect(parseFloat(s['border-top-width'])).toBe(await px(scope, '--armature-border-width'));
    expect(s['border-top-style']).toBe('solid');
    expect(s['border-top-color']).toBe(await tokenValue(scope, 'color', '--armature-line'));
  });

  test('a file has panel corners', async ({ page }) => {
    const scope = file(page, 'invoice');
    const s = await style(scope, 'border-top-left-radius');
    expect(parseFloat(s['border-top-left-radius'])).toBe(await px(scope, '--armature-radius-panel'));
  });

  test('a file is padded space-2 by space-3', async ({ page }) => {
    const scope = file(page, 'invoice');
    const s = await style(scope, 'padding-top', 'padding-left');
    expect(parseFloat(s['padding-top'])).toBe(await px(scope, '--armature-space-2'));
    expect(parseFloat(s['padding-left'])).toBe(await px(scope, '--armature-space-3'));
  });

  test('files stack space-2 apart', async ({ page }) => {
    const scope = file(page, 'invoice');
    const [first, second] = [await scope.boundingBox(), await file(page, 'photos').boundingBox()];
    expect(second.y - (first.y + first.height)).toBeCloseTo(await px(scope, '--armature-space-2'), 0);
  });

  test('a file is at least the target size tall', async ({ page }) => {
    const scope = file(page, 'invoice');
    const first = await scope.boundingBox();
    expect(first.height).toBeGreaterThanOrEqual(await px(scope, '--armature-target-size'));
  });

  test('the parts of a file sit in a row space-2 apart', async ({ page }) => {
    const scope = file(page, 'invoice');
    const [icon, words, button] = await Promise.all([
      scope.locator(':scope > .armature-icon').boundingBox(),
      scope.locator('.armature-attachment-words').boundingBox(),
      remove(page, 'invoice').boundingBox(),
    ]);
    const space2 = await px(scope, '--armature-space-2');
    expect(words.x - (icon.x + icon.width)).toBeCloseTo(space2, 0);
    expect(button.x - (words.x + words.width)).toBeCloseTo(space2, 0);
  });

  test('the remove button sits at the inline end', async ({ page }) => {
    const scope = file(page, 'invoice');
    const [button, row] = await Promise.all([remove(page, 'invoice').boundingBox(), scope.boundingBox()]);
    const inner = row.x + row.width - await px(scope, '--armature-space-3') - await px(scope, '--armature-border-width');
    expect(button.x + button.width).toBeCloseTo(inner, 0);
  });

  test('the name is base ink', async ({ page }) => {
    const scope = file(page, 'schedule');
    const name = await style(scope.locator('.armature-attachment-name'), 'font-size', 'color');
    expect(parseFloat(name['font-size'])).toBe(await px(scope, '--armature-text-base'));
    expect(name.color).toBe(await tokenValue(scope, 'color', '--armature-ink'));
  });

  test('the details are small muted words', async ({ page }) => {
    const scope = file(page, 'schedule');
    const d = await style(scope.locator('.armature-attachment-details'), 'font-size', 'color');
    expect(parseFloat(d['font-size'])).toBe(await px(scope, '--armature-text-small'));
    expect(d.color).toBe(await tokenValue(scope, 'color', '--armature-muted'));
  });

  test('the kind sits space-2 before the size', async ({ page }) => {
    const scope = file(page, 'schedule');
    const details = scope.locator('.armature-attachment-details');
    const [kind, size] = [await details.locator('span').nth(0).boundingBox(), await details.locator('span').nth(1).boundingBox()];
    expect(size.x - (kind.x + kind.width)).toBeCloseTo(await px(scope, '--armature-space-2'), 0);
  });

  test('an error is small error emphasis', async ({ page }) => {
    const scope = file(page, 'schedule');
    const error = await style(scope.locator('.armature-attachment-error-words'), 'font-size', 'color');
    expect(parseFloat(error['font-size'])).toBe(await px(scope, '--armature-text-small'));
    expect(error.color).toBe(await tokenValue(scope, 'color', '--armature-error-emphasis'));
  });

  test('the icon of a failed file is error emphasis', async ({ page }) => {
    const scope = file(page, 'schedule');
    const emphasis = await tokenValue(scope, 'color', '--armature-error-emphasis');
    expect((await style(scope.locator(':scope > .armature-icon'), 'color')).color).toBe(emphasis);
  });

  test('the icon of a ready file is ink', async ({ page }) => {
    const scope = file(page, 'invoice');
    expect((await style(scope.locator(':scope > .armature-icon'), 'color')).color).toBe(await tokenValue(scope, 'color', '--armature-ink'));
  });

  test('upload progress fills the width of the words', async ({ page }) => {
    const scope = file(page, 'photos');
    const [bar, words] = [await scope.locator('progress').boundingBox(), await scope.locator('.armature-attachment-words').boundingBox()];
    expect(bar.width).toBeCloseTo(words.width, 0);
  });

  test('the empty words are muted', async ({ page }) => {
    for (const id of ['invoice', 'photos', 'schedule']) {
      await remove(page, id).evaluate(el => el.click());
      await expect(file(page, id)).toHaveCount(0);
    }
    const empty = page.locator('#example-attachments-empty');
    expect((await style(empty, 'color')).color).toBe(await tokenValue(group(page), 'color', '--armature-muted'));
  });

  test('in a right-to-left page the remove button is on the left', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const [icon, button] = [await file(page, 'invoice').locator(':scope > .armature-icon').boundingBox(), await remove(page, 'invoice').boundingBox()];
    expect(button.x).toBeLessThan(icon.x);
  });
});
