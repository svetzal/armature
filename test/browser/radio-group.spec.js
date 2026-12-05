const { test, expect } = require('./helpers');

// The radio_group example: Delivery (Standard checked; Collect in store
// disabled) applies on change; Contact has no choice yet and an error.
const delivery = page => page.getByRole('group', { name: 'Delivery' });
const radio = (page, name) => page.getByRole('radio', { name, exact: true });
const status = page => page.locator('#example-radio-form [role=status]');

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=radio_group');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
});

test('a group named by its legend and described by its hint', async ({ page }) => {
  await expect(delivery(page)).toHaveAccessibleDescription('Express arrives the next working day.');
  await expect(delivery(page).getByRole('radio')).toHaveCount(4);
  await expect(radio(page, 'Standard')).toBeChecked();
});

test('Tab lands on the checked radio and leaves the group in one stop', async ({ page }) => {
  await radio(page, 'Standard').focus();
  await page.keyboard.press('Shift+Tab');
  await page.keyboard.press('Tab');
  await expect(radio(page, 'Standard')).toBeFocused();
  await page.keyboard.press('ArrowDown');
  await expect(status(page)).toHaveText('Delivery: express.');
  await page.keyboard.press('Shift+Tab');
  await page.keyboard.press('Tab');
  await expect(radio(page, 'Express')).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(delivery(page).locator(':focus')).toHaveCount(0);
});

test('Down and Right move to the next radio and check it', async ({ page }) => {
  await radio(page, 'Standard').focus();
  await page.keyboard.press('ArrowDown');
  await expect(radio(page, 'Express')).toBeFocused();
  await expect(radio(page, 'Express')).toBeChecked();
  await expect(status(page)).toHaveText('Delivery: express.');
  await page.keyboard.press('ArrowRight');
  await expect(radio(page, 'Overnight')).toBeChecked();
});

test('a disabled radio is skipped', async ({ page }) => {
  await radio(page, 'Express').focus();
  await page.keyboard.press('ArrowDown');
  await expect(radio(page, 'Overnight')).toBeFocused();
  await expect(radio(page, 'Collect in store')).toBeDisabled();
});

test('Up and Left move to the previous radio and check it', async ({ page }) => {
  await radio(page, 'Overnight').click();
  await expect(status(page)).toHaveText('Delivery: overnight.');
  await page.keyboard.press('ArrowUp');
  await expect(radio(page, 'Express')).toBeChecked();
  await page.keyboard.press('ArrowLeft');
  await expect(radio(page, 'Standard')).toBeChecked();
  await expect(status(page)).toHaveText('Delivery: standard.');
});

test('the arrow keys wrap', async ({ page }) => {
  await radio(page, 'Standard').focus();
  await page.keyboard.press('ArrowUp');
  await expect(radio(page, 'Overnight')).toBeChecked();
  await page.keyboard.press('ArrowDown');
  await expect(radio(page, 'Standard')).toBeChecked();
});

test('a click on a label checks its radio', async ({ page }) => {
  await page.getByText('Express', { exact: true }).click();
  await expect(radio(page, 'Express')).toBeChecked();
  await expect(status(page)).toHaveText('Delivery: express.');
});

test.describe('with none checked', () => {
  test('Tab lands on the first radio and Shift+Tab on the last', async ({ page }) => {
    await radio(page, 'Overnight').focus();
    await page.keyboard.press('Tab');
    await expect(radio(page, 'Email')).toBeFocused();
    await page.reload();
    await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
    await page.locator('#catalogue-uses a').first().focus();
    await page.keyboard.press('Shift+Tab');
    await expect(radio(page, 'Post')).toBeFocused();
  });

  test('Space checks the focused radio', async ({ page }) => {
    await radio(page, 'Overnight').focus();
    await page.keyboard.press('Tab');
    await page.keyboard.press('Space');
    await expect(radio(page, 'Email')).toBeChecked();
  });

  test('every radio is invalid while the group shows an error', async ({ page }) => {
    const contact = page.getByRole('group', { name: 'Contact' });
    await expect(contact).toHaveAccessibleDescription('Choose how to contact you.');
    for (const name of ['Email', 'Phone', 'Post']) {
      await expect(radio(page, name)).toHaveAttribute('aria-invalid', 'true');
    }
  });
});

test("a disabled radio's label is muted", async ({ page }) => {
  const colours = await page.evaluate(() => {
    const probe = document.createElement('span');
    probe.style.color = 'var(--armature-muted)';
    document.querySelector('#example-delivery').appendChild(probe);
    const muted = getComputedStyle(probe).color;
    probe.remove();
    const label = id => getComputedStyle(document.querySelector(`label[for=${id}]`)).color;
    return { muted, disabled: label('example-delivery-2'), enabled: label('example-delivery-1') };
  });
  expect(colours.disabled).toBe(colours.muted);
  expect(colours.enabled).not.toBe(colours.muted);
});

test('each radio row meets the target size, below the legend', async ({ page }) => {
  const legend = await delivery(page).locator('legend').boundingBox();
  const rows = delivery(page).locator('.armature-check');
  for (let index = 0; index < 4; index += 1) {
    const row = await rows.nth(index).boundingBox();
    expect(row.height).toBeGreaterThanOrEqual(24);
    expect(row.y).toBeGreaterThanOrEqual(legend.y + legend.height);
  }
});
