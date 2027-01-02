const { test, expect, visitLive, tokenValue } = require('./helpers');

const group = page => page.getByRole('group', { name: 'Calendar view' });
const radio = (page, name) => group(page).getByRole('radio', { name });
const status = page => page.locator('#example-calendar-view-form [role=status]');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=segmented_control');
});

test('the current choice is the only Tab stop', async ({ page }) => {
  await radio(page, 'Week').focus();
  await page.keyboard.press('Shift+Tab');
  await page.keyboard.press('Tab');
  await expect(radio(page, 'Week')).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(group(page).locator(':focus')).toHaveCount(0);
});

for (const [key, from, to] of [
  ['ArrowRight', 'Month', 'Day'],
  ['ArrowLeft', 'Day', 'Month'],
  ['ArrowUp', 'Week', 'Day'],
  ['ArrowDown', 'Week', 'Month'],
]) {
  test(`${key} selects the adjacent calendar view`, async ({ page }) => {
    await radio(page, from).click();
    await expect(status(page)).toHaveText(`Showing one ${from.toLowerCase()}.`);
    await page.keyboard.press(key);
    await expect(status(page)).toHaveText(`Showing one ${to.toLowerCase()}.`);
    await expect(radio(page, to)).toBeChecked();
    await expect(radio(page, to)).toBeFocused();
  });
}

test('Space chooses the focused segment', async ({ page }) => {
  await radio(page, 'Month').press('Space');
  await expect(status(page)).toHaveText('Showing one month.');
});

test('the disabled group cannot change selection', async ({ page }) => {
  const disabled = page.getByRole('group', { name: 'Schedule format' });
  await expect(disabled.getByRole('radio', { name: 'List' })).toBeDisabled();
  await disabled.getByText('List', { exact: true }).click({ force: true });
  await expect(disabled.getByRole('radio', { name: 'Calendar' })).toBeChecked();
});

// The radio covers its segment, so anything it draws hides the words.
for (const [name, state] of [['Calendar', 'selected'], ['List', 'unselected']]) {
  test(`the radio of a disabled ${state} segment does not cover its words`, async ({ page }) => {
    const disabled = page.getByRole('group', { name: 'Schedule format' });
    await expect(disabled.getByRole('radio', { name })).toHaveCSS('background-color', 'rgba(0, 0, 0, 0)');
  });

  test(`the radio of a disabled ${state} segment draws no border`, async ({ page }) => {
    const disabled = page.getByRole('group', { name: 'Schedule format' });
    await expect(disabled.getByRole('radio', { name })).toHaveCSS('border-top-width', '0px');
  });
}

for (const scheme of ['light', 'dark']) {
  test(`selected segment uses the ${scheme} accent at 320px`, async ({ page }, info) => {
    await page.emulateMedia({ colorScheme: scheme });
    await page.setViewportSize({ width: 320, height: 740 });
    await radio(page, 'Week').press('ArrowLeft');
    await expect(status(page)).toHaveText('Showing one day.');
    const selected = group(page).locator('label:has(input:checked)');
    await expect(selected).toHaveCSS('background-color', await tokenValue(selected, 'background-color', '--armature-accent'));
    await expect(selected).toHaveCSS('outline-style', 'solid');
    const box = await group(page).boundingBox();
    expect(box.x + box.width).toBeLessThanOrEqual(320);
    await page.locator('#example-calendar-view-form').screenshot({ path: info.outputPath('choice.png') });
  });
}
