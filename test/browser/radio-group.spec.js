const { test, expect, visitLive, tokenValue } = require('./helpers');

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

test('a group is named by its legend', async ({ page }) => {
  await expect(delivery(page).getByRole('radio')).toHaveCount(4);
});

test('a group is described by its hint', async ({ page }) => {
  await expect(delivery(page)).toHaveAccessibleDescription('Express arrives the next working day.');
});

test('the radio holding the value the application gives is checked', async ({ page }) => {
  await expect(radio(page, 'Standard')).toBeChecked();
});

test('Tab lands on the checked radio', async ({ page }) => {
  await radio(page, 'Standard').focus();
  await page.keyboard.press('Shift+Tab');
  await page.keyboard.press('Tab');
  await expect(radio(page, 'Standard')).toBeFocused();
  await page.keyboard.press('ArrowDown');
  await expect(status(page)).toHaveText('Delivery: express.');
  await page.keyboard.press('Shift+Tab');
  await page.keyboard.press('Tab');
  await expect(radio(page, 'Express')).toBeFocused();
});

test('one Tab leaves the group', async ({ page }) => {
  await radio(page, 'Standard').focus();
  await expect(delivery(page).locator(':focus')).toHaveCount(1);
  await page.keyboard.press('Tab');
  await expect(delivery(page).locator(':focus')).toHaveCount(0);
});

for (const { name, key, way, from, to } of [
  { name: 'Down', key: 'ArrowDown', way: 'next', from: 'Standard', to: 'Express' },
  { name: 'Right', key: 'ArrowRight', way: 'next', from: 'Standard', to: 'Express' },
  { name: 'Up', key: 'ArrowUp', way: 'previous', from: 'Overnight', to: 'Express' },
  { name: 'Left', key: 'ArrowLeft', way: 'previous', from: 'Express', to: 'Standard' },
]) {
  test.describe(name, () => {
    test.beforeEach(async ({ page }) => {
      await radio(page, from).click();
      await expect(status(page)).toHaveText(`Delivery: ${from.toLowerCase()}.`);
      await expect(radio(page, from)).toBeFocused();
      await page.keyboard.press(key);
    });

    test(`moves to the ${way} radio`, async ({ page }) => {
      await expect(radio(page, to)).toBeFocused();
    });

    test(`checks the ${way} radio`, async ({ page }) => {
      await expect(radio(page, to)).toBeChecked();
    });
  });
}

test('the server receives the radio an arrow key checks', async ({ page }) => {
  await radio(page, 'Standard').focus();
  await page.keyboard.press('ArrowDown');
  await expect(status(page)).toHaveText('Delivery: express.');
  await page.keyboard.press('ArrowUp');
  await expect(status(page)).toHaveText('Delivery: standard.');
});

test('a disabled radio is skipped', async ({ page }) => {
  await radio(page, 'Express').focus();
  await page.keyboard.press('ArrowDown');
  await expect(radio(page, 'Overnight')).toBeFocused();
  await expect(radio(page, 'Collect in store')).toBeDisabled();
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
  test('Tab lands on the first radio', async ({ page }) => {
    await radio(page, 'A day before').focus();
    await page.keyboard.press('Tab');
    await expect(radio(page, 'Email')).toBeFocused();
  });

  test('Shift+Tab lands on the last radio', async ({ page }) => {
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

test('each radio row meets the target size', async ({ page }) => {
  const rows = delivery(page).locator('.armature-check');
  for (let index = 0; index < 4; index += 1) {
    const row = await rows.nth(index).boundingBox();
    expect(row.height).toBeGreaterThanOrEqual(24);
  }
});

test('each radio row sits below the legend', async ({ page }) => {
  const legend = await delivery(page).locator('legend').boundingBox();
  const rows = delivery(page).locator('.armature-check');
  for (let index = 0; index < 4; index += 1) {
    const row = await rows.nth(index).boundingBox();
    expect(row.y).toBeGreaterThanOrEqual(legend.y + legend.height);
  }
});

test('a description describes only its own radio', async ({ page }) => {
  await expect(radio(page, 'A day before')).toHaveAccessibleDescription('Sent at 9:00 the day before.');
  await expect(radio(page, 'An hour before')).toHaveAccessibleDescription('');
  await expect(radio(page, 'Team')).toHaveAccessibleDescription('Five sites, shared logins and phone support.');
});

test.describe('a description', () => {
  const description = page => page.locator('#example-reminder-0-description');
  const label = page => page.locator('label[for=example-reminder-0]');

  test('lines up with its label', async ({ page }) => {
    const box = await description(page).boundingBox();
    const indent = await description(page).evaluate(el => parseFloat(getComputedStyle(el).paddingInlineStart));
    expect(Math.abs(box.x + indent - (await label(page).boundingBox()).x)).toBeLessThanOrEqual(1);
  });

  test('sits under its label', async ({ page }) => {
    const above = await label(page).boundingBox();
    const box = await description(page).boundingBox();
    expect(box.y).toBeGreaterThanOrEqual(above.y + above.height - 1);
  });

  test('is muted', async ({ page }) => {
    const muted = await tokenValue(description(page), 'color', '--armature-muted');
    await expect(description(page)).toHaveCSS('color', muted);
  });

  test('is small', async ({ page }) => {
    const small = await tokenValue(description(page), 'font-size', '--armature-text-small');
    await expect(description(page)).toHaveCSS('font-size', small);
  });
});

test.describe('cards', () => {
  const plan = page => page.getByRole('group', { name: 'Plan' });
  const card = (page, index) => page.locator(`#example-plan .armature-radio-card`).nth(index);
  const cardBoxes = page => Promise.all([0, 1, 2].map(index => card(page, index).boundingBox()));
  const planStatus = page => page.locator('#example-plan-form [role=status]');

  test('an arrow key checks the next card', async ({ page }) => {
    await radio(page, 'Starter').focus();
    await page.keyboard.press('ArrowRight');
    await expect(radio(page, 'Team')).toBeChecked();
  });

  test('the arrow keys skip the disabled card', async ({ page }) => {
    await expect(radio(page, 'Enterprise')).toBeDisabled();
    await radio(page, 'Starter').focus();
    await page.keyboard.press('ArrowRight');
    await expect(planStatus(page)).toHaveText('Plan: team.');
    await page.keyboard.press('ArrowDown');
    await expect(radio(page, 'Starter')).toBeChecked();
  });

  test('the server receives the card an arrow key checks', async ({ page }) => {
    await radio(page, 'Starter').focus();
    await page.keyboard.press('ArrowRight');
    await expect(planStatus(page)).toHaveText('Plan: team.');
    await page.keyboard.press('ArrowDown');
    await expect(planStatus(page)).toHaveText('Plan: starter.');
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

  test('the cards sit below the legend', async ({ page }) => {
    const legend = await plan(page).locator('legend').boundingBox();
    for (const box of await cardBoxes(page)) {
      expect(box.y).toBeGreaterThanOrEqual(legend.y + legend.height);
    }
  });

  test('the cards share a row', async ({ page }) => {
    const boxes = await cardBoxes(page);
    for (const box of boxes) {
      expect(Math.abs(box.y - boxes[0].y)).toBeLessThanOrEqual(1);
    }
  });

  test('the cards are equal in width', async ({ page }) => {
    const boxes = await cardBoxes(page);
    for (const box of boxes) {
      expect(Math.abs(box.width - boxes[0].width)).toBeLessThanOrEqual(1);
    }
  });

  test.describe('on a narrow screen', () => {
    test.use({ viewport: { width: 390, height: 844 } });

    test('the cards stack one per row', async ({ page }) => {
      const boxes = await cardBoxes(page);
      expect(boxes[1].y).toBeGreaterThanOrEqual(boxes[0].y + boxes[0].height);
      expect(boxes[2].y).toBeGreaterThanOrEqual(boxes[1].y + boxes[1].height);
      expect(Math.abs(boxes[1].x - boxes[0].x)).toBeLessThanOrEqual(1);
    });
  });
});
