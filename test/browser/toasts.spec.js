const { test, expect, connected, visitLive, tokenValue } = require('./helpers');

// The toast_group example: one button per flash kind. The clock is simulated
// and paused, so only runFor advances the 8-second timer.
const toast = (page, kind) => page.locator(`#example-toasts-${kind}`);
const show = (page, kind) => page.locator(`#example-toast-${kind}`);
const dismiss = (page, kind) => page.locator(`#example-toasts-${kind}-dismiss`);

const start = new Date('2026-01-01T09:00:00Z');

test.beforeEach(async ({ page }) => {
  await page.clock.install({ time: start });
  await visitLive(page, '/ui?node=toast_group');
  await page.clock.pauseAt(new Date(start.getTime() + 60000));
});

test.describe('arriving', () => {
  test('an info toast is announced politely', async ({ page }) => {
    await show(page, 'info').focus();
    await page.keyboard.press('Enter');
    await expect(page.locator('#example-toasts-statuses[role=status]')).toContainText('open in another tab');
  });

  test('an info toast leaves focus alone', async ({ page }) => {
    await show(page, 'info').focus();
    await page.keyboard.press('Enter');
    await expect(toast(page, 'info')).toBeVisible();
    await expect(show(page, 'info')).toBeFocused();
  });

  test('an error toast is announced assertively', async ({ page }) => {
    await show(page, 'error').focus();
    await page.keyboard.press('Enter');
    await expect(page.locator('#example-toasts-alerts[role=alert]')).toContainText('Could not save');
  });

  test('an error toast leaves focus alone', async ({ page }) => {
    await show(page, 'error').focus();
    await page.keyboard.press('Enter');
    await expect(toast(page, 'error')).toBeVisible();
    await expect(show(page, 'error')).toBeFocused();
  });

  test('the kinds stack by severity with error at the top', async ({ page }) => {
    for (const kind of ['info', 'success', 'warning', 'error']) await show(page, kind).click();
    const tops = {};
    for (const kind of ['error', 'warning', 'success', 'info']) {
      await expect(toast(page, kind)).toBeVisible();
      tops[kind] = (await toast(page, kind).boundingBox()).y;
    }
    expect(tops.error).toBeLessThan(tops.warning);
    expect(tops.warning).toBeLessThan(tops.success);
    expect(tops.success).toBeLessThan(tops.info);
  });

  test('the stack sits at the top inline-end corner', async ({ page }) => {
    await show(page, 'info').click();
    const box = await toast(page, 'info').boundingBox();
    const width = page.viewportSize().width;
    expect(box.y).toBeLessThan(60);
    expect(box.x + box.width).toBeGreaterThan(width - 60);
  });
});

test.describe('dismissing', () => {
  test('Tab reaches the dismiss button', async ({ page }) => {
    await show(page, 'error').focus();
    await page.keyboard.press('Enter');
    await expect(toast(page, 'error')).toBeVisible();
    await page.keyboard.press('Tab');
    await expect(dismiss(page, 'error')).toBeFocused();
  });

  test('Enter on the dismiss button dismisses the toast', async ({ page }) => {
    await show(page, 'error').click();
    await dismiss(page, 'error').focus();
    await page.keyboard.press('Enter');
    await expect(toast(page, 'error')).toHaveCount(0);
  });

  test('Space on the dismiss button dismisses the toast', async ({ page }) => {
    await show(page, 'error').click();
    await dismiss(page, 'error').focus();
    await page.keyboard.press('Space');
    await expect(toast(page, 'error')).toHaveCount(0);
  });

  test('dismissing from the keyboard returns focus to where it was', async ({ page }) => {
    await show(page, 'error').focus();
    await page.keyboard.press('Enter');
    await expect(toast(page, 'error')).toBeVisible();
    await page.keyboard.press('Tab');
    await expect(dismiss(page, 'error')).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(show(page, 'error')).toBeFocused();
  });
});

test.describe('timing', () => {
  test('an info toast leaves by itself after 8 seconds', async ({ page }) => {
    await show(page, 'info').click();
    await expect(toast(page, 'info')).toBeVisible();
    await page.clock.runFor(7900);
    await expect(toast(page, 'info')).toBeVisible();
    await page.clock.runFor(200);
    await expect(toast(page, 'info')).toHaveCount(0);
  });

  test('an error toast stays until dismissed', async ({ page }) => {
    await show(page, 'error').click();
    await expect(toast(page, 'error')).toBeVisible();
    await page.clock.runFor(60000);
    await expect(toast(page, 'error')).toBeVisible();
  });

  test('the timer pauses while the pointer is over the toast', async ({ page }) => {
    await show(page, 'success').click();
    await expect(toast(page, 'success')).toBeVisible();
    await page.clock.runFor(3000);
    await toast(page, 'success').hover();
    await page.clock.runFor(20000);
    await expect(toast(page, 'success')).toBeVisible();
    await page.mouse.move(5, 400);
    await page.clock.runFor(4900);
    await expect(toast(page, 'success')).toBeVisible();
    await page.clock.runFor(200);
    await expect(toast(page, 'success')).toHaveCount(0);
  });

  test('the timer pauses while focus is in the toast', async ({ page }) => {
    await show(page, 'warning').click();
    await dismiss(page, 'warning').focus();
    await page.clock.runFor(20000);
    await expect(toast(page, 'warning')).toBeVisible();
    await show(page, 'info').focus();
    await page.clock.runFor(8100);
    await expect(toast(page, 'warning')).toHaveCount(0);
  });

  test('a new message of a kind restarts its timer', async ({ page }) => {
    await show(page, 'info').click();
    await expect(toast(page, 'info')).toContainText('(1)');
    await page.clock.runFor(6000);
    await show(page, 'info').click();
    await expect(toast(page, 'info')).toContainText('(2)');
    await page.clock.runFor(6000);
    await expect(toast(page, 'info')).toBeVisible();
    await page.clock.runFor(2100);
    await expect(toast(page, 'info')).toHaveCount(0);
  });
});

test('a toast has a paper surface in both themes', async ({ page }) => {
  await show(page, 'info').click();
  for (const theme of ['light', 'dark']) {
    await page.evaluate(t => document.querySelector(`#catalogue-theme-${t}`).click(), theme);
    await expect(page.locator(`[data-armature-theme="${theme}"]`)).toBeAttached();
    const paper = await tokenValue(toast(page, 'info'), 'color', '--armature-paper');
    await expect(toast(page, 'info')).toHaveCSS('background-color', paper);
  }
});

test('a connection toast shows while the server is unreachable', async ({ page }) => {
  let blocked = false;
  const sockets = [];
  await page.routeWebSocket(/\/live\/websocket/, ws => {
    if (blocked) {
      ws.close();
    } else {
      ws.connectToServer();
      sockets.push(ws);
    }
  });
  await visitLive(page, '/ui?node=toast_group');
  await expect(page.locator('#example-toasts-connection')).toBeHidden();

  blocked = true;
  for (const ws of sockets) await ws.close();
  await page.clock.runFor(30000);
  await expect(page.locator('#example-toasts-alerts #example-toasts-connection')).toBeVisible();
  await expect(page.locator('#example-toasts-connection')).toContainText('Reconnecting…');

  blocked = false;
  await page.clock.runFor(30000);
  await connected(page);
  await expect(page.locator('#example-toasts-connection')).toBeHidden();
});
