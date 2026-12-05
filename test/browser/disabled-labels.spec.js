const { test, expect } = require('./helpers');

// The UX contract: a disabled checkbox, switch or radio mutes its label the
// same way, and an enabled one keeps the ink colour.
async function tokenColour(page, token) {
  return page.evaluate(name => {
    const probe = document.createElement('span');
    probe.style.color = `var(${name})`;
    document.querySelector('[data-phx-main]').appendChild(probe);
    const colour = getComputedStyle(probe).color;
    probe.remove();
    return colour;
  }, token);
}

const labelFor = (page, id) => page.locator(`label[for="${id}"]`);

for (const scheme of ['light', 'dark']) {
  test.describe(`${scheme} scheme`, () => {
    test.beforeEach(async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme });
    });

    test('disabled checkbox and switch labels are muted; enabled ones are ink', async ({ page }) => {
      await page.goto('/ui?node=field');
      await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
      const muted = await tokenColour(page, '--armature-muted');
      const ink = await tokenColour(page, '--armature-ink');
      expect(muted).not.toBe(ink);
      await expect(labelFor(page, 'example-checkbox-disabled')).toHaveCSS('color', muted);
      await expect(labelFor(page, 'example-switch-disabled')).toHaveCSS('color', muted);
      await expect(labelFor(page, 'example-updates')).toHaveCSS('color', ink);
      await expect(page.locator('#sample-form .armature-check .armature-label').first()).toHaveCSS('color', ink);
    });

    test('a disabled radio label is muted the same way', async ({ page }) => {
      await page.goto('/ui?node=radio_group');
      await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
      const muted = await tokenColour(page, '--armature-muted');
      const ink = await tokenColour(page, '--armature-ink');
      const disabled = page.getByRole('radio', { name: 'Collect in store' });
      await expect(disabled).toBeDisabled();
      const id = await disabled.getAttribute('id');
      await expect(labelFor(page, id)).toHaveCSS('color', muted);
      const enabledId = await page.getByRole('radio', { name: 'Standard' }).getAttribute('id');
      await expect(labelFor(page, enabledId)).toHaveCSS('color', ink);
    });
  });
}
