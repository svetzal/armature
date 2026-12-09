const { test, expect, connected, visitLive, tokenValue } = require('./helpers');

// The radio_group example: Delivery (Standard checked; Collect in store
// disabled) applies on change; Plan is the cards layout (Starter checked,
// Enterprise disabled); Reminders describes one option in the list layout;
// Contact has no choice yet and an error.
const delivery = page => page.getByRole('group', { name: 'Delivery' });
const radio = (page, name) => page.getByRole('radio', { name, exact: true });
const status = page => page.locator('#example-radio-form [role=status]');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=radio_group');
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
    await radio(page, 'A day before').focus();
    await page.keyboard.press('Tab');
    await expect(radio(page, 'Email')).toBeFocused();
    await page.reload();
    await connected(page);
    await page.locator('#catalogue-uses a').first().focus();
    await page.keyboard.press('Shift+Tab');
    await expect(radio(page, 'Post')).toBeFocused();
  });

  test('Space checks the focused radio', async ({ page }) => {
    await radio(page, 'A day before').focus();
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
  const muted = await tokenValue(page.locator('#example-delivery'), 'color', '--armature-muted');
  await expect(page.locator('label[for=example-delivery-2]')).toHaveCSS('color', muted);
  await expect(page.locator('label[for=example-delivery-1]')).not.toHaveCSS('color', muted);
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

test('a description describes its radio, beside the group hint', async ({ page }) => {
  await expect(radio(page, 'A day before')).toHaveAccessibleDescription('Sent at 9:00 the day before.');
  await expect(radio(page, 'An hour before')).toHaveAccessibleDescription('');
  await expect(radio(page, 'Team')).toHaveAccessibleDescription('Five sites, shared logins and phone support.');
});

test('a description sits under its label, aligned with it, in small muted words', async ({ page }) => {
  const label = await page.locator('label[for=example-reminder-0]').boundingBox();
  const description = page.locator('#example-reminder-0-description');
  const box = await description.boundingBox();
  const indent = await description.evaluate(el => parseFloat(getComputedStyle(el).paddingInlineStart));
  expect(Math.abs(box.x + indent - label.x)).toBeLessThanOrEqual(1);
  expect(box.y).toBeGreaterThanOrEqual(label.y + label.height - 1);
  const muted = await tokenValue(description, 'color', '--armature-muted');
  await expect(description).toHaveCSS('color', muted);
  const small = await tokenValue(description, 'font-size', '--armature-text-small');
  await expect(description).toHaveCSS('font-size', small);
});

test.describe('cards', () => {
  const plan = page => page.getByRole('group', { name: 'Plan' });
  const card = (page, index) => page.locator(`#example-plan .armature-radio-card`).nth(index);
  const planStatus = page => page.locator('#example-plan-form [role=status]');

  test('the arrow keys move, check and skip the disabled card', async ({ page }) => {
    await radio(page, 'Starter').focus();
    await page.keyboard.press('ArrowRight');
    await expect(radio(page, 'Team')).toBeChecked();
    await expect(planStatus(page)).toHaveText('Plan: team.');
    await page.keyboard.press('ArrowDown');
    await expect(radio(page, 'Starter')).toBeChecked();
    await expect(planStatus(page)).toHaveText('Plan: starter.');
    await expect(radio(page, 'Enterprise')).toBeDisabled();
  });

  test('a click anywhere on a card checks its radio', async ({ page }) => {
    const box = await card(page, 1).boundingBox();
    await page.mouse.click(box.x + box.width - 4, box.y + box.height - 4);
    await expect(radio(page, 'Team')).toBeChecked();
    await expect(planStatus(page)).toHaveText('Plan: team.');
  });

  test('a checked card is the selected surface in a selected-cue border', async ({ page }) => {
    const selected = await tokenValue(card(page, 0), 'background-color', '--armature-selected');
    const cue = await tokenValue(card(page, 0), 'border-top-color', '--armature-selected-cue');
    const paper = await tokenValue(card(page, 1), 'background-color', '--armature-paper');
    await expect(card(page, 0)).toHaveCSS('background-color', selected);
    await expect(card(page, 0)).toHaveCSS('border-top-color', cue);
    await expect(card(page, 1)).toHaveCSS('background-color', paper);
  });

  test('a card under the pointer is the hover surface', async ({ page }) => {
    const hover = await tokenValue(card(page, 1), 'background-color', '--armature-hover');
    await card(page, 1).hover();
    await expect(card(page, 1)).toHaveCSS('background-color', hover);
  });

  test('the focus ring is drawn around the focused card', async ({ page }) => {
    await radio(page, 'Starter').focus();
    await page.keyboard.press('Shift+Tab');
    await page.keyboard.press('Tab');
    await expect(radio(page, 'Starter')).toBeFocused();
    const focus = await tokenValue(card(page, 0), 'outline-color', '--armature-focus');
    await expect(card(page, 0)).toHaveCSS('outline-style', 'solid');
    await expect(card(page, 0)).toHaveCSS('outline-color', focus);
    await expect(radio(page, 'Starter')).toHaveCSS('outline-style', 'none');
  });

  test('a disabled card is the canvas with a dashed border', async ({ page }) => {
    const canvas = await tokenValue(card(page, 2), 'background-color', '--armature-canvas');
    await expect(card(page, 2)).toHaveCSS('background-color', canvas);
    await expect(card(page, 2)).toHaveCSS('border-top-style', 'dashed');
  });

  test('the cards share a row in equal columns, below the legend', async ({ page }) => {
    const legend = await plan(page).locator('legend').boundingBox();
    const boxes = await Promise.all([0, 1, 2].map(index => card(page, index).boundingBox()));
    for (const box of boxes) {
      expect(box.y).toBeGreaterThanOrEqual(legend.y + legend.height);
      expect(Math.abs(box.y - boxes[0].y)).toBeLessThanOrEqual(1);
      expect(Math.abs(box.width - boxes[0].width)).toBeLessThanOrEqual(1);
    }
  });

  test.describe('on a narrow screen', () => {
    test.use({ viewport: { width: 390, height: 844 } });

    test('the cards stack one per row', async ({ page }) => {
      const boxes = await Promise.all([0, 1, 2].map(index => card(page, index).boundingBox()));
      expect(boxes[1].y).toBeGreaterThanOrEqual(boxes[0].y + boxes[0].height);
      expect(boxes[2].y).toBeGreaterThanOrEqual(boxes[1].y + boxes[1].height);
      expect(Math.abs(boxes[1].x - boxes[0].x)).toBeLessThanOrEqual(1);
    });
  });
});
