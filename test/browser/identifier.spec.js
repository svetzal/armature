const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Identifier, on the identifier example: a record ID with
// no copy button, and a commit SHA and a long address with copy buttons.
// The clock is simulated and paused, so only runFor clears the words.
const sha = page => page.locator('#example-identifier-sha');
const copy = page => page.locator('#example-identifier-sha-copy');
const status = page => page.locator('#example-identifier-sha-status');
const style = (locator, name) => locator.evaluate((el, name) => getComputedStyle(el).getPropertyValue(name), name);
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.use({ permissions: ['clipboard-read', 'clipboard-write'] });

test.beforeEach(async ({ page }) => {
  await page.clock.install({ time: new Date('2026-01-01T09:00:00Z') });
  await visitLive(page, '/ui?node=identifier');
  await page.clock.pauseAt(new Date('2026-01-01T09:01:00Z'));
});

async function refuseClipboard(page) {
  await page.evaluate(() => {
    Object.defineProperty(navigator.clipboard, 'writeText', {
      value: () => Promise.reject(new DOMException('Write permission denied.', 'NotAllowedError')),
    });
  });
}

test.describe('semantics', () => {
  test('an identifier is code; without copy it is not a Tab stop', async ({ page }) => {
    const record = page.locator('#example-identifier-record');
    expect(await record.evaluate(el => el.tagName)).toBe('CODE');
    await expect(record.locator('button')).toHaveCount(0);
    await expect(record).not.toHaveAttribute('tabindex');
  });

  test('the copy button is named for what it copies; its icon is hidden', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Copy commit SHA', exact: true })).toHaveId('example-identifier-sha-copy');
    await expect(page.getByRole('button', { name: 'Copy archive address' })).toBeVisible();
    await expect(copy(page).locator('.armature-icon')).toHaveAttribute('aria-hidden', 'true');
  });

  test('a polite status follows the button, empty until a copy', async ({ page }) => {
    await expect(status(page)).toHaveRole('status');
    await expect(status(page)).toHaveAttribute('aria-live', 'polite');
    await expect(status(page)).toHaveText('');
  });
});

test.describe('keys', () => {
  test('Enter copies the exact text and says Copied; focus stays on the button', async ({ page }) => {
    await copy(page).focus();
    await page.keyboard.press('Enter');
    await expect(status(page)).toHaveText('Copied');
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe('9f2c4e1a7b3d5f60812a4c6e8b0d2f4a6c8e0b1d');
    await expect(copy(page)).toBeFocused();
  });

  test('Space copies too', async ({ page }) => {
    await page.evaluate(() => navigator.clipboard.writeText(''));
    await copy(page).focus();
    await page.keyboard.press('Space');
    await expect(status(page)).toHaveText('Copied');
    expect(await page.evaluate(() => navigator.clipboard.readText())).toBe('9f2c4e1a7b3d5f60812a4c6e8b0d2f4a6c8e0b1d');
  });

  test('the copy buttons are Tab stops in page order', async ({ page }) => {
    await copy(page).focus();
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-identifier-address-copy')).toBeFocused();
  });
});

test.describe('behaviour', () => {
  test('a refused copy says so in words and selects the text', async ({ page }) => {
    await refuseClipboard(page);
    await copy(page).click();
    await expect(status(page)).toHaveText('Could not copy. Select the text to copy it.');
    expect(await page.evaluate(() => window.getSelection().toString())).toBe('9f2c4e1a7b3d5f60812a4c6e8b0d2f4a6c8e0b1d');
  });

  test('with no clipboard at all, the copy fails in words', async ({ page }) => {
    await page.evaluate(() => Object.defineProperty(navigator, 'clipboard', { value: undefined }));
    await copy(page).click();
    await expect(status(page)).toHaveText('Could not copy. Select the text to copy it.');
  });

  test('the words clear after 4 seconds', async ({ page }) => {
    await copy(page).click();
    await expect(status(page)).toHaveText('Copied');
    await page.clock.runFor(3900);
    await expect(status(page)).toHaveText('Copied');
    await page.clock.runFor(200);
    await expect(status(page)).toHaveText('');
  });

  test('a redraw does not clear the words', async ({ page }) => {
    await copy(page).click();
    await expect(status(page)).toHaveText('Copied');
    await page.locator('#example-identifier-next').click();
    await expect(page.locator('#example-identifier-record')).toHaveText('R-143');
    await expect(status(page)).toHaveText('Copied');
  });

  test('a long identifier wraps beside its button instead of widening the page', async ({ page }) => {
    const address = page.locator('#example-identifier-address');
    const [box, parent, button] = await Promise.all([
      address.boundingBox(),
      address.locator('xpath=..').boundingBox(),
      page.locator('#example-identifier-address-copy').boundingBox(),
    ]);
    expect(box.x + box.width).toBeLessThanOrEqual(parent.x + parent.width + 0.5);
    const code = await address.locator('code').boundingBox();
    expect(code.height).toBeGreaterThan(button.height / 2);
    expect(button.x).toBeGreaterThan(code.x + code.width - 0.5);
  });
});

test.describe('appearance', () => {
  test('the identifier is the mono face at the size and colour around it', async ({ page }) => {
    const code = sha(page).locator('code');
    expect(await style(code, 'font-family')).toBe(await tokenValue(code, 'font-family', '--armature-font-mono'));
    expect(await style(code, 'font-size')).toBe(await style(sha(page), 'font-size'));
    expect(await style(code, 'color')).toBe(await style(sha(page), 'color'));
  });

  test('the button sits space-1 after the identifier, centred on it', async ({ page }) => {
    const [code, button] = await Promise.all([sha(page).locator('code').boundingBox(), copy(page).boundingBox()]);
    expect(button.x - (code.x + code.width)).toBeCloseTo(await px(sha(page), '--armature-space-1'), 0);
    expect(button.y + button.height / 2).toBeCloseTo(code.y + code.height / 2, 0);
  });

  test('Copied is small and muted, space-1 after the button; a failure is error emphasis', async ({ page }) => {
    await copy(page).click();
    await expect(status(page)).toHaveText('Copied');
    const [button, words] = await Promise.all([copy(page).boundingBox(), status(page).boundingBox()]);
    expect(words.x - (button.x + button.width)).toBeCloseTo(await px(sha(page), '--armature-space-1'), 0);
    expect(parseFloat(await style(status(page), 'font-size'))).toBe(await px(sha(page), '--armature-text-small'));
    expect(await style(status(page), 'color')).toBe(await tokenValue(sha(page), 'color', '--armature-muted'));
    await refuseClipboard(page);
    await copy(page).click();
    await expect(status(page)).toHaveText(/Could not copy/);
    expect(await style(status(page), 'color')).toBe(await tokenValue(sha(page), 'color', '--armature-error-emphasis'));
  });
});
