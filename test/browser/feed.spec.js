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
  test('a feed is named by its label', async ({ page }) => {
    await expect(activity(page)).toBeVisible();
  });

  test('a feed holds its entries as articles', async ({ page }) => {
    await expect(activity(page).getByRole('article')).toHaveCount(8);
  });

  test('an article is named by its byline', async ({ page }) => {
    await expect(article(page, 18)).toHaveAccessibleName('Entry 18, Radia Perlman');
  });

  test('an article is described by its body', async ({ page }) => {
    await expect(article(page, 18)).toHaveAccessibleDescription(/Radia Perlman updated the March invoice\./);
  });

  test('an article gives its position while more can load', async ({ page }) => {
    await expect(article(page, 18)).toHaveAttribute('aria-posinset', '2');
  });

  test('an article gives its position when no more can load', async ({ page }) => {
    await expect(article(page, 2, 'mentions')).toHaveAttribute('aria-posinset', '2');
  });

  test('the size is unknown while more can load', async ({ page }) => {
    await expect(article(page, 17)).toHaveAttribute('aria-setsize', '-1');
  });

  test('the size is known when no more can load', async ({ page }) => {
    await expect(article(page, 2, 'mentions')).toHaveAttribute('aria-setsize', '2');
  });

  test('a feed is not busy before it asks for more', async ({ page }) => {
    await expect(activity(page)).not.toHaveAttribute('aria-busy', /.*/);
  });

  test.describe('while articles load at the end', () => {
    const loading = page => page.locator('#example-feed-loading-after');

    test.beforeEach(async ({ page }) => {
      await focusQuietly(article(page, 24));
      await expect(loading(page)).toBeAttached();
    });

    test('the feed is busy', async ({ page }) => {
      await expect(activity(page)).toHaveAttribute('aria-busy', 'true');
    });

    test('the loading row is a Loading status', async ({ page }) => {
      await expect(loading(page).getByRole('status')).toHaveText('Loading');
    });

    test('the loading row is just after the feed', async ({ page }) => {
      expect(await loading(page).evaluate(el => el.previousElementSibling.getAttribute('role'))).toBe('feed');
    });

    test('the end that does not load has no loading row', async ({ page }) => {
      await expect(page.locator('#example-feed-loading-before')).toHaveCount(0);
    });

    test('the feed stops being busy when the articles arrive', async ({ page }) => {
      await finishLoading(page);
      await expect(activity(page)).not.toHaveAttribute('aria-busy', /.*/);
    });

    test('the loading row leaves when the articles arrive', async ({ page }) => {
      await finishLoading(page);
      await expect(loading(page)).toHaveCount(0);
    });

    test('the articles that arrive join the feed', async ({ page }) => {
      await finishLoading(page);
      await expect(activity(page).getByRole('article')).toHaveCount(12);
    });
  });

  test('a feed with no articles shows No items when no more can load', async ({ page }) => {
    await dismiss(page, 1, 'mentions').click();
    await dismiss(page, 2, 'mentions').click();
    await expect(page.locator('#example-mentions-empty')).toHaveText('No items');
  });

  test('a feed with articles does not show No items', async ({ page }) => {
    await expect(page.locator('#example-feed-empty')).toHaveCount(0);
  });
});

test.describe('Tab', () => {
  test('Tab moves from an article to the control inside it', async ({ page }) => {
    await focusQuietly(article(page, 18));
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-feed-dismiss-18');
  });

  test('Tab moves from the control inside an article to the next article', async ({ page }) => {
    await focusQuietly(dismiss(page, 18));
    await press(page, 'Tab');
    expect(await focused(page)).toBe('entry-19');
  });

  test('Shift+Tab moves back through the control inside an article to the article', async ({ page }) => {
    await focusQuietly(article(page, 19));
    await press(page, 'Shift+Tab', 'Shift+Tab');
    expect(await focused(page)).toBe('entry-18');
  });
});

test.describe('Page Down and Page Up', () => {
  test('Page Down moves focus to the next article', async ({ page }) => {
    await article(page, 18).focus();
    await press(page, 'PageDown');
    expect(await focused(page)).toBe('entry-19');
  });

  test('Page Up moves focus to the previous article', async ({ page }) => {
    await article(page, 19).focus();
    await press(page, 'PageUp');
    expect(await focused(page)).toBe('entry-18');
  });

  test('Page Down inside an article moves focus to the next article', async ({ page }) => {
    await dismiss(page, 19).focus();
    await press(page, 'PageDown');
    expect(await focused(page)).toBe('entry-20');
  });

  test.describe('Page Down past the last article', () => {
    test.beforeEach(async ({ page }) => {
      await article(page, 24).focus();
      await press(page, 'PageDown');
    });

    test('keeps focus on the last article until more arrive', async ({ page }) => {
      expect(await focused(page)).toBe('entry-24');
    });

    test('asks for more', async ({ page }) => {
      await expect(activity(page)).toHaveAttribute('aria-busy', 'true');
    });

    test('moves focus to the next article when it arrives', async ({ page }) => {
      await finishLoading(page);
      await expect.poll(() => focused(page)).toBe('entry-25');
    });
  });

  test.describe('Page Up past the first article', () => {
    test.beforeEach(async ({ page }) => {
      await article(page, 17).focus();
      await press(page, 'PageUp');
    });

    test('keeps focus on the first article until more arrive', async ({ page }) => {
      expect(await focused(page)).toBe('entry-17');
    });

    test('asks for more', async ({ page }) => {
      await expect(page.locator('#example-feed-loading-before')).toBeVisible();
    });

    test('moves focus to the previous article when it arrives', async ({ page }) => {
      await finishLoading(page);
      await expect.poll(() => focused(page)).toBe('entry-16');
    });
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

  test('Ctrl+Home moves focus to the last focusable element before the feed', async ({ page }) => {
    // Shift+Tab from the first article goes to that element.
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
    // Each key is pressed in the article from which the feed would move focus:
    // Page Up needs an article before it, and Page Down one after it.
    for (const [name, key, n] of [
      ['Ctrl+End', 'Control+End', 1],
      ['Page Down', 'PageDown', 1],
      ['Ctrl+Home', 'Control+Home', 1],
      ['Page Up', 'PageUp', 2],
    ]) {
      test(`${kind} inside an article keeps ${name}`, async ({ page }) => {
        // The control is added in Mentions, and Activity is kept from loading
        // when the keys scroll the page, so no patch replaces it.
        await page.locator('#example-feed').evaluate(el => el.removeAttribute('data-load-event'));
        await article(page, n, 'mentions').evaluate((el, html) => el.insertAdjacentHTML('beforeend', html), markup);
        await page.locator('#reply').focus();
        await press(page, key);
        expect(await focused(page)).toBe('reply');
      });
    }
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
  test.describe('when articles arrive before the first', () => {
    test.beforeEach(async ({ page }) => {
      // With nothing more after, scrolling the last article into view asks
      // for nothing, so only the load before changes the feed.
      await loadToLatest(page);
      await article(page, 21).evaluate(el => el.scrollIntoView({ block: 'center' }));
      await focusQuietly(article(page, 17));
      await expect(page.locator('#example-feed-loading-before')).toBeAttached();
      await focusQuietly(article(page, 21));
    });

    test('the articles in view stay where they are', async ({ page }) => {
      const before = await top(article(page, 21));
      await finishLoading(page);
      await expect(article(page, 13)).toBeAttached();
      expect(await top(article(page, 21))).toBe(before);
    });

    test('focus stays on its article', async ({ page }) => {
      await finishLoading(page);
      await expect(article(page, 13)).toBeAttached();
      expect(await focused(page)).toBe('entry-21');
    });
  });

  test('the words of the first article in view stay put as it gains the divider above it', async ({ page }) => {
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

  test('focus moves to the next article when the focused article leaves', async ({ page }) => {
    await dismiss(page, 20).focus();
    await press(page, 'Enter');
    await expect(article(page, 20)).toHaveCount(0);
    expect(await focused(page)).toBe('entry-21');
  });

  test('focus moves to the previous article when the focused last article leaves', async ({ page }) => {
    await dismiss(page, 2, 'mentions').focus();
    await press(page, 'Enter');
    await expect(article(page, 2, 'mentions')).toHaveCount(0);
    expect(await focused(page)).toBe('entry-1');
  });
});

test.describe('appearance', () => {
  const styles = locator => locator.evaluate(el => {
    const s = getComputedStyle(el);
    return { top: s.borderTopWidth, style: s.borderTopStyle, colour: s.borderTopColor, padding: [s.paddingTop, s.paddingRight, s.paddingBottom, s.paddingLeft] };
  });

  test('articles stand in one column', async ({ page }) => {
    const [boxA, boxB] = [await article(page, 17).boundingBox(), await article(page, 18).boundingBox()];
    expect(boxB.x).toBe(boxA.x);
    expect(boxB.width).toBe(boxA.width);
    expect(boxB.y).toBeGreaterThanOrEqual(boxA.y + boxA.height);
  });

  test('an article has a line-coloured border-width line above it', async ({ page }) => {
    const scope = page.locator('#example-feed');
    const b = await styles(article(page, 18));
    expect(b.style).toBe('solid');
    expect(parseFloat(b.top)).toBe(parseFloat(await tokenValue(scope, 'width', '--armature-border-width')));
    expect(b.colour).toBe(await tokenValue(scope, 'color', '--armature-line'));
  });

  test('the first article has no line above it', async ({ page }) => {
    const a = await styles(article(page, 17));
    expect(a.style).toBe('none');
  });

  test('an article has space-3 around its content', async ({ page }) => {
    const b = await styles(article(page, 18));
    const space = await tokenValue(page.locator('#example-feed'), 'padding-top', '--armature-space-3');
    expect(b.padding).toEqual([space, space, space, space]);
  });

  test('the focus ring is drawn inside the article', async ({ page }) => {
    await article(page, 18).focus();
    const ring = await article(page, 18).evaluate(el => ({ offset: parseFloat(getComputedStyle(el).outlineOffset), width: parseFloat(getComputedStyle(el).outlineWidth), style: getComputedStyle(el).outlineStyle }));
    expect(ring.style).not.toBe('none');
    expect(ring.offset).toBe(-ring.width);
  });

  test('the loading row centres its spinner', async ({ page }) => {
    await focusQuietly(article(page, 24));
    const row = page.locator('#example-feed-loading-after');
    await expect(row).toBeVisible();
    const spinner = row.locator('.armature-spinner');
    const [rowBox, spinnerBox] = [await row.boundingBox(), await spinner.boundingBox()];
    expect(Math.abs((spinnerBox.x + spinnerBox.width / 2) - (rowBox.x + rowBox.width / 2))).toBeLessThanOrEqual(1);
  });

  test('the loading row is muted', async ({ page }) => {
    await focusQuietly(article(page, 24));
    const row = page.locator('#example-feed-loading-after');
    await expect(row).toBeVisible();
    expect(await row.evaluate(el => getComputedStyle(el).color)).toBe(await tokenValue(page.locator('#example-feed'), 'color', '--armature-muted'));
  });

  test('No items is muted words', async ({ page }) => {
    await dismiss(page, 1, 'mentions').click();
    await dismiss(page, 2, 'mentions').click();
    const empty = page.locator('#example-mentions-empty');
    expect(await empty.evaluate(el => getComputedStyle(el).color)).toBe(await tokenValue(page.locator('#example-mentions'), 'color', '--armature-muted'));
  });
});
