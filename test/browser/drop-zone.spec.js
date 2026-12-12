const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Drop zone, on the drop_zone example: a zone over the
// catalogue's upload (PDF, image or text, up to 2 MB, three files), with
// the files listed in attachments below it.
const zone = page => page.getByRole('group', { name: 'Drop files to attach' });
const choose = page => page.locator('#example-drop-zone input[type=file]');
const files = page => page.locator('#example-uploads li');
const style = (locator, name) => locator.evaluate((el, name) => getComputedStyle(el).getPropertyValue(name), name);

const file = (name, type, size = 1200) => ({ name, mimeType: type, buffer: Buffer.alloc(size, 'a') });

// A DataTransfer carrying files, or only text, built in the page.
const transfer = (page, names) =>
  page.evaluateHandle(names => {
    const data = new DataTransfer();
    if (names.length === 0) data.setData('text/plain', 'words');
    for (const name of names) data.items.add(new File(['words'], name, { type: 'text/plain' }));
    return data;
  }, names);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=drop_zone');
});

test.describe('semantics', () => {
  test('the zone is a group named by its title', async ({ page }) => {
    await expect(zone(page)).toBeVisible();
  });

  test('the zone is described by its hint', async ({ page }) => {
    await expect(zone(page)).toHaveAccessibleDescription('PDF, image or text, up to 2 MB each and three files.');
  });

  test('the control is a file input named Choose files', async ({ page }) => {
    await expect(choose(page)).toHaveAccessibleName('Choose files');
  });

  test('the control is described by the hint', async ({ page }) => {
    await expect(choose(page)).toHaveAccessibleDescription('PDF, image or text, up to 2 MB each and three files.');
  });

  test('the control lists PDF among the types it accepts', async ({ page }) => {
    await expect(choose(page)).toHaveAttribute('accept', /\.pdf/);
  });

  test('the control is not invalid at rest', async ({ page }) => {
    await expect(choose(page)).not.toHaveAttribute('aria-invalid', /.*/);
  });
});

test.describe('keys', () => {
  test('the zone is not a Tab stop', async ({ page }) => {
    await expect(zone(page)).not.toHaveAttribute('tabindex', /.*/);
  });

  test('the control is a Tab stop', async ({ page }) => {
    await page.locator('#catalogue-uses a').first().focus();
    await page.keyboard.press('Shift+Tab');
    await expect(choose(page)).toBeFocused();
  });

  for (const key of ['Enter', 'Space']) {
    test(`${key} on Choose files opens the file chooser`, async ({ page }) => {
      await choose(page).focus();
      const chooser = page.waitForEvent('filechooser');
      await page.keyboard.press(key);
      expect((await chooser).isMultiple()).toBe(true);
    });
  }

  test('the focus ring is drawn around the control', async ({ page }) => {
    await page.locator('#catalogue-uses a').first().focus();
    await page.keyboard.press('Shift+Tab');
    const label = page.locator('.armature-drop-zone-choose');
    const focus = await tokenValue(label, 'outline-color', '--armature-focus');
    await expect(label).toHaveCSS('outline-style', 'solid');
    await expect(label).toHaveCSS('outline-color', focus);
  });
});

test.describe('behaviour', () => {
  test('chosen files upload into the attachments', async ({ page }) => {
    await choose(page).setInputFiles([file('quote.pdf', 'application/pdf', 96000), file('notes.txt', 'text/plain')]);
    await expect(files(page)).toHaveCount(2);
    await expect(page.locator('#example-uploads')).toContainText('quote.pdf');
    await expect(page.locator('#example-uploads')).toContainText('96 KB');
    await expect(files(page).filter({ hasText: 'notes.txt' })).toHaveClass(/armature-attachment-ready/);
  });

  test('files dropped anywhere on the zone are added', async ({ page }) => {
    const data = await transfer(page, ['dropped.txt']);
    await zone(page).dispatchEvent('dragenter', { dataTransfer: data });
    await zone(page).dispatchEvent('drop', { dataTransfer: data });
    await expect(files(page)).toHaveCount(1);
    await expect(page.locator('#example-uploads')).toContainText('dropped.txt');
    await expect(zone(page)).not.toHaveAttribute('data-armature-dragover', /.*/);
  });

  test('a file the upload does not accept says why in the attachments', async ({ page }) => {
    await choose(page).setInputFiles([file('tool.exe', 'application/octet-stream')]);
    const entry = files(page).filter({ hasText: 'tool.exe' });
    await expect(entry).toHaveClass(/armature-attachment-error/);
    await expect(entry).toContainText('Only a PDF, image or text file can be attached.');
  });

  test.describe('too many files', () => {
    test.beforeEach(async ({ page }) => {
      await choose(page).setInputFiles(['a', 'b', 'c', 'd'].map(name => file(`${name}.txt`, 'text/plain')));
    });

    test('are refused in words', async ({ page }) => {
      await expect(page.locator('#example-drop-zone-errors')).toHaveText('Attach up to three files.');
    });

    test('add the refusal to the description of the zone', async ({ page }) => {
      await expect(zone(page)).toHaveAccessibleDescription(
        'PDF, image or text, up to 2 MB each and three files. Attach up to three files.'
      );
    });

    test('make the control invalid', async ({ page }) => {
      await expect(choose(page)).toHaveAttribute('aria-invalid', 'true');
    });
  });

  test("a file's remove button cancels it", async ({ page }) => {
    await choose(page).setInputFiles([file('notes.txt', 'text/plain')]);
    await expect(files(page)).toHaveCount(1);
    await page.getByRole('button', { name: 'Remove notes.txt' }).click();
    await expect(files(page)).toHaveCount(0);
    await expect(page.locator('#example-uploads')).toContainText('No files attached.');
  });
});

test.describe('drag over', () => {
  test('files dragged over the zone show the drop state until they leave', async ({ page }) => {
    const data = await transfer(page, ['dropped.txt']);
    await zone(page).dispatchEvent('dragenter', { dataTransfer: data });
    await expect(zone(page)).toHaveAttribute('data-armature-dragover', '');
    // Moving over a child enters it before leaving the zone's own box.
    await page.locator('#example-drop-zone-title').dispatchEvent('dragenter', { dataTransfer: data });
    await zone(page).dispatchEvent('dragleave', { dataTransfer: data });
    await expect(zone(page)).toHaveAttribute('data-armature-dragover', '');
    await page.locator('#example-drop-zone-title').dispatchEvent('dragleave', { dataTransfer: data });
    await expect(zone(page)).not.toHaveAttribute('data-armature-dragover', /.*/);
  });

  test('a cancelled drag ends the drop state', async ({ page }) => {
    const data = await transfer(page, ['dropped.txt']);
    await zone(page).dispatchEvent('dragenter', { dataTransfer: data });
    await expect(zone(page)).toHaveAttribute('data-armature-dragover', '');
    await page.evaluate(() => window.dispatchEvent(new DragEvent('dragend')));
    await expect(zone(page)).not.toHaveAttribute('data-armature-dragover', /.*/);
  });

  test('a drag of something that is not files leaves the zone at rest', async ({ page }) => {
    const data = await transfer(page, []);
    await zone(page).dispatchEvent('dragenter', { dataTransfer: data });
    await expect(zone(page)).not.toHaveAttribute('data-armature-dragover', /.*/);
  });

  test('the drop state is the selected surface with a solid selected-cue border', async ({ page }) => {
    const selected = await tokenValue(zone(page), 'background-color', '--armature-selected');
    const cue = await tokenValue(zone(page), 'border-top-color', '--armature-selected-cue');
    const data = await transfer(page, ['dropped.txt']);
    await zone(page).dispatchEvent('dragenter', { dataTransfer: data });
    await expect(zone(page)).toHaveCSS('background-color', selected);
    await expect(zone(page)).toHaveCSS('border-top-style', 'solid');
    await expect(zone(page)).toHaveCSS('border-top-color', cue);
  });
});

test.describe('appearance', () => {
  test('at rest the zone is the canvas with a dashed line border', async ({ page }) => {
    const canvas = await tokenValue(zone(page), 'background-color', '--armature-canvas');
    const line = await tokenValue(zone(page), 'border-top-color', '--armature-line');
    await expect(zone(page)).toHaveCSS('background-color', canvas);
    await expect(zone(page)).toHaveCSS('border-top-style', 'dashed');
    await expect(zone(page)).toHaveCSS('border-top-color', line);
  });

  test('the contents are centred in a column', async ({ page }) => {
    const box = await zone(page).boundingBox();
    const middle = box.x + box.width / 2;
    for (const selector of ['.armature-icon', '#example-drop-zone-title', '.armature-drop-zone-or', '.armature-drop-zone-choose']) {
      const item = await zone(page).locator(selector).first().boundingBox();
      expect(Math.abs(item.x + item.width / 2 - middle)).toBeLessThanOrEqual(1);
    }
  });

  test('the control has the paper surface of the secondary button', async ({ page }) => {
    const label = page.locator('.armature-drop-zone-choose');
    const paper = await tokenValue(label, 'background-color', '--armature-paper');
    await expect(label).toHaveCSS('background-color', paper);
  });

  test('the control meets the target size', async ({ page }) => {
    const label = page.locator('.armature-drop-zone-choose');
    expect((await label.boundingBox()).height).toBeGreaterThanOrEqual(24);
  });

  test('the native file input is out of the flow', async ({ page }) => {
    expect(await style(choose(page), 'position')).toBe('absolute');
  });
});
