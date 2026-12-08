const { test, expect } = require('./helpers');

// A container styles its own parts, not the components a caller places in
// its slots. Each case places a component's markup in a container's slot and
// outside every container, and the measured properties must match.

const cases = [
  {
    name: 'a field hint in a record header\'s actions',
    container: '<header class="armature-record-header"><div><h2>Record</h2><p>Context</p></div><div class="armature-record-actions" data-slot></div></header>',
    probe: '<div class="armature-field"><input class="armature-input"><p class="armature-hint">Hint</p></div>',
    measure: { '.armature-hint': ['color', 'fontSize', 'paddingTop', 'marginTop'] },
  },
  {
    name: 'a paragraph in a field\'s trailing slot',
    container: '<div class="armature-field"><div class="armature-control-row"><input class="armature-input"><div data-slot></div></div><p class="armature-hint">Hint</p></div>',
    // The hint class fixes the font size, so the paragraph's 1em margins match.
    probe: '<div><p class="armature-hint">Words</p></div>',
    measure: { p: ['marginTop', 'marginBottom'] },
  },
  {
    name: 'a calendar in a table cell',
    container: '<div class="armature-table-scroll"><table class="armature-table"><tbody><tr><td data-slot></td></tr></tbody></table></div>',
    probe: '<div class="armature-calendar"><table class="armature-calendar-grid"><thead><tr><th class="armature-calendar-weekday">Su</th></tr></thead><tbody><tr><td class="armature-calendar-cell"><button class="armature-calendar-day" type="button">1</button></td></tr></tbody></table></div>',
    measure: {
      th: ['position', 'backgroundColor', 'color', 'fontSize', 'paddingTop', 'borderBottomWidth'],
      td: ['height', 'paddingTop', 'fontSize', 'borderBottomWidth'],
    },
  },
  {
    name: 'a focused calendar row in a table cell',
    container: '<div class="armature-table-scroll"><table class="armature-table armature-table-striped"><tbody><tr><td data-slot></td></tr></tbody></table></div>',
    probe: '<table><tbody><tr><td><button type="button">1</button></td></tr><tr><td>2</td></tr></tbody></table>',
    focus: 'button',
    measure: { 'tr:first-child': ['backgroundColor'], 'tr:nth-child(2)': ['backgroundColor'] },
  },
  {
    name: 'a navigation in a side nav footnote',
    container: '<div class="armature-side-nav"><nav aria-label="Main"><a href="#main">Main</a></nav><div class="armature-side-nav-footnote" data-slot></div></div>',
    probe: '<nav aria-label="Elsewhere"><a href="#elsewhere" aria-current="page">Elsewhere</a></nav>',
    measure: { nav: ['display', 'flexDirection'], a: ['display', 'minHeight', 'paddingTop', 'color', 'fontWeight', 'backgroundColor'] },
  },
  {
    name: 'a form in a table toolbar\'s actions',
    container: '<div class="armature-table-toolbar"><form><input></form><div class="armature-toolbar-actions" data-slot></div></div>',
    probe: '<div><form><input></form></div>',
    measure: { form: ['display', 'columnGap'] },
  },
];

async function measure(page, { container, probe, measure: properties, focus }) {
  return page.evaluate(([outer, inner, wanted, focusSelector]) => {
    const read = (host) => {
      const holder = document.createElement('div');
      holder.innerHTML = inner;
      host.appendChild(holder);
      if (focusSelector) holder.querySelector(focusSelector).focus();
      const result = {};
      for (const [selector, names] of Object.entries(wanted)) {
        const style = getComputedStyle(holder.querySelector(selector));
        result[selector] = Object.fromEntries(names.map(name => [name, style[name]]));
      }
      holder.remove();
      return result;
    };
    const wrapper = document.createElement('div');
    wrapper.innerHTML = outer;
    document.body.appendChild(wrapper);
    const inside = read(wrapper.querySelector('[data-slot]'));
    wrapper.remove();
    return { inside, outside: read(document.body) };
  }, [container, probe, properties, focus]);
}

for (const example of cases) {
  test(`${example.name} looks as it does outside`, async ({ page }) => {
    await page.goto('/ui?node=panel');
    const { inside, outside } = await measure(page, example);
    expect(inside).toEqual(outside);
  });
}
