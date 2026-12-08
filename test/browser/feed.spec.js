const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Feed, on the feed example. Activity shows entries 17 to
// 24 of 30, so it has more before and after; Finish loading delivers four
// entries at the end that asked, and Add an entry adds one after the latest.
// Mentions holds entries 1 and 2 and has no more. Each article's body ends
// with a Dismiss button.
const article = (page, n, feed = 'feed') => page.locator(`#example-${feed}-article-entry-${n}`);
const dismiss = (page, n, feed = 'feed') => page.locator(`#example-${feed === 'feed' ? 'feed' : 'mention'}-dismiss-${n}`);
const activity = page => page.getByRole('feed', { name: 'Activity' });
const focused = page => page.evaluate(() => {
  const element = document.activeElement;
  return element.tagName === 'ARTICLE' ? element.dataset.key : element.id;
});
const top = locator => locator.evaluate(el => el.getBoundingClientRect().top);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=feed');
});

async function press(page, ...keys) {
  for (const key of keys) await page.keyboard.press(key);
}

// Focus without scrolling, so a test controls what is in view.
async function focusQuietly(locator) {
  await locator.evaluate(el => el.focus({ preventScroll: true }));
}

// Press a button without Playwright scrolling it into view.
async function pressQuietly(page, selector) {
  await page.locator(selector).evaluate(el => el.click());
}

async function finishLoading(page) {
  await expect(page.locator('#example-feed-arrive')).toBeEnabled();
  await pressQuietly(page, '#example-feed-arrive');
  await expect(activity(page)).not.toHaveAttribute('aria-busy', /.*/);
}

// Loads every entry after the last, so Activity has no more after.
async function loadToLatest(page) {
  for (const [from, to] of [[24, 28], [28, 30]]) {
    await focusQuietly(article(page, from));
    await finishLoading(page);
    await expect(article(page, to)).toBeAttached();
  }
  await expect(page.locator('#example-feed')).toHaveAttribute('data-more-after', 'false');
}

test.describe('semantics', () => {
  test('a feed named by its label, with articles named by their byline and described by their body', async ({ page }) => {
    await expect(activity(page)).toBeVisible();
    await expect(activity(page).getByRole('article')).toHaveCount(8);
    await expect(article(page, 18)).toHaveAccessibleName('Entry 18, Radia Perlman');
    await expect(article(page, 18)).toHaveAccessibleDescription(/Radia Perlman updated the March invoice\./);
    await expect(article(page, 18)).toHaveAttribute('aria-posinset', '2');
  });

  test('the size is unknown while more can load, and known when it cannot', async ({ page }) => {
    await expect(article(page, 17)).toHaveAttribute('aria-setsize', '-1');
    await expect(article(page, 2, 'mentions')).toHaveAttribute('aria-setsize', '2');
    await expect(article(page, 2, 'mentions')).toHaveAttribute('aria-posinset', '2');
  });

  test('busy with a Loading spinner at the end that loads, until the articles arrive', async ({ page }) => {
    await expect(activity(page)).not.toHaveAttribute('aria-busy', /.*/);
    await focusQuietly(article(page, 24));
    await expect(activity(page)).toHaveAttribute('aria-busy', 'true');
    const loading = page.locator('#example-feed-loading-after');
    await expect(loading.getByRole('status')).toHaveText('Loading');
    await expect(page.locator('#example-feed-loading-before')).toHaveCount(0);
    expect(await loading.evaluate(el => el.previousElementSibling.getAttribute('role'))).toBe('feed');
    await finishLoading(page);
    await expect(loading).toHaveCount(0);
    await expect(activity(page).getByRole('article')).toHaveCount(12);
  });

  test('a feed with no articles and no more shows No items', async ({ page }) => {
    await dismiss(page, 1, 'mentions').click();
    await dismiss(page, 2, 'mentions').click();
    await expect(page.locator('#example-mentions-empty')).toHaveText('No items');
    await expect(page.locator('#example-feed-empty')).toHaveCount(0);
  });
});

test.describe('Tab', () => {
  test('each article is a Tab stop, followed by the controls inside it', async ({ page }) => {
    await focusQuietly(article(page, 18));
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-feed-dismiss-18');
    await press(page, 'Tab');
    expect(await focused(page)).toBe('entry-19');
    await press(page, 'Shift+Tab', 'Shift+Tab');
    expect(await focused(page)).toBe('entry-18');
  });
});

test.describe('Page Down and Page Up', () => {
  test('move focus to the next and previous article, from the article or inside it', async ({ page }) => {
    await article(page, 18).focus();
    await press(page, 'PageDown');
    expect(await focused(page)).toBe('entry-19');
    await press(page, 'PageUp');
    expect(await focused(page)).toBe('entry-18');
    await dismiss(page, 19).focus();
    await press(page, 'PageDown');
    expect(await focused(page)).toBe('entry-20');
  });

  test('past the last article they ask for more, and focus moves to the next article when it arrives', async ({ page }) => {
    await article(page, 24).focus();
    await press(page, 'PageDown');
    expect(await focused(page)).toBe('entry-24');
    await expect(activity(page)).toHaveAttribute('aria-busy', 'true');
    await finishLoading(page);
    await expect.poll(() => focused(page)).toBe('entry-25');
  });

  test('past the first article they ask for more, and focus moves to the previous article when it arrives', async ({ page }) => {
    await article(page, 17).focus();
    await press(page, 'PageUp');
    expect(await focused(page)).toBe('entry-17');
    await expect(page.locator('#example-feed-loading-before')).toBeVisible();
    await finishLoading(page);
    await expect.poll(() => focused(page)).toBe('entry-16');
  });

  test('with no more in that direction they do nothing', async ({ page }) => {
    await article(page, 2, 'mentions').focus();
    await press(page, 'PageDown');
    expect(await focused(page)).toBe('entry-2');
    await article(page, 1, 'mentions').focus();
    await press(page, 'PageUp');
    expect(await focused(page)).toBe('entry-1');
  });
});

test.describe('Ctrl+End and Ctrl+Home', () => {
  test('Ctrl+End moves focus to the first focusable element after the feed', async ({ page }) => {
    await article(page, 20).focus();
    await press(page, 'Control+End');
    expect(await focused(page)).toBe('example-feed-post');
  });

  test('Ctrl+Home moves focus to the element just before the feed, where Shift+Tab from the first article goes', async ({ page }) => {
    await article(page, 17).focus();
    await press(page, 'Shift+Tab');
    await page.evaluate(() => { window.beforeFeed = document.activeElement; });
    await dismiss(page, 20).focus();
    await press(page, 'Control+Home');
    expect(await page.evaluate(() => document.activeElement === window.beforeFeed)).toBe(true);
    expect(await page.evaluate(() => document.getElementById('example-feed').contains(document.activeElement))).toBe(false);
  });

  for (const [kind, markup] of [
    ['a text area', '<textarea id="reply">one\ntwo</textarea>'],
    ['a text input', '<input id="reply" type="text" value="one two">'],
    ['a select', '<select id="reply"><option>One</option><option>Two</option></select>'],
    ['an editable element', '<div id="reply" contenteditable="true">one two</div>'],
  ]) {
    test(`${kind} inside an article keeps Page Up, Page Down, Ctrl+Home and Ctrl+End`, async ({ page }) => {
      // The control is added in Mentions, and Activity is kept from loading
      // when the keys scroll the page, so no patch replaces it.
      await page.locator('#example-feed').evaluate(el => el.removeAttribute('data-load-event'));
      await article(page, 1, 'mentions').evaluate((el, html) => el.insertAdjacentHTML('beforeend', html), markup);
      await page.locator('#reply').focus();
      await press(page, 'Control+End', 'PageDown', 'Control+Home', 'PageUp');
      expect(await focused(page)).toBe('reply');
    });
  }
});

test.describe('loading', () => {
  test('scrolling that brings the last article into view asks for more after it', async ({ page }) => {
    await expect(activity(page)).not.toHaveAttribute('aria-busy', /.*/);
    await article(page, 24).evaluate(el => el.scrollIntoView({ block: 'end' }));
    await expect(activity(page)).toHaveAttribute('aria-busy', 'true');
    await expect(page.locator('#example-feed-loading-after')).toBeAttached();
  });

  test('scrolling that keeps the first article in view does not ask', async ({ page }) => {
    await article(page, 17).evaluate(el => el.scrollIntoView({ block: 'center' }));
    await page.mouse.wheel(0, 20);
    await page.mouse.wheel(0, -10);
    await expect(activity(page)).not.toHaveAttribute('aria-busy', /.*/);
  });
});

test.describe('keeping the place', () => {
  test('articles added before the first keep the articles in view where they are, and focus stays', async ({ page }) => {
    // With nothing more after, scrolling the last article into view asks
    // for nothing, so only the load before changes the feed.
    await loadToLatest(page);
    await article(page, 21).evaluate(el => el.scrollIntoView({ block: 'center' }));
    await focusQuietly(article(page, 17));
    await expect(page.locator('#example-feed-loading-before')).toBeAttached();
    await focusQuietly(article(page, 21));
    const before = await top(article(page, 21));
    await finishLoading(page);
    await expect(article(page, 13)).toBeAttached();
    expect(await top(article(page, 21))).toBe(before);
    expect(await focused(page)).toBe('entry-21');
  });

  test('when the first article is the one in view, its words stay put as it gains the divider above it', async ({ page }) => {
    await loadToLatest(page);
    await article(page, 17).evaluate(el => el.scrollIntoView({ block: 'start' }));
    await focusQuietly(article(page, 17));
    await expect(page.locator('#example-feed-loading-before')).toBeAttached();
    const words = page.locator('#example-feed-article-entry-17-byline');
    const before = await top(words);
    await finishLoading(page);
    await expect(article(page, 13)).toBeAttached();
    expect(await top(words)).toBe(before);
  });

  test('an article added after the last keeps the feed at its end when it was at the end', async ({ page }) => {
    await loadToLatest(page);
    await page.locator('#example-feed').evaluate(el => el.scrollIntoView({ block: 'end' }));
    await pressQuietly(page, '#example-feed-post');
    await expect(article(page, 31)).toBeAttached();
    const feedBottom = await page.locator('#example-feed').evaluate(el => el.getBoundingClientRect().bottom);
    expect(feedBottom).toBeLessThanOrEqual(await page.evaluate(() => window.innerHeight) + 1);
    expect(await focused(page)).not.toBe('entry-31');
  });

  test('an article added after the last leaves the view where it is otherwise', async ({ page }) => {
    await loadToLatest(page);
    await article(page, 20).evaluate(el => el.scrollIntoView({ block: 'start' }));
    const before = await top(article(page, 20));
    await pressQuietly(page, '#example-feed-post');
    await expect(article(page, 31)).toBeAttached();
    expect(Math.abs(await top(article(page, 20)) - before)).toBeLessThanOrEqual(1);
  });

  test('when the focused article leaves, focus moves to the next article', async ({ page }) => {
    await dismiss(page, 20).focus();
    await press(page, 'Enter');
    await expect(article(page, 20)).toHaveCount(0);
    expect(await focused(page)).toBe('entry-21');
  });

  test('when the focused article was the last, focus moves to the previous one', async ({ page }) => {
    await dismiss(page, 2, 'mentions').focus();
    await press(page, 'Enter');
    await expect(article(page, 2, 'mentions')).toHaveCount(0);
    expect(await focused(page)).toBe('entry-1');
  });
});

test.describe('appearance', () => {
  test('articles in one column, divided by line-coloured border-width lines, with space-3 around their content', async ({ page }) => {
    const first = article(page, 17);
    const second = article(page, 18);
    const scope = page.locator('#example-feed');
    const styles = el => {
      const s = getComputedStyle(el);
      return { top: s.borderTopWidth, style: s.borderTopStyle, colour: s.borderTopColor, padding: [s.paddingTop, s.paddingRight, s.paddingBottom, s.paddingLeft] };
    };
    const a = await first.evaluate(styles);
    const b = await second.evaluate(styles);
    expect(a.style).toBe('none');
    expect(b.style).toBe('solid');
    expect(parseFloat(b.top)).toBe(parseFloat(await tokenValue(scope, 'width', '--armature-border-width')));
    expect(b.colour).toBe(await tokenValue(scope, 'color', '--armature-line'));
    const space = await tokenValue(scope, 'padding-top', '--armature-space-3');
    expect(b.padding).toEqual([space, space, space, space]);
    const [boxA, boxB] = [await first.boundingBox(), await second.boundingBox()];
    expect(boxB.x).toBe(boxA.x);
    expect(boxB.width).toBe(boxA.width);
    expect(boxB.y).toBeGreaterThanOrEqual(boxA.y + boxA.height);
  });

  test('the focus ring is drawn inside the article', async ({ page }) => {
    await article(page, 18).focus();
    const ring = await article(page, 18).evaluate(el => ({ offset: parseFloat(getComputedStyle(el).outlineOffset), width: parseFloat(getComputedStyle(el).outlineWidth), style: getComputedStyle(el).outlineStyle }));
    expect(ring.style).not.toBe('none');
    expect(ring.offset).toBe(-ring.width);
  });

  test('the loading row is the spinner and muted Loading words, centred', async ({ page }) => {
    await focusQuietly(article(page, 24));
    const row = page.locator('#example-feed-loading-after');
    await expect(row).toBeVisible();
    const spinner = row.locator('.armature-spinner');
    const [rowBox, spinnerBox] = [await row.boundingBox(), await spinner.boundingBox()];
    expect(Math.abs((spinnerBox.x + spinnerBox.width / 2) - (rowBox.x + rowBox.width / 2))).toBeLessThanOrEqual(1);
    expect(await row.evaluate(el => getComputedStyle(el).color)).toBe(await tokenValue(page.locator('#example-feed'), 'color', '--armature-muted'));
  });

  test('No items is muted words', async ({ page }) => {
    await dismiss(page, 1, 'mentions').click();
    await dismiss(page, 2, 'mentions').click();
    const empty = page.locator('#example-mentions-empty');
    expect(await empty.evaluate(el => getComputedStyle(el).color)).toBe(await tokenValue(page.locator('#example-mentions'), 'color', '--armature-muted'));
  });
});
