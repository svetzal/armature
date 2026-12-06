const { test, expect, tokenValue } = require('./helpers');

// Only Barlow 400 and 600 ship, so a heading left at the browser's bold (700)
// is synthesised. Every component heading uses --armature-weight-emphasis.
const headings = {
  panel: '.armature-panel h2',
  page_heading: '.armature-page-heading h1',
  // The record_header example renders in a preview-width frame.
  record_header: ['iframe', '.armature-record-header h2'],
  inspector: '.armature-inspector h2',
  confirm_dialog: '.armature-dialog-title',
};

for (const [node, selector] of Object.entries(headings)) {
  test(`the ${node} heading uses the emphasis weight`, async ({ page }) => {
    await page.goto(`/ui?node=${node}`);
    const heading = Array.isArray(selector)
      ? page.frameLocator(selector[0]).locator(selector[1]).first()
      : page.locator(selector).first();
    await expect(heading).toBeAttached();
    const emphasis = await tokenValue(heading, 'font-weight', '--armature-weight-emphasis');
    expect(emphasis).toBe('600');
    await expect(heading).toHaveCSS('font-weight', emphasis);
  });
}
