const { test, expect } = require('./helpers');

// Every weight Armature uses is a Barlow face it ships, so the browser never
// synthesizes a bold. Each element that shows text must ask for a weight that
// a loaded @font-face provides.
async function unmatchedWeights(frame) {
  return frame.evaluate(async () => {
    await document.fonts.ready;
    const faces = new Set([...document.fonts]
      .filter(face => face.family.replace(/"/g, '') === 'Barlow')
      .map(face => String(face.weight)));
    const found = {};
    for (const element of document.querySelectorAll('body *')) {
      const shows = [...element.childNodes].some(node => node.nodeType === Node.TEXT_NODE && node.textContent.trim());
      if (!shows || element.getClientRects().length === 0) continue;
      const style = getComputedStyle(element);
      if (!style.fontFamily.includes('Barlow') || faces.has(style.fontWeight)) continue;
      const key = `${style.fontWeight} ${element.tagName.toLowerCase()}.${[...element.classList].join('.')}`;
      found[key] = (found[key] || 0) + 1;
    }
    return { faces: [...faces].sort(), unmatched: Object.keys(found).sort() };
  });
}

const pages = ['/ui', '/ui?section=tokens', '/ui?node=app_shell', '/ui?node=record_header',
  '/ui?node=data_table', '/ui?node=table_inspector', '/ui?node=panel', '/ui?node=page_heading',
  '/ui?node=empty_state', '/ui?node=facts', '/ui?node=notice', '/ui?node=tabs', '/ui?node=grouped_nav'];

for (const theme of ['light', 'dark']) {
  test(`every text weight in the catalogue is a shipped Barlow face (${theme})`, async ({ page }) => {
    await page.emulateMedia({ colorScheme: theme });
    const problems = [];
    for (const path of pages) {
      await page.goto(path);
      await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
      const { faces, unmatched } = await unmatchedWeights(page.mainFrame());
      expect(faces).toEqual(['400', '600']);
      problems.push(...unmatched.map(item => `${path}: ${item}`));
    }
    expect(problems).toEqual([]);
  });
}
