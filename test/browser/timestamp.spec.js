const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Timestamp, on the timestamp example. The relative
// timestamps count from 14:10:30 UTC on the server; the page's clock is
// simulated and paused a second after that moment, so only runFor moves it on.
const now = new Date('2026-09-26T14:10:30Z');
const time = (page, id) => page.locator(`#example-timestamp-${id}`);
const relative = (page, id) => time(page, id).locator('.armature-timestamp-relative');
const exact = (page, id) => time(page, id).locator('.armature-timestamp-exact');
const color = locator => locator.evaluate(el => getComputedStyle(el).color);

test.beforeEach(async ({ page }) => {
  // The clock runs while the page loads, and cannot be paused in its past, so
  // it starts early enough for a slow page to connect before the pause.
  await page.clock.install({ time: new Date(now.getTime() - 20000) });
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

  test('a relative time reads its words before the exact moment', async ({ page }) => {
    await expect(time(page, 'relative')).toHaveText('5 minutes ago (September 26, 2026, 14:05 UTC)');
  });

  test('a relative time carries the exact moment in UTC', async ({ page }) => {
    await expect(time(page, 'relative')).toHaveAttribute('datetime', '2026-09-26T14:05:09Z');
  });

  test('a relative time has no title', async ({ page }) => {
    await expect(time(page, 'relative')).not.toHaveAttribute('title');
  });

  test('nothing in a timestamp is a live region', async ({ page }) => {
    const example = page.locator('#catalogue-examples');
    await expect(example.locator('.armature-timestamp[aria-live], .armature-timestamp [aria-live], .armature-timestamp[role], .armature-timestamp [role]')).toHaveCount(0);
  });

  for (const [kind, words] of [
    ['missing words', 'Never published'],
    ['recorded words that are not a moment', 'Observed at boot, before the clock was set'],
  ]) {
    test(`${kind} are plain words`, async ({ page }) => {
      const example = page.locator('#catalogue-examples');
      await expect(example.getByText(words)).toHaveJSProperty('tagName', 'SPAN');
    });
  }
});

test.describe('behaviour', () => {
  test('a past moment counts back from the page clock', async ({ page }) => {
    await expect(relative(page, 'relative')).toHaveText('5 minutes ago');
  });

  test('a future moment counts forward from the page clock', async ({ page }) => {
    await expect(relative(page, 'future')).toHaveText('in 2 hours');
  });

  test('a relative time in the date form gives the exact date', async ({ page }) => {
    await expect(exact(page, 'future')).toHaveText('(September 26, 2026)');
  });

  test('a moment less than a minute ago is just now', async ({ page }) => {
    await expect(relative(page, 'now')).toHaveText('just now');
  });

  // Only the page clock moves in these tests, so the words change with no redraw.
  test('the words change within a second of the next whole unit', async ({ page }) => {
    await page.clock.runFor(28000);
    await expect(relative(page, 'now')).toHaveText('just now');
    await page.clock.runFor(2000);
    await expect(relative(page, 'now')).toHaveText('1 minute ago');
  });

  test('a past moment changes from minutes to hours as the clock runs', async ({ page }) => {
    await page.clock.runFor(30000);
    await expect(relative(page, 'now')).toHaveText('1 minute ago');
    await page.clock.runFor(60 * 60 * 1000);
    await expect(relative(page, 'now')).toHaveText('1 hour ago');
  });

  test('a future moment counts down as the clock runs', async ({ page }) => {
    await page.clock.runFor(30000);
    await page.clock.runFor(60 * 60 * 1000);
    await expect(relative(page, 'future')).toHaveText('in 1 hour');
  });

  test.describe('a redraw with a new moment', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-timestamp-observe').click();
    });

    test('moves datetime', async ({ page }) => {
      await expect(time(page, 'relative')).toHaveAttribute('datetime', '2026-09-26T14:10:00Z');
    });

    test('moves the words', async ({ page }) => {
      await expect(relative(page, 'relative')).toHaveText('just now');
    });

    test('moves the exact moment', async ({ page }) => {
      await expect(exact(page, 'relative')).toHaveText('(September 26, 2026, 14:10 UTC)');
    });
  });
});

test.describe('appearance', () => {
  test('the exact moment after relative words is muted', async ({ page }) => {
    const muted = await tokenValue(time(page, 'relative'), 'color', '--armature-muted');
    expect(await color(exact(page, 'relative'))).toBe(muted);
  });

  test('the missing words are muted', async ({ page }) => {
    const muted = await tokenValue(time(page, 'relative'), 'color', '--armature-muted');
    expect(await color(page.locator('#catalogue-examples').getByText('Never published'))).toBe(muted);
  });

  test('the words take the colour around them', async ({ page }) => {
    const scope = time(page, 'datetime');
    const parent = scope.locator('xpath=..');
    expect(await color(scope)).toBe(await color(parent));
  });

  test('the words take the size around them', async ({ page }) => {
    const [own, around] = await time(page, 'datetime').evaluate(el => [
      getComputedStyle(el).fontSize,
      getComputedStyle(el.parentElement).fontSize,
    ]);
    expect(own).toBe(around);
  });

  test('the words have tabular figures', async ({ page }) => {
    const figures = await time(page, 'datetime').evaluate(el => getComputedStyle(el).fontVariantNumeric);
    expect(figures).toBe('tabular-nums');
  });
});
