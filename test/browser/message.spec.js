const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Message, on the message example: a "Today" marker,
// Ada Lovelace's two-line message with a long link at the start, the
// reader's sent message and failed message (with a Try again button in its
// note) at the end, a "3 photos added to Our work" marker whose last words
// are a link, and a "10:50 Grace Hopper joined" marker that starts with a
// timestamp.
const message = (page, id) => page.locator(`#example-message-${id}`);
const style = (locator, ...names) => locator.evaluate((el, names) => {
  const s = getComputedStyle(el);
  return Object.fromEntries(names.map(name => [name, s.getPropertyValue(name)]));
}, names);
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=message');
});

test.describe('semantics', () => {
  test('a start or end message is an article', async ({ page }) => {
    await expect(message(page, 'ada')).toHaveRole('article');
    await expect(message(page, 'failed')).toHaveRole('article');
  });

  test('a message reads its parts in order from the speaker to the note', async ({ page }) => {
    await expect(message(page, 'failed')).toHaveText(/^\s*You\s*10:45\s*And the April one\?\s*Not sent\. The connection dropped\.\s*Try again\s*$/);
  });

  test('the time of a message carries its full timestamp', async ({ page }) => {
    await expect(message(page, 'ada').locator('time')).toHaveAttribute('datetime', '2026-12-08T10:42:00Z');
  });

  test('the time of a message reads as a clock time', async ({ page }) => {
    await expect(message(page, 'ada').locator('time')).toHaveText('10:42');
  });

  test('a marker is a paragraph', async ({ page }) => {
    expect(await message(page, 'day').evaluate(el => el.tagName)).toBe('P');
  });

  test('a marker has no speaker', async ({ page }) => {
    await expect(message(page, 'day')).toHaveText('Today');
  });

  test('a marker is not an article', async ({ page }) => {
    await expect(page.locator('.armature-message').and(page.getByRole('article'))).toHaveCount(3);
  });

  test('a message is never a live region of its own', async ({ page }) => {
    await expect(page.locator('.armature-message [aria-live], .armature-message[aria-live], .armature-message [role=status], .armature-message [role=alert]')).toHaveCount(0);
  });
});

test.describe('behaviour', () => {
  test('the words keep their own line breaks', async ({ page }) => {
    const words = message(page, 'ada').locator('.armature-message-words');
    expect(await words.evaluate(el => el.innerText)).toContain('ready.\nThe draft');
    const lineHeight = parseFloat((await style(words, 'line-height'))['line-height']);
    expect((await words.boundingBox()).height).toBeGreaterThanOrEqual(lineHeight * 2 - 1);
  });

  test('a long link wraps instead of widening the message', async ({ page }) => {
    expect(await message(page, 'ada').evaluate(el => el.scrollWidth <= el.clientWidth)).toBe(true);
  });

  test('a marker with a timestamp or a link in its words reads on one line', async ({ page }) => {
    for (const [id, words] of [['joined', '10:50 Grace Hopper joined'], ['photos', '3 photos added to Our work']]) {
      const marker = message(page, id);
      expect(await marker.evaluate(el => el.innerText)).toBe(words);
      const lineHeight = parseFloat((await style(marker, 'line-height'))['line-height']);
      expect((await marker.boundingBox()).height).toBeLessThan(lineHeight * 1.5);
    }
  });
});

test.describe('appearance', () => {
  for (const [what, id, side, surface] of [
    ['a start message', 'ada', 'start', 'paper'],
    ['an end message', 'sent', 'end', 'recessed'],
    ['a failed end message', 'failed', 'end', 'recessed'],
  ]) {
    const columnOf = page => message(page, id).evaluate(el => el.parentElement.getBoundingClientRect().toJSON());

    test(`${what} stands at the inline ${side}`, async ({ page }) => {
      const column = await columnOf(page);
      const box = await message(page, id).boundingBox();
      if (side === 'start') expect(box.x).toBeCloseTo(column.x, 0);
      else expect(box.x + box.width).toBeCloseTo(column.x + column.width, 0);
    });

    test(`${what} is on ${surface}`, async ({ page }) => {
      expect((await style(message(page, id), 'background-color'))['background-color']).toBe(await tokenValue(message(page, id), 'color', `--armature-${surface}`));
    });

    test(`${what} is at most 85% wide`, async ({ page }) => {
      const column = await columnOf(page);
      const box = await message(page, id).boundingBox();
      expect(box.width).toBeLessThanOrEqual(column.width * 0.85 + 1);
    });
  }

  test('a message has a line-coloured border', async ({ page }) => {
    const scope = message(page, 'sent');
    const s = await style(scope, 'border-top-width', 'border-top-style', 'border-top-color');
    expect(parseFloat(s['border-top-width'])).toBe(await px(scope, '--armature-border-width'));
    expect(s['border-top-style']).toBe('solid');
    expect(s['border-top-color']).toBe(await tokenValue(scope, 'color', '--armature-line'));
  });

  test('a message has panel corners', async ({ page }) => {
    const scope = message(page, 'sent');
    const s = await style(scope, 'border-top-left-radius');
    expect(parseFloat(s['border-top-left-radius'])).toBe(await px(scope, '--armature-radius-panel'));
  });

  test('a message has space-3 padding', async ({ page }) => {
    const scope = message(page, 'sent');
    const s = await style(scope, 'padding-top', 'padding-left');
    expect(parseFloat(s['padding-top'])).toBe(await px(scope, '--armature-space-3'));
    expect(parseFloat(s['padding-left'])).toBe(await px(scope, '--armature-space-3'));
  });

  test('the speaker is small 600 ink words', async ({ page }) => {
    const scope = message(page, 'ada');
    const f = await style(scope.locator('.armature-message-from'), 'font-size', 'font-weight', 'color');
    expect(parseFloat(f['font-size'])).toBe(await px(scope, '--armature-text-small'));
    expect(f['font-weight']).toBe('600');
    expect(f.color).toBe(await tokenValue(scope, 'color', '--armature-ink'));
  });

  test('the time is small muted words', async ({ page }) => {
    const scope = message(page, 'ada');
    const t = await style(scope.locator('time'), 'font-size', 'color');
    expect(parseFloat(t['font-size'])).toBe(await px(scope, '--armature-text-small'));
    expect(t.color).toBe(await tokenValue(scope, 'color', '--armature-muted'));
  });

  test('the words are base ink words', async ({ page }) => {
    const scope = message(page, 'ada');
    const w = await style(scope.locator('.armature-message-words'), 'font-size', 'color');
    expect(parseFloat(w['font-size'])).toBe(await px(scope, '--armature-text-base'));
    expect(w.color).toBe(await tokenValue(scope, 'color', '--armature-ink'));
  });

  test('the time is space-2 after the speaker', async ({ page }) => {
    const scope = message(page, 'ada');
    const [fromBox, timeBox] = [await scope.locator('.armature-message-from').boundingBox(), await scope.locator('time').boundingBox()];
    expect(timeBox.x - (fromBox.x + fromBox.width)).toBeCloseTo(await px(scope, '--armature-space-2'), 0);
  });

  test('the words are space-1 below the byline', async ({ page }) => {
    const scope = message(page, 'ada');
    const [byline, wordsBox] = [await scope.locator('.armature-message-byline').boundingBox(), await scope.locator('.armature-message-words').boundingBox()];
    expect(wordsBox.y - (byline.y + byline.height)).toBeCloseTo(await px(scope, '--armature-space-1'), 0);
  });

  test('a status is small muted words', async ({ page }) => {
    const sent = message(page, 'sent').locator('.armature-message-status');
    expect(parseFloat((await style(sent, 'font-size'))['font-size'])).toBe(await px(message(page, 'sent'), '--armature-text-small'));
    expect((await style(sent, 'color')).color).toBe(await tokenValue(message(page, 'sent'), 'color', '--armature-muted'));
  });

  test('an error status is error emphasis', async ({ page }) => {
    const failed = message(page, 'failed').locator('.armature-message-status');
    expect((await style(failed, 'color')).color).toBe(await tokenValue(message(page, 'failed'), 'color', '--armature-error-emphasis'));
  });

  test('a marker is centred small muted words with no surface', async ({ page }) => {
    const marker = message(page, 'photos');
    const column = await marker.evaluate(el => el.parentElement.getBoundingClientRect().toJSON());
    const box = await marker.boundingBox();
    expect(box.x + box.width / 2).toBeCloseTo(column.x + column.width / 2, 0);
    const s = await style(marker, 'font-size', 'color', 'border-top-style', 'background-color');
    expect(parseFloat(s['font-size'])).toBe(await px(marker, '--armature-text-small'));
    expect(s.color).toBe(await tokenValue(marker, 'color', '--armature-muted'));
    expect(s['border-top-style']).toBe('none');
    expect(s['background-color']).toBe('rgba(0, 0, 0, 0)');
  });

  test('in a right-to-left page the start side is on the right', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const column = await message(page, 'ada').evaluate(el => el.parentElement.getBoundingClientRect().toJSON());
    const start = await message(page, 'ada').boundingBox();
    const end = await message(page, 'sent').boundingBox();
    expect(start.x + start.width).toBeCloseTo(column.x + column.width, 0);
    expect(end.x).toBeCloseTo(column.x, 0);
  });
});
