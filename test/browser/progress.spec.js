const { test, expect } = require('./helpers');

// The progress example: an import that Advance fills a quarter at a time, a
// storage bar with its own value words, and an indeterminate export.
const bar = (page, name) => page.getByRole('progressbar', { name });

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=progress');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
});

test('each bar is a progressbar named by its visible label', async ({ page }) => {
  for (const name of ['Import', 'Storage', 'Preparing export']) {
    await expect(bar(page, name)).toBeVisible();
  }
});

test('determinate progress exposes its value and its words', async ({ page }) => {
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '25%');
  await expect(bar(page, 'Import')).toHaveJSProperty('position', 0.25);
  await expect(bar(page, 'Storage')).toHaveAttribute('aria-valuetext', '3.2 of 8 GB');
  await expect(page.locator('#example-storage .armature-progress-value')).toHaveText('3.2 of 8 GB');
});

test('the bar and its words follow the value', async ({ page }) => {
  const advance = page.getByRole('button', { name: 'Advance' });
  await advance.click();
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '50%');
  await expect(page.locator('#example-import .armature-progress-value')).toHaveText('50%');
  await advance.click();
  await advance.click();
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '100%');
  await expect(advance).toBeDisabled();
  await page.getByRole('button', { name: 'Reset' }).click();
  await expect(bar(page, 'Import')).toHaveAttribute('aria-valuetext', '0%');
});

test('the bar is the small spacing step tall with a recessed, bordered track', async ({ page }) => {
  const measured = await bar(page, 'Import').evaluate(el => {
    const probe = document.createElement('div');
    probe.style.height = 'var(--armature-space-2)';
    probe.style.color = 'var(--armature-control-border)';
    probe.style.backgroundColor = 'var(--armature-recessed)';
    el.parentElement.appendChild(probe);
    const expected = getComputedStyle(probe);
    const actual = getComputedStyle(el);
    const result = {
      height: el.getBoundingClientRect().height,
      expectedHeight: probe.getBoundingClientRect().height,
      border: actual.borderTopColor,
      expectedBorder: expected.color,
      track: actual.backgroundColor,
      expectedTrack: expected.backgroundColor
    };
    probe.remove();
    return result;
  });
  expect(measured.height).toBeCloseTo(measured.expectedHeight, 0);
  expect(measured.border).toBe(measured.expectedBorder);
  expect(measured.track).toBe(measured.expectedTrack);
});

test('indeterminate progress has no value and its segment moves', async ({ page }) => {
  const exportBar = bar(page, 'Preparing export');
  await expect(exportBar).not.toHaveAttribute('aria-valuenow', /.*/);
  await expect(exportBar).not.toHaveAttribute('aria-valuetext', /.*/);
  await expect(page.locator('#example-export .armature-progress-value')).toHaveCount(0);
  const animation = await exportBar.evaluate(el => {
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

test('right to left, the indeterminate segment starts at the right', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.locator('html').evaluate(el => el.setAttribute('dir', 'rtl'));
  const animation = await bar(page, 'Preparing export').evaluate(el => {
    const s = getComputedStyle(el);
    return { name: s.animationName, position: s.backgroundPositionX };
  });
  expect(animation).toEqual({ name: 'armature-progress-sweep-rtl', position: '100%' });
});

test('progress is not a Tab stop and is not a live region', async ({ page }) => {
  for (const name of ['Import', 'Storage', 'Preparing export']) {
    await expect(bar(page, name)).not.toHaveAttribute('tabindex', /.*/);
    expect(await bar(page, name).evaluate(el => el.closest('[aria-live], [role=status], [role=alert]'))).toBeNull();
  }
  await page.getByRole('button', { name: 'Advance' }).focus();
  await page.keyboard.press('Tab');
  await expect(page.getByRole('button', { name: 'Reset' })).toBeFocused();
  await page.keyboard.press('Tab');
  const focused = await page.evaluate(() => document.activeElement.tagName);
  expect(focused).not.toBe('PROGRESS');
});
