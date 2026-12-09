const { test, expect, visitLive, tokenValue } = require('./helpers');

// The notice example shows titled notices in each tone, then a success, a
// warning and an error notice with no title.
const notice = (page, id) => page.locator(`#example-${id}`);
const icon = (page, id) => notice(page, id).locator('> .armature-icon');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=notice');
});

for (const [id, tone, words] of [
  ['untitled-success', 'success', 'Success'],
  ['untitled-warning', 'warning', 'Warning'],
  ['untitled-error', 'error', 'Error'],
]) {
  test.describe(`an untitled ${tone} notice`, () => {
    test('shows its tone icon', async ({ page }) => {
      await expect(icon(page, id)).toBeVisible();
    });

    test('draws the icon in the tone emphasis colour', async ({ page }) => {
      const colour = await icon(page, id).evaluate(el => getComputedStyle(el).color);
      expect(colour).toBe(await tokenValue(notice(page, id), 'color', `--armature-${tone}-emphasis`));
    });

    test('reads its tone in words before its content', async ({ page }) => {
      const tree = await notice(page, id).ariaSnapshot();
      expect(tree.indexOf(words)).toBeGreaterThanOrEqual(0);
      expect(tree.indexOf(words)).toBeLessThan(tree.indexOf('.'));
    });

    test('keeps the tone words out of sight', async ({ page }) => {
      const box = await notice(page, id).locator('.armature-sr-only').boundingBox();
      expect(box.width * box.height).toBeLessThanOrEqual(1);
    });
  });
}

test('the icon is centred on the first line of words', async ({ page }) => {
  const offset = await notice(page, 'untitled-warning').evaluate(element => {
    const glyph = element.querySelector(':scope > .armature-icon svg').getBoundingClientRect();
    const words = element.querySelector('.armature-notice-body > div');
    const range = document.createRange();
    range.selectNodeContents(words);
    const line = range.getClientRects()[0];
    return Math.abs((glyph.top + glyph.bottom) / 2 - (line.top + line.bottom) / 2);
  });
  expect(offset).toBeLessThanOrEqual(1);
});

test('a reported result announces its tone words', async ({ page }) => {
  await expect(notice(page, 'result')).toHaveAttribute('role', 'status');
  await expect(notice(page, 'result')).toContainText('Success');
});

test('a neutral notice has no icon', async ({ page }) => {
  await expect(icon(page, 'static')).toHaveCount(0);
});
