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
  test('a focusable log named by its label, holding the messages as articles', async ({ page }) => {
    const named = page.getByRole('log', { name: 'Messages with Ada Lovelace' });
    await expect(named).toBeVisible();
    await expect(named).toHaveAttribute('tabindex', '0');
    await expect(named.getByRole('article')).toHaveCount(12);
  });

  test('the jump control is a button outside the log, and is not announced', async ({ page }) => {
    expect(await log(page).evaluate((el, jump) => el.contains(jump), await jump(page).elementHandle())).toBe(false);
    await expect(jump(page)).toHaveRole('button');
    expect(await jump(page).evaluate(el => !!el.closest('[aria-live], [role=status], [role=log], [role=alert]'))).toBe(false);
  });

  test('an empty log says Nothing has been said yet, in muted words, inside the log', async ({ page }) => {
    const empty = page.locator('#example-quiet-empty');
    await expect(empty).toHaveText('Nothing has been said yet.');
    await expect(page.getByRole('log', { name: 'Quiet' })).toContainText('Nothing has been said yet.');
    expect(await empty.evaluate(el => getComputedStyle(el).color)).toBe(await tokenValue(page.locator('#example-quiet'), 'color', '--armature-muted'));
    await expect(page.locator('#example-conversation-empty')).toBeHidden();
  });
});

test.describe('Tab', () => {
  test('the log is one Tab stop; the jump control follows it when it shows', async ({ page }) => {
    await log(page).focus();
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-chat-receive')).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(log(page)).toBeFocused();
    await scrollTo(page, 0);
    await expect(bar(page)).toBeVisible();
    await page.keyboard.press('Tab');
    await expect(jump(page)).toBeFocused();
  });
});

test.describe('keys on the log', () => {
  test('Home and End go to the oldest and the newest message', async ({ page }) => {
    await log(page).focus();
    await page.keyboard.press('Home');
    await expect.poll(async () => (await place(page)).top).toBe(0);
    await page.keyboard.press('End');
    await atNewest(page);
  });

  test('Page Up, Page Down, Space and Shift+Space scroll by a page; Up and Down by a line', async ({ page }) => {
    await log(page).focus();
    const start = await place(page);
    const afterPageUp = await pressAndSettle(page, 'PageUp');
    expect(start.top - afterPageUp.top).toBeGreaterThan(start.page / 2);
    const afterPageDown = await pressAndSettle(page, 'PageDown');
    expect(afterPageDown.top - afterPageUp.top).toBeGreaterThan(start.page / 2);
    const afterShiftSpace = await pressAndSettle(page, 'Shift+Space');
    expect(afterShiftSpace.top).toBeLessThan(start.top - start.page / 2);
    const afterSpace = await pressAndSettle(page, 'Space');
    expect(afterSpace.top - afterShiftSpace.top).toBeGreaterThan(start.page / 2);
    const afterUp = await pressAndSettle(page, 'ArrowUp');
    expect(afterSpace.top - afterUp.top).toBeGreaterThan(0);
    expect(afterSpace.top - afterUp.top).toBeLessThan(start.page / 2);
    expect((await pressAndSettle(page, 'ArrowDown')).top).toBe(afterSpace.top);
  });
});

test.describe('following the newest', () => {
  test('the conversation opens at the newest message', async ({ page }) => {
    await atNewest(page);
    await expect(bar(page)).toBeHidden();
  });

  test('at the newest, a new message stays in view', async ({ page }) => {
    await receive(page);
    await atNewest(page);
    const [logBox, last] = [await log(page).boundingBox(), await log(page).locator('article').last().boundingBox()];
    expect(last.y + last.height).toBeLessThanOrEqual(logBox.y + logBox.height);
    expect(last.y).toBeGreaterThanOrEqual(logBox.y);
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

  test('scrolled back, a new message leaves the view where it is and the jump control counts it', async ({ page }) => {
    await scrollTo(page, 0);
    await expect(jump(page)).toHaveText('Jump to newest');
    await receive(page);
    expect((await place(page)).top).toBe(0);
    await expect(jump(page)).toHaveText('1 new message');
    await receive(page);
    expect((await place(page)).top).toBe(0);
    await expect(jump(page)).toHaveText('2 new messages');
  });

  test('the jump control goes to the newest, hides, and moves focus to the log', async ({ page }) => {
    await scrollTo(page, 0);
    await receive(page, 2);
    await expect(bar(page)).toBeVisible();
    await jump(page).focus();
    await page.keyboard.press('Enter');
    await atNewest(page);
    await expect(bar(page)).toBeHidden();
    await expect(log(page)).toBeFocused();
    await receive(page);
    await atNewest(page);
  });

  test('Space and a click on the jump control do the same', async ({ page }) => {
    await scrollTo(page, 0);
    await expect(bar(page)).toBeVisible();
    await jump(page).focus();
    await page.keyboard.press('Space');
    await atNewest(page);
    await expect(log(page)).toBeFocused();
    await scrollTo(page, 0);
    await expect(bar(page)).toBeVisible();
    await jump(page).click();
    await atNewest(page);
    await expect(bar(page)).toBeHidden();
  });

  test('scrolling back to the newest hides the jump control and resets its count', async ({ page }) => {
    await scrollTo(page, 0);
    await receive(page);
    await expect(jump(page)).toHaveText('1 new message');
    await log(page).focus();
    await page.keyboard.press('End');
    await expect(bar(page)).toBeHidden();
    await scrollTo(page, 0);
    await expect(jump(page)).toHaveText('Jump to newest');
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
  test('messages in one column, space-3 apart and space-3 inside the log, with the focus ring inside', async ({ page }) => {
    const scope = log(page);
    const space = await px(scope, '--armature-space-3');
    const s = await scope.evaluate(el => { const c = getComputedStyle(el); return { gap: c.rowGap, padding: [c.paddingTop, c.paddingRight, c.paddingBottom, c.paddingLeft] }; });
    expect(parseFloat(s.gap)).toBe(space);
    expect(s.padding.map(parseFloat)).toEqual([space, space, space, space]);
    await page.locator('#example-chat-receive').focus();
    await page.keyboard.press('Shift+Tab');
    await expect(log(page)).toBeFocused();
    const ring = await scope.evaluate(el => ({ offset: parseFloat(getComputedStyle(el).outlineOffset), width: parseFloat(getComputedStyle(el).outlineWidth), style: getComputedStyle(el).outlineStyle }));
    expect(ring.style).not.toBe('none');
    expect(ring.offset).toBe(-ring.width);
  });

  test('the log is at most 60% of the viewport height', async ({ page }) => {
    const height = (await log(page).boundingBox()).height;
    expect(height).toBeLessThanOrEqual(page.viewportSize().height * 0.6 + 1);
  });

  test('the jump control: a secondary button with the down arrow, centred space-3 above the log bottom, with the overlay shadow', async ({ page }) => {
    await scrollTo(page, 0);
    await expect(bar(page)).toBeVisible();
    const [logBox, button] = [await log(page).boundingBox(), await jump(page).boundingBox()];
    expect(button.x + button.width / 2).toBeCloseTo(logBox.x + logBox.width / 2, 0);
    expect(logBox.y + logBox.height - (button.y + button.height)).toBeCloseTo(await px(log(page), '--armature-space-3'), 0);
    await expect(jump(page)).toHaveClass(/armature-button-secondary/);
    await expect(jump(page).locator('.armature-icon path[d="M12 5v14"]')).toHaveCount(1);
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
