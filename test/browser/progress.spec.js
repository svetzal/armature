const { test, expect, visitLive, tokenValue } = require('./helpers');

// The progress example: an import that Advance fills a quarter at a time, a
// storage bar with its own value words, and an indeterminate export.
const bar = (page, name) => page.getByRole('progressbar', { name });

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=progress');
});

test('each bar is a progressbar named by its visible label', async ({ page }) => {
  for (const name of ['Import', 'Storage', 'Preparing export']) {
    await expect(bar(page, name)).toBeVisible();
  }
});

test('determinate progress exposes its value', async ({ page }) => {
  await expect(bar(page, 'Import')).toHaveJSProperty('position', 0.25);
});

test('determinate progress exposes its value words', async ({ page }) => {
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '25%');
  await expect(bar(page, 'Storage')).toHaveAttribute('aria-valuetext', '3.2 of 8 GB');
});

test('determinate progress shows its value words', async ({ page }) => {
  await expect(page.locator('#example-storage .armature-progress-value')).toHaveText('3.2 of 8 GB');
});

test('the bar follows the value', async ({ page }) => {
  await page.getByRole('button', { name: 'Advance' }).click();
  await expect(bar(page, 'Import')).toHaveJSProperty('position', 0.5);
});

test('the visible words follow the value', async ({ page }) => {
  await page.getByRole('button', { name: 'Advance' }).click();
  await expect(page.locator('#example-import .armature-progress-value')).toHaveText('50%');
});

test('the exposed words follow the value', async ({ page }) => {
  const advance = page.getByRole('button', { name: 'Advance' });
  await advance.click();
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '50%');
  await advance.click();
  await advance.click();
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '100%');
  await page.getByRole('button', { name: 'Reset' }).click();
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '0%');
});

test('Advance is disabled once the import is complete', async ({ page }) => {
  const advance = page.getByRole('button', { name: 'Advance' });
  await expect(advance).toBeEnabled();
  for (let press = 0; press < 3; press++) await advance.click();
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '100%');
  await expect(advance).toBeDisabled();
});

test('the bar is the small spacing step tall', async ({ page }) => {
  const measured = await bar(page, 'Import').evaluate(el => {
    const probe = document.createElement('div');
    probe.style.height = 'var(--armature-space-2)';
    el.parentElement.appendChild(probe);
    const result = {
      height: el.getBoundingClientRect().height,
      expectedHeight: probe.getBoundingClientRect().height
    };
    probe.remove();
    return result;
  });
  expect(measured.height).toBeCloseTo(measured.expectedHeight, 0);
});

test('the track has the control border colour', async ({ page }) => {
  const border = await tokenValue(bar(page, 'Import').locator('..'), 'color', '--armature-control-border');
  await expect(bar(page, 'Import')).toHaveCSS('border-top-color', border);
});

test('the track is recessed', async ({ page }) => {
  const recessed = await tokenValue(bar(page, 'Import').locator('..'), 'background-color', '--armature-recessed');
  await expect(bar(page, 'Import')).toHaveCSS('background-color', recessed);
});

test('indeterminate progress exposes no value', async ({ page }) => {
  const exportBar = bar(page, 'Preparing export');
  await expect(exportBar).not.toHaveAttribute('aria-valuenow', /.*/);
  await expect(exportBar).not.toHaveAttribute('aria-valuetext', /.*/);
});

test('indeterminate progress shows no value words', async ({ page }) => {
  await expect(page.locator('#example-export .armature-progress-value')).toHaveCount(0);
});

test('the indeterminate segment moves', async ({ page }) => {
  const animation = await bar(page, 'Preparing export').evaluate(el => {
    const style = getComputedStyle(el);
    return { name: style.animationName, iterations: style.animationIterationCount };
  });
  expect(animation).toEqual({ name: 'armature-progress-sweep', iterations: 'infinite' });
});

test('with reduced motion the indeterminate segment stands still at the inline start', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  const style = await bar(page, 'Preparing export').evaluate(el => {
    const s = getComputedStyle(el);
    return { duration: s.animationDuration, iterations: s.animationIterationCount, position: s.backgroundPositionX };
  });
  expect(style.duration).toBe('0s');
  expect(style.iterations).toBe('1');
  expect(style.position).toBe('0%');
});

test('in a right-to-left page the indeterminate segment starts at the right', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.locator('html').evaluate(el => el.setAttribute('dir', 'rtl'));
  const animation = await bar(page, 'Preparing export').evaluate(el => {
    const s = getComputedStyle(el);
    return { name: s.animationName, position: s.backgroundPositionX };
  });
  expect(animation).toEqual({ name: 'armature-progress-sweep-rtl', position: '100%' });
});

test('progress is not a Tab stop', async ({ page }) => {
  for (const name of ['Import', 'Storage', 'Preparing export']) {
    await expect(bar(page, name)).not.toHaveAttribute('tabindex', /.*/);
  }
  await page.getByRole('button', { name: 'Advance' }).focus();
  await page.keyboard.press('Tab');
  await expect(page.getByRole('button', { name: 'Reset' })).toBeFocused();
  await page.keyboard.press('Tab');
  const focused = await page.evaluate(() => document.activeElement.tagName);
  expect(focused).not.toBe('PROGRESS');
});

test('progress is not a live region', async ({ page }) => {
  for (const name of ['Import', 'Storage', 'Preparing export']) {
    expect(await bar(page, name).evaluate(el => el.closest('[aria-live], [role=status], [role=alert]'))).toBeNull();
  }
});
