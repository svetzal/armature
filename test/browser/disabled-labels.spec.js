const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract: a disabled checkbox, switch or radio mutes its label the
// same way, and an enabled one keeps the ink colour.

const labelFor = (page, id) => page.locator(`label[for="${id}"]`);

for (const scheme of ['light', 'dark']) {
  test.describe(`${scheme} scheme`, () => {
    test.beforeEach(async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme });
    });

    for (const { control, disabled, enabled } of [
      { control: 'checkbox', disabled: 'label[for="example-checkbox-disabled"]', enabled: '#sample-form .armature-check .armature-label' },
      { control: 'switch', disabled: 'label[for="example-switch-disabled"]', enabled: 'label[for="example-updates"]' },
    ]) {
      test(`a disabled ${control} label is muted`, async ({ page }) => {
        await visitLive(page, '/ui?node=field');
        const muted = await tokenValue(page.locator('[data-phx-main]'), 'color', '--armature-muted');
        const ink = await tokenValue(page.locator('[data-phx-main]'), 'color', '--armature-ink');
        expect(muted).not.toBe(ink);
        await expect(page.locator(disabled)).toHaveCSS('color', muted);
      });

      test(`an enabled ${control} label is ink`, async ({ page }) => {
        await visitLive(page, '/ui?node=field');
        const muted = await tokenValue(page.locator('[data-phx-main]'), 'color', '--armature-muted');
        const ink = await tokenValue(page.locator('[data-phx-main]'), 'color', '--armature-ink');
        expect(ink).not.toBe(muted);
        await expect(page.locator(enabled).first()).toHaveCSS('color', ink);
      });
    }

    test('a disabled radio label is muted the same way', async ({ page }) => {
      await visitLive(page, '/ui?node=radio_group');
      const muted = await tokenValue(page.locator('[data-phx-main]'), 'color', '--armature-muted');
      const ink = await tokenValue(page.locator('[data-phx-main]'), 'color', '--armature-ink');
      const disabled = page.getByRole('radio', { name: 'Collect in store' });
      await expect(disabled).toBeDisabled();
      const id = await disabled.getAttribute('id');
      await expect(labelFor(page, id)).toHaveCSS('color', muted);
      const enabledId = await page.getByRole('radio', { name: 'Standard' }).getAttribute('id');
      await expect(labelFor(page, enabledId)).toHaveCSS('color', ink);
    });
  });
}
