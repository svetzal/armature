const { test, expect, visitLive } = require('./helpers');

// Every weight Armature uses is a Barlow face it ships, so the browser never
// synthesizes a bold. Each element that shows text, on the page and in every
// preview document, must ask for a weight that a loaded @font-face provides,
// and the browser must draw it in Barlow, not a system fallback.
//
// document.fonts.check() reports true in a document with no @font-face at
// all, so it proves nothing. The test counts only faces whose status is
// "loaded", and asks Chromium which platform font drew each element.
async function unmatchedWeights(frame) {
  return frame.evaluate(async () => {
    await document.fonts.ready;
    const faces = new Set([...document.fonts]
      .filter(face => face.family.replace(/"/g, '') === 'Barlow' && face.status === 'loaded')
      .map(face => String(face.weight)));
    const found = {};
    for (const element of document.querySelectorAll('body *')) {
      const shows = [...element.childNodes].some(node => node.nodeType === Node.TEXT_NODE && node.textContent.trim());
      if (!shows || element.getClientRects().length === 0) continue;
      const style = getComputedStyle(element);
      if (!style.fontFamily.includes('Barlow')) continue;
      element.setAttribute('data-font-probe', '');
      if (faces.has(style.fontWeight)) continue;
      const key = `${style.fontWeight} ${element.tagName.toLowerCase()}.${[...element.classList].join('.')}`;
      found[key] = (found[key] || 0) + 1;
    }
    return { faces: [...faces].sort(), unmatched: Object.keys(found).sort() };
  });
}

// The elements that ask for Barlow, in the page and every preview document,
// whose own text Chromium drew without any Barlow glyph.
async function drawnWithoutBarlow(cdp) {
  const { root } = await cdp.send('DOM.getDocument', { depth: -1, pierce: true });
  const documents = [];
  (function walk(node) {
    if (node.nodeName === '#document') documents.push(node);
    (node.children || []).forEach(walk);
    if (node.contentDocument) walk(node.contentDocument);
  })(root);
  const missing = new Set();
  for (const document of documents) {
    const { nodeIds } = await cdp.send('DOM.querySelectorAll', { nodeId: document.nodeId, selector: '[data-font-probe]' });
    // Ask about every node at once: one round trip at a time was half this
    // test's run time.
    const drawn = await Promise.all(nodeIds.map(nodeId => cdp.send('CSS.getPlatformFontsForNode', { nodeId })));
    for (const { fonts } of drawn) {
      if (fonts.length > 0 && !fonts.some(font => font.isCustomFont && font.familyName.startsWith('Barlow') && font.glyphCount > 0)) {
        missing.add(fonts.map(font => font.familyName).join(', '));
      }
    }
  }
  return [...missing];
}

// The catalogue is checked in parts, so each test keeps the default timeout as
// the catalogue grows and the parts share the workers.
const PARTS = 16;

async function cataloguePaths(page) {
  await page.goto('/ui');
  const nodes = await page.locator('[id^="catalogue-node-"]').evaluateAll(links => links.map(link => link.getAttribute('href')));
  expect(nodes.length).toBeGreaterThan(0);
  return ['/ui', '/ui?section=tokens', ...nodes];
}

for (const theme of ['light', 'dark']) {
  for (let part = 1; part <= PARTS; part += 1) {
    test(`every text weight in the catalogue is a shipped Barlow face (${theme} part ${part} of ${PARTS})`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: theme });
      const problems = [];
      const cdp = await page.context().newCDPSession(page);
      const paths = (await cataloguePaths(page)).filter((_path, index) => index % PARTS === part - 1);
      for (const path of paths) {
        await visitLive(page, path);
        // The page and each preview that renders in its own document.
        const frames = page.frames();
        expect(frames.length - 1, `${path} previews`).toBe(await page.locator('iframe').count());
        for (const frame of frames) {
          const { faces, unmatched } = await unmatchedWeights(frame);
          expect(faces, `${path} ${frame === page.mainFrame() ? 'page' : 'preview'}`).toEqual(['400', '600']);
          problems.push(...unmatched.map(item => `${path}: ${item}`));
        }
        await cdp.send('DOM.enable');
        await cdp.send('CSS.enable');
        problems.push(...(await drawnWithoutBarlow(cdp)).map(fonts => `${path}: drawn in ${fonts}`));
      }
      expect(problems).toEqual([]);
    });
  }
}
