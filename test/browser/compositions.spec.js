const { test, expect } = require('./helpers');

// The design skill's examples. Look at the screenshots in test-results when you
// change an example, a component or a token: passing here does not mean a page
// looks right.
const titles = ['Work queue', 'Directory', 'Record page', 'Settings rows', 'A weak screen and its repair'];

for (const title of titles) {
  for (const theme of ['light', 'dark']) {
    for (const width of [1440, 390]) {
      test(`${title} fits a ${width}px page (${theme})`, async ({ page }) => {
        await page.setViewportSize({ width, height: 820 });
        await page.goto(`/compositions/${encodeURIComponent(title)}?theme=${theme}`);
        await page.evaluate(() => document.fonts.ready);
        const name = title.toLowerCase().replaceAll(' ', '-');
        await page.screenshot({ path: `test-results/composition-${name}-${theme}-${width}.png`, fullPage: true });
        expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true);
      });
    }
  }
}
