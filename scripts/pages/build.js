// Export the initial HTTP render without ever connecting a LiveSocket.
const fs = require('node:fs/promises');
const path = require('node:path');

const output = 'tmp/pages';

async function buildPages(browser, request) {
  await fs.rm(output, { recursive: true, force: true });
  await fs.mkdir(output, { recursive: true });
  for (const asset of ['armature.css', 'armature-fonts.css', 'fonts', 'armature-theme.js']) {
    await fs.cp(path.join('priv/static', asset), path.join(output, asset), { recursive: true });
  }
  await fs.copyFile('scripts/pages/catalogue.js', path.join(output, 'catalogue.js'));

  const page = await browser.newPage();
  try {
    const destinations = { '/ui': 'index.html', '/ui?section=tokens': 'tokens.html' };
    const load = async url => (await request.get(url, { failOnStatusCode: true })).text();
    const index = await load('/ui');
    const { nodes, levels } = await page.evaluate(html => {
      const doc = new DOMParser().parseFromString(html, 'text/html');
      const nodes = Array.from(doc.querySelectorAll('[id^="catalogue-node-"]'), a => a.getAttribute('href'));
      const levels = Array.from(doc.querySelectorAll('#catalogue-components section[data-level]'), group =>
        ['/ui?level=' + group.dataset.level, group.querySelector('a').getAttribute('href')]);
      return { nodes, levels };
    }, index);

    for (const url of nodes) {
      const [, id] = url.match(/^\/ui\?node=(\w+)$/);
      destinations[url] = `component-${id}.html`;
    }
    const pages = Object.entries(destinations);
    // Level routes are aliases for each group's first component.
    for (const [url, first] of levels) destinations[url] = destinations[first];

    for (const [url, filename] of pages) {
      const html = url === '/ui' ? index : await load(url);
      const result = await page.evaluate(render, { html, destinations });
      await fs.writeFile(path.join(output, filename), result);
    }
  } finally {
    await page.close();
  }
}

function render({ html, destinations }) {
  const doc = new DOMParser().parseFromString(html, 'text/html');
  const shell = doc.querySelector('#armature-catalogue');
  doc.body.replaceChildren(doc.querySelector('#armature-catalogue-stylesheet'), shell);
  doc.head.querySelectorAll('script, meta[name="csrf-token"], link[rel="stylesheet"]').forEach(el => el.remove());
  doc.title = shell.querySelector('h1').textContent.trim() + ' · Armature';
  doc.head.insertAdjacentHTML('beforeend', `
    <link rel="stylesheet" href="armature-fonts.css">
    <link rel="stylesheet" href="armature.css">
    <script src="armature-theme.js"></script>
    <script src="catalogue.js" defer></script>`);

  for (const el of shell.querySelectorAll('a[href^="/ui"], option[value^="/ui"]')) {
    const attr = el.tagName === 'A' ? 'href' : 'value';
    const url = el.getAttribute(attr);
    if (!destinations[url]) throw new Error('Unknown catalogue destination ' + url);
    el.setAttribute(attr, destinations[url]);
  }
  shell.querySelector('.armature-side-nav-footnote').textContent = 'Static catalogue · Synthetic examples';
  // Use the full index width for browsing. Keep the picker as a mobile shortcut.
  if (shell.querySelector('#armature-catalogue-heading-index')) {
    const explorer = shell.querySelector('.armature-catalogue-explorer');
    const nav = explorer.querySelector('nav');
    const intro = explorer.querySelector('.armature-catalogue-detail p');
    const picker = explorer.querySelector('#catalogue-components-form');
    explorer.className = nav.className = 'armature-stack';
    explorer.replaceChildren(intro, picker, nav);
    doc.querySelector('#armature-catalogue-stylesheet').textContent += `
      .catalogue-directory {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(min(100%, var(--armature-nav-width)), 1fr));
        column-gap: var(--armature-space-4);
      }
      .catalogue-directory a { min-height: var(--armature-target-enhanced); }
    `;
    for (const section of nav.querySelectorAll('section')) {
      section.className = 'armature-panel';
      const heading = doc.createElement('h2');
      heading.textContent = section.querySelector('p').textContent;
      const title = doc.createElement('div');
      title.className = 'armature-cluster';
      title.append(heading);
      const links = doc.createElement('div');
      links.className = 'catalogue-directory';
      links.append(...section.querySelectorAll('a'));
      section.replaceChildren(title, links);
    }
  }
  const examples = shell.querySelector('#catalogue-examples');
  if (examples) {
    examples.setAttribute('aria-label', 'Examples');
    examples.querySelector('h2').textContent = 'Examples';
    examples.querySelector('h2').insertAdjacentHTML('afterend',
      '<p>Static previews. For LiveView interactions, <a href="https://github.com/svetzal/armature/blob/main/guides/catalogue.md#static-catalogue">run the catalogue locally</a>.</p>');
  }

  function clean(root) {
    for (const el of root.querySelectorAll('*')) {
      for (const name of el.getAttributeNames()) {
        if (/^(data-)?phx-/.test(name)) el.removeAttribute(name);
      }
    }
  }
  clean(doc);
  for (const frame of doc.querySelectorAll('iframe[srcdoc]')) {
    const preview = new DOMParser().parseFromString(frame.srcdoc, 'text/html');
    clean(preview);
    preview.querySelector('link[rel="stylesheet"]').setAttribute('href', 'armature-fonts.css');
    frame.srcdoc = '<!doctype html>' + preview.documentElement.outerHTML;
  }
  return '<!doctype html>\n' + doc.documentElement.outerHTML;
}

module.exports = { buildPages };
