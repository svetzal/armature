const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Timestamp, on the timestamp example. The relative
// timestamps count from 14:10:30 UTC on the server; the page's clock is
// simulated from that moment and paused, so only runFor moves it on.
const now = new Date('2026-09-26T14:10:30Z');
const time = (page, id) => page.locator(`#example-timestamp-${id}`);
const relative = (page, id) => time(page, id).locator('.armature-timestamp-relative');
const exact = (page, id) => time(page, id).locator('.armature-timestamp-exact');
const color = locator => locator.evaluate(el => getComputedStyle(el).color);

test.beforeEach(async ({ page }) => {
  await page.clock.install({ time: now });
  await visitLive(page, '/ui?node=timestamp');
  await page.clock.pauseAt(new Date(now.getTime() + 1000));
});

test.describe('semantics', () => {
  test('each form is a time carrying the exact moment in UTC', async ({ page }) => {
    for (const [id, words] of [
      ['date', 'September 26, 2026'],
      ['datetime', 'September 26, 2026, 14:05 UTC'],
      ['precise', 'September 26, 2026, 14:05:09 UTC'],
    ]) {
      expect(await time(page, id).evaluate(el => el.tagName)).toBe('TIME');
      await expect(time(page, id)).toHaveText(words);
      await expect(time(page, id)).toHaveAttribute('datetime', '2026-09-26T14:05:09Z');
    }
  });

  test('a relative time reads its words, then the exact moment, as text', async ({ page }) => {
    await expect(time(page, 'relative')).toHaveText('5 minutes ago (September 26, 2026, 14:05 UTC)');
    await expect(time(page, 'relative')).toHaveAttribute('datetime', '2026-09-26T14:05:09Z');
    await expect(time(page, 'relative')).not.toHaveAttribute('title');
  });

  test('nothing in a timestamp is a live region', async ({ page }) => {
    const example = page.locator('#catalogue-examples');
    await expect(example.locator('.armature-timestamp[aria-live], .armature-timestamp [aria-live], .armature-timestamp[role], .armature-timestamp [role]')).toHaveCount(0);
  });

  test('missing words and recorded words that are not a moment are plain words', async ({ page }) => {
    const example = page.locator('#catalogue-examples');
    await expect(example.getByText('Never published')).toHaveJSProperty('tagName', 'SPAN');
    await expect(example.getByText('Observed at boot, before the clock was set')).toHaveJSProperty('tagName', 'SPAN');
  });
});

test.describe('behaviour', () => {
  test('relative words count from the page clock, past and future', async ({ page }) => {
    await expect(relative(page, 'relative')).toHaveText('5 minutes ago');
    await expect(relative(page, 'future')).toHaveText('in 2 hours');
    await expect(exact(page, 'future')).toHaveText('(September 26, 2026)');
    await expect(relative(page, 'now')).toHaveText('just now');
  });

  test('the words change within a second of the next whole unit, with no redraw', async ({ page }) => {
    await page.clock.runFor(28000);
    await expect(relative(page, 'now')).toHaveText('just now');
    await page.clock.runFor(2000);
    await expect(relative(page, 'now')).toHaveText('1 minute ago');
    await page.clock.runFor(60 * 60 * 1000);
    await expect(relative(page, 'now')).toHaveText('1 hour ago');
    await expect(relative(page, 'future')).toHaveText('in 1 hour');
  });

  test('a redraw with a new moment moves the words, the exact moment and datetime', async ({ page }) => {
    await page.locator('#example-timestamp-observe').click();
    await expect(time(page, 'relative')).toHaveAttribute('datetime', '2026-09-26T14:10:00Z');
    await expect(relative(page, 'relative')).toHaveText('just now');
    await expect(exact(page, 'relative')).toHaveText('(September 26, 2026, 14:10 UTC)');
  });
});

test.describe('appearance', () => {
  test('the exact moment after relative words and the missing words are muted', async ({ page }) => {
    const scope = time(page, 'relative');
    const muted = await tokenValue(scope, 'color', '--armature-muted');
    expect(await color(exact(page, 'relative'))).toBe(muted);
    expect(await color(page.locator('#catalogue-examples').getByText('Never published'))).toBe(muted);
  });

  test('the words take the colour and size around them, with tabular figures', async ({ page }) => {
    const scope = time(page, 'datetime');
    const parent = scope.locator('xpath=..');
    expect(await color(scope)).toBe(await color(parent));
    const [own, around, figures] = await scope.evaluate(el => [
      getComputedStyle(el).fontSize,
      getComputedStyle(el.parentElement).fontSize,
      getComputedStyle(el).fontVariantNumeric,
    ]);
    expect(own).toBe(around);
    expect(figures).toBe('tabular-nums');
  });
});
