const { test, expect, visitLive, tokenValue } = require('./helpers');

// The contract: placeholder text is muted, in light and in dark.
const controls = [
  ['label', '#example-labelled-hidden', 'an input'],
  ['textarea', '#example-textarea-empty', 'a textarea'],
];

for (const scheme of ['light', 'dark']) {
  for (const [node, selector, label] of controls) {
    test(`${label}'s placeholder is muted in ${scheme}`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme });
      await visitLive(page, `/ui?node=${node}`);
      const control = page.locator(selector);
      // A control holds no children, so the tokens resolve in its parent.
      const scope = control.locator('..');
      const muted = await tokenValue(scope, 'color', '--armature-muted');
      const ink = await tokenValue(scope, 'color', '--armature-ink');
      expect(muted).not.toBe(ink);
      const placeholder = await control.evaluate(el => getComputedStyle(el, '::placeholder').color);
      expect(placeholder).toBe(muted);
    });
  }
}

test('the muted colour of a placeholder differs between schemes', async ({ page }) => {
  const colours = {};
  for (const scheme of ['light', 'dark']) {
    await page.emulateMedia({ colorScheme: scheme });
    await visitLive(page, '/ui?node=label');
    colours[scheme] = await page.locator('#example-labelled-hidden').evaluate(el => getComputedStyle(el, '::placeholder').color);
  }
  expect(colours.light).not.toBe(colours.dark);
});
