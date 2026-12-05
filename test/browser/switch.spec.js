const { test, expect } = require('./helpers');

// The field example's switch: "Email me updates" applies at once; "Locked
// setting" is on and disabled.
const toggle = page => page.getByRole('switch', { name: 'Email me updates' });
const locked = page => page.getByRole('switch', { name: 'Locked setting' });
const status = page => page.locator('#example-settings [role=status]');

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=field');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
});

async function track(locator) {
  return locator.evaluate(el => {
    const style = getComputedStyle(el);
    const box = el.getBoundingClientRect();
    return { width: box.width, height: box.height, background: style.backgroundColor, position: style.backgroundPositionX };
  });
}

async function tokenColour(page, token) {
  return page.evaluate(name => {
    const probe = document.createElement('span');
    probe.style.color = `var(${name})`;
    document.querySelector('#example-settings').appendChild(probe);
    const colour = getComputedStyle(probe).color;
    probe.remove();
    return colour;
  }, token);
}

test('a switch named by its label and described by its hint', async ({ page }) => {
  await expect(toggle(page)).toHaveAttribute('type', 'checkbox');
  await expect(toggle(page)).toHaveAccessibleDescription('Applies at once.');
  await expect(toggle(page)).not.toBeChecked();
});

test('Tab reaches the switch, and skips a disabled one', async ({ page }) => {
  await page.locator('#sample-form button[type=submit]').focus();
  await page.keyboard.press('Tab');
  await expect(toggle(page)).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(locked(page)).not.toBeFocused();
  await expect(toggle(page)).not.toBeFocused();
});

test('Space turns the switch on and off, and the setting applies at once', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(toggle(page)).toBeChecked();
  await expect(status(page)).toHaveText('Email updates are on.');
  await page.keyboard.press('Space');
  await expect(toggle(page)).not.toBeChecked();
  await expect(status(page)).toHaveText('Email updates are off.');
});

test('Enter does nothing', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Enter');
  await expect(toggle(page)).not.toBeChecked();
  await expect(status(page)).toHaveText('Email updates are off.');
});

test('a click on the label turns the switch on', async ({ page }) => {
  await page.getByText('Email me updates', { exact: true }).click();
  await expect(toggle(page)).toBeChecked();
  await expect(status(page)).toHaveText('Email updates are on.');
});

test('the label does not change with the state', async ({ page }) => {
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(page.getByRole('switch', { name: 'Email me updates' })).toBeChecked();
});

test('a track twice as wide as it is tall, the thumb moving from start to end', async ({ page }) => {
  const recessed = await tokenColour(page, '--armature-recessed');
  const accent = await tokenColour(page, '--armature-accent');
  const off = await track(toggle(page));
  expect(off.width).toBeCloseTo(off.height * 2, 0);
  expect(off.background).toBe(recessed);
  expect(off.position).toBe('0%');
  await toggle(page).focus();
  await page.keyboard.press('Space');
  await expect(status(page)).toHaveText('Email updates are on.');
  const on = await track(toggle(page));
  expect(on.background).toBe(accent);
  expect(on.position).toBe('100%');
});

test('the switch row meets the target size', async ({ page }) => {
  const row = await page.locator('#example-updates').locator('..').boundingBox();
  expect(row.height).toBeGreaterThanOrEqual(24);
});

test('a disabled switch is dashed and stays on', async ({ page }) => {
  await expect(locked(page)).toBeChecked();
  await expect(locked(page)).toBeDisabled();
  expect(await locked(page).evaluate(el => getComputedStyle(el).borderStyle)).toBe('dashed');
});
