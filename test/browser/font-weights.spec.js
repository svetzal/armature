const { test, expect } = require('./helpers');

// Every weight Armature uses is a Barlow face it ships, so the browser never
// synthesizes a bold. Each element that shows text, on the page and in every
// preview document, must ask for a weight that a loaded @font-face provides.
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

for (const theme of ['light', 'dark']) {
  test(`every text weight in the catalogue is a shipped Barlow face (${theme})`, async ({ page }) => {
    await page.emulateMedia({ colorScheme: theme });
    const problems = [];
    let previews = 0;
    await page.goto('/ui');
    const nodes = await page.locator('[id^="catalogue-node-"]').evaluateAll(links => links.map(link => link.getAttribute('href')));
    for (const path of ['/ui', '/ui?section=tokens', ...nodes]) {
      await page.goto(path);
      await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
      // The page and each preview that renders in its own document.
      for (const frame of page.frames()) {
        if (frame !== page.mainFrame()) previews += 1;
        const { faces, unmatched } = await unmatchedWeights(frame);
        expect(faces, `${path} ${frame === page.mainFrame() ? 'page' : 'preview'}`).toEqual(['400', '600']);
        problems.push(...unmatched.map(item => `${path}: ${item}`));
      }
    }
    expect(previews).toBeGreaterThan(0);
    expect(problems).toEqual([]);
  });
}
