const { test, expect, tokenValue } = require('./helpers');

// Only Barlow 400 and 600 ship, so a heading left at the browser's bold (700)
// is synthesised. Every component heading uses --armature-weight-emphasis.
const headings = {
  panel: '.armature-panel h2',
  page_heading: '.armature-page-heading h1',
  // The record_header example renders in a preview-width frame.
  record_header: ['iframe', '.armature-record-header > div:first-child > h2'],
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

// A panel, an inspector and a record header each style their own heading,
// not the headings of components placed in their content. Each component's
// heading markup is measured inside each of them and outside them all, and
// must match.
const ownHeadings = {
  panel: '<section class="armature-panel"><div class="armature-cluster"><h2>Panel</h2></div></section>',
  calendar: '<div class="armature-calendar"><h2 class="armature-calendar-heading">March 2027</h2></div>',
  inspector: '<aside class="armature-inspector"><h2>Details</h2></aside>',
  record_header: '<header class="armature-record-header"><div><h2>Record</h2></div></header>',
  dialog: '<h2 class="armature-dialog-title">Delete record?</h2>',
};

const containers = {
  panel: '<section class="armature-panel"><div class="armature-cluster"><h2>Holder</h2></div><div data-slot></div></section>',
  inspector: '<aside class="armature-inspector"><h2>Holder</h2><div data-slot></div></aside>',
  record_header: '<header class="armature-record-header"><div><h2>Holder</h2><div data-slot></div></div></header>',
};

async function headingStyle(page, container, markup) {
  return page.evaluate(([outer, inner]) => {
    const measure = (host) => {
      const holder = document.createElement('div');
      holder.innerHTML = inner;
      host.appendChild(holder);
      const style = getComputedStyle(holder.querySelector('h2'));
      const result = { size: style.fontSize, weight: style.fontWeight, margin: style.margin };
      holder.remove();
      return result;
    };
    const wrapper = document.createElement('div');
    wrapper.innerHTML = outer;
    document.body.appendChild(wrapper);
    const inside = measure(wrapper.querySelector('[data-slot]'));
    wrapper.remove();
    return { inside, outside: measure(document.body) };
  }, [container, markup]);
}

test.describe('headings nested in a container', () => {
  test('the calendar month heading in the catalogue panel keeps the base text size', async ({ page }) => {
    await page.goto('/ui?node=calendar');
    const heading = page.locator('#example-calendar-heading');
    await expect(page.locator('.armature-panel #example-calendar-heading')).toBeAttached();
    const base = await tokenValue(heading, 'font-size', '--armature-text-base');
    await expect(heading).toHaveCSS('font-size', base);
  });

  for (const [containerName, container] of Object.entries(containers)) {
    for (const [component, markup] of Object.entries(ownHeadings)) {
      test(`the ${component} heading inside ${/^[aeiou]/.test(containerName) ? 'an' : 'a'} ${containerName} looks as it does outside`, async ({ page }) => {
        await page.goto('/ui?node=panel');
        const { inside, outside } = await headingStyle(page, container, markup);
        expect(inside).toEqual(outside);
      });
    }
  }
});
