const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Conversation, on the conversation example: twelve
// messages with Ada Lovelace, more than the log shows at once. Receive a
// reply adds a message from Ada; Send a message adds one from the reader
// and sends the log to the newest. Quiet has no messages.
const log = page => page.locator('#example-conversation-log');
const jump = page => page.locator('#example-conversation-jump');
const bar = page => page.locator('#example-conversation-jump-bar');
const place = page => log(page).evaluate(el => ({ top: el.scrollTop, bottom: el.scrollHeight - el.scrollTop - el.clientHeight, page: el.clientHeight }));
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=conversation');
});

// Chromium animates a keyboard scroll, so a key's result is read once the
// log reports scrollend.
async function pressAndSettle(page, key) {
  await log(page).evaluate(el => {
    window.logSettled = new Promise(resolve => el.addEventListener('scrollend', resolve, { once: true }));
  });
  await page.keyboard.press(key);
  await page.evaluate(() => window.logSettled);
  return place(page);
}

async function atNewest(page) {
  await expect.poll(async () => (await place(page)).bottom).toBeLessThanOrEqual(1);
}

async function scrollTo(page, top) {
  await log(page).evaluate((el, top) => { el.scrollTop = top; }, top);
}

async function receive(page, times = 1) {
  for (let n = 0; n < times; n++) {
    const count = await log(page).locator('article').count();
    await page.locator('#example-chat-receive').evaluate(el => el.click());
    await expect(log(page).locator('article')).toHaveCount(count + 1);
  }
}

test.describe('semantics', () => {
  test('the log is named by its label', async ({ page }) => {
    await expect(page.getByRole('log', { name: 'Messages with Ada Lovelace' })).toBeVisible();
  });

  test('the log is focusable', async ({ page }) => {
    await expect(page.getByRole('log', { name: 'Messages with Ada Lovelace' })).toHaveAttribute('tabindex', '0');
  });

  test('the log holds the messages as articles', async ({ page }) => {
    await expect(page.getByRole('log', { name: 'Messages with Ada Lovelace' }).getByRole('article')).toHaveCount(12);
  });

  test('the jump control is outside the log', async ({ page }) => {
    expect(await log(page).evaluate((el, jump) => el.contains(jump), await jump(page).elementHandle())).toBe(false);
  });

  test('the jump control is a button', async ({ page }) => {
    await expect(jump(page)).toHaveRole('button');
  });

  test('the jump control is not announced', async ({ page }) => {
    expect(await jump(page).evaluate(el => !!el.closest('[aria-live], [role=status], [role=log], [role=alert]'))).toBe(false);
  });

  test('an empty log says Nothing has been said yet', async ({ page }) => {
    await expect(page.locator('#example-quiet-empty')).toHaveText('Nothing has been said yet.');
  });

  test('the words of an empty log are inside the log', async ({ page }) => {
    await expect(page.getByRole('log', { name: 'Quiet' })).toContainText('Nothing has been said yet.');
  });

  test('the words of an empty log are muted', async ({ page }) => {
    const empty = page.locator('#example-quiet-empty');
    expect(await empty.evaluate(el => getComputedStyle(el).color)).toBe(await tokenValue(page.locator('#example-quiet'), 'color', '--armature-muted'));
  });

  test('a log with messages does not show the words of an empty log', async ({ page }) => {
    await expect(page.locator('#example-conversation-empty')).toBeHidden();
  });
});

test.describe('Tab', () => {
  test('the log is one Tab stop', async ({ page }) => {
    await log(page).focus();
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-chat-receive')).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(log(page)).toBeFocused();
  });

  test('Tab moves from the log to the jump control when it shows', async ({ page }) => {
    await log(page).focus();
    await scrollTo(page, 0);
    await expect(bar(page)).toBeVisible();
    await page.keyboard.press('Tab');
    await expect(jump(page)).toBeFocused();
  });
});

test.describe('keys on the log', () => {
  test.beforeEach(async ({ page }) => {
    await log(page).focus();
  });

  test('Home goes to the oldest message', async ({ page }) => {
    await page.keyboard.press('Home');
    await expect.poll(async () => (await place(page)).top).toBe(0);
  });

  test('End goes to the newest message', async ({ page }) => {
    await page.keyboard.press('Home');
    await expect.poll(async () => (await place(page)).top).toBe(0);
    await page.keyboard.press('End');
    await atNewest(page);
  });

  for (const [name, key] of [['Page Up', 'PageUp'], ['Shift+Space', 'Shift+Space']]) {
    test(`${name} scrolls back by a page`, async ({ page }) => {
      const start = await place(page);
      const after = await pressAndSettle(page, key);
      expect(start.top - after.top).toBeGreaterThan(start.page / 2);
    });
  }

  for (const [name, key] of [['Page Down', 'PageDown'], ['Space', 'Space']]) {
    test(`${name} scrolls forward by a page`, async ({ page }) => {
      const before = await pressAndSettle(page, 'PageUp');
      const after = await pressAndSettle(page, key);
      expect(after.top - before.top).toBeGreaterThan(before.page / 2);
    });
  }

  test('Up scrolls back by a line', async ({ page }) => {
    const start = await place(page);
    const afterUp = await pressAndSettle(page, 'ArrowUp');
    expect(start.top - afterUp.top).toBeGreaterThan(0);
    expect(start.top - afterUp.top).toBeLessThan(start.page / 2);
  });

  test('Down scrolls forward by the line that Up scrolls back', async ({ page }) => {
    // From a line above the newest, so the end of the log cannot stop Down.
    const start = await pressAndSettle(page, 'ArrowUp');
    await pressAndSettle(page, 'ArrowUp');
    expect((await pressAndSettle(page, 'ArrowDown')).top).toBe(start.top);
  });
});

test.describe('following the newest', () => {
  test('the conversation opens at the newest message', async ({ page }) => {
    await atNewest(page);
    await expect(bar(page)).toBeHidden();
  });

  test('a new message comes into view while the log is at the newest', async ({ page }) => {
    await receive(page);
    await atNewest(page);
    const [logBox, last] = [await log(page).boundingBox(), await log(page).locator('article').last().boundingBox()];
    expect(last.y + last.height).toBeLessThanOrEqual(logBox.y + logBox.height);
    expect(last.y).toBeGreaterThanOrEqual(logBox.y);
  });

  test('a new message does not show the jump control while the log is at the newest', async ({ page }) => {
    await receive(page);
    await atNewest(page);
    await expect(bar(page)).toBeHidden();
  });

  test('within target-size of the end still counts as at the newest', async ({ page }) => {
    const near = await px(log(page), '--armature-target-size');
    const { top } = await place(page);
    await scrollTo(page, top - (near - 2));
    await expect(bar(page)).toBeHidden();
    await receive(page);
    await atNewest(page);
  });

  test('a change of the log size keeps the newest in view while following', async ({ page }) => {
    await page.setViewportSize({ width: 700, height: 900 });
    await atNewest(page);
    await page.setViewportSize({ width: 1280, height: 600 });
    await atNewest(page);
  });

  test('a new message leaves the view where it is while scrolled back', async ({ page }) => {
    await scrollTo(page, 0);
    await expect(bar(page)).toBeVisible();
    await receive(page);
    expect((await place(page)).top).toBe(0);
    await receive(page);
    expect((await place(page)).top).toBe(0);
  });

  test('the jump control counts the messages that arrive while scrolled back', async ({ page }) => {
    await scrollTo(page, 0);
    await expect(jump(page)).toHaveText('Jump to newest');
    await receive(page);
    await expect(jump(page)).toHaveText('1 new message');
    await receive(page);
    await expect(jump(page)).toHaveText('2 new messages');
  });

  for (const [how, activate] of [
    ['Enter', async page => { await jump(page).focus(); await page.keyboard.press('Enter'); }],
    ['Space', async page => { await jump(page).focus(); await page.keyboard.press('Space'); }],
    ['a click', page => jump(page).click()],
  ]) {
    test.describe(`${how} on the jump control`, () => {
      test.beforeEach(async ({ page }) => {
        await scrollTo(page, 0);
        await receive(page, 2);
        await expect(bar(page)).toBeVisible();
        await activate(page);
        await atNewest(page);
      });

      test('goes to the newest', async ({ page }) => {
        await atNewest(page);
      });

      test('hides the jump control', async ({ page }) => {
        await expect(bar(page)).toBeHidden();
      });

      test('moves focus to the log', async ({ page }) => {
        await expect(log(page)).toBeFocused();
      });

      test('follows the newest again', async ({ page }) => {
        await receive(page);
        await atNewest(page);
      });
    });
  }

  test.describe('scrolling back to the newest', () => {
    test.beforeEach(async ({ page }) => {
      await scrollTo(page, 0);
      await receive(page);
      await expect(jump(page)).toHaveText('1 new message');
      await log(page).focus();
      await page.keyboard.press('End');
    });

    test('hides the jump control', async ({ page }) => {
      await expect(bar(page)).toBeHidden();
    });

    test('resets the count of the jump control', async ({ page }) => {
      await expect(bar(page)).toBeHidden();
      await scrollTo(page, 0);
      await expect(jump(page)).toHaveText('Jump to newest');
    });
  });

  test('sending a message goes to the newest wherever the reader was', async ({ page }) => {
    await scrollTo(page, 0);
    await expect(bar(page)).toBeVisible();
    const count = await log(page).locator('article').count();
    await page.locator('#example-chat-send').click();
    await expect(log(page).locator('article')).toHaveCount(count + 1);
    await atNewest(page);
    await expect(log(page).locator('article').last()).toContainText('You');
    await expect(bar(page)).toBeHidden();
  });
});

test.describe('appearance', () => {
  test('messages stand space-3 apart', async ({ page }) => {
    const gap = await log(page).evaluate(el => getComputedStyle(el).rowGap);
    expect(parseFloat(gap)).toBe(await px(log(page), '--armature-space-3'));
  });

  test('messages stand space-3 inside the log', async ({ page }) => {
    const space = await px(log(page), '--armature-space-3');
    const padding = await log(page).evaluate(el => { const c = getComputedStyle(el); return [c.paddingTop, c.paddingRight, c.paddingBottom, c.paddingLeft]; });
    expect(padding.map(parseFloat)).toEqual([space, space, space, space]);
  });

  test('the focus ring is drawn inside the log', async ({ page }) => {
    await page.locator('#example-chat-receive').focus();
    await page.keyboard.press('Shift+Tab');
    await expect(log(page)).toBeFocused();
    const ring = await log(page).evaluate(el => ({ offset: parseFloat(getComputedStyle(el).outlineOffset), width: parseFloat(getComputedStyle(el).outlineWidth), style: getComputedStyle(el).outlineStyle }));
    expect(ring.style).not.toBe('none');
    expect(ring.offset).toBe(-ring.width);
  });

  test('the log is at most 60% of the viewport height', async ({ page }) => {
    const height = (await log(page).boundingBox()).height;
    expect(height).toBeLessThanOrEqual(page.viewportSize().height * 0.6 + 1);
  });

  test.describe('the jump control', () => {
    test.beforeEach(async ({ page }) => {
      await scrollTo(page, 0);
      await expect(bar(page)).toBeVisible();
    });

    test('is centred in the log', async ({ page }) => {
      const [logBox, button] = [await log(page).boundingBox(), await jump(page).boundingBox()];
      expect(button.x + button.width / 2).toBeCloseTo(logBox.x + logBox.width / 2, 0);
    });

    test('stands space-3 above the log bottom', async ({ page }) => {
      const [logBox, button] = [await log(page).boundingBox(), await jump(page).boundingBox()];
      expect(logBox.y + logBox.height - (button.y + button.height)).toBeCloseTo(await px(log(page), '--armature-space-3'), 0);
    });

    test('is a secondary button', async ({ page }) => {
      await expect(jump(page)).toHaveClass(/armature-button-secondary/);
    });

    test('shows the down arrow', async ({ page }) => {
      await expect(jump(page).locator('.armature-icon path[d="M12 5v14"]')).toHaveCount(1);
    });

    test('casts the overlay shadow', async ({ page }) => {
      const shadow = await jump(page).evaluate(el => getComputedStyle(el).boxShadow);
      const expected = await log(page).evaluate(el => {
        const probe = document.createElement('div');
        probe.style.boxShadow = 'var(--armature-space-zero) var(--armature-space-1) var(--armature-space-3) var(--armature-shadow)';
        el.appendChild(probe);
        const value = getComputedStyle(probe).boxShadow;
        probe.remove();
        return value;
      });
      expect(shadow).toBe(expected);
    });
  });
});
