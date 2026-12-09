const { test, expect } = require('./helpers');

// The UX contract's Number, date and time fields: editing the parts of a
// date or time. The behaviour is the browser's native input, which `field`
// renders unchanged, so each test sets up bare inputs. The browser's clock is
// virtual and paused in 2031, so the current year never comes from the real
// clock. Part order and the 12- or 24-hour clock follow the browser process's
// locale, so the tests read both from the accessibility tree.

const CURRENT_YEAR = 2031;

test.beforeEach(async ({ page }) => {
  const cdp = await page.context().newCDPSession(page);
  await cdp.send('Emulation.setVirtualTimePolicy', {
    policy: 'pause',
    initialVirtualTime: Date.UTC(CURRENT_YEAR, 5, 1, 12) / 1000,
  });
  page.cdp = cdp;
});

async function mount(page, attributes) {
  await page.setContent(`<input id="probe" ${attributes}>`);
  return page.locator('#probe');
}

// The input's parts and the separators between them, in display order:
// [name] for a part and the separator's words for a separator.
async function layout(page) {
  const { nodes } = await page.cdp.send('Accessibility.getFullAXTree');
  const start = nodes.findIndex(node => node.role && node.role.value === 'spinbutton');
  const rest = nodes.slice(start).filter(node => node.role && ['spinbutton', 'StaticText'].includes(node.role.value));
  const end = rest.findLastIndex(node => node.role.value === 'spinbutton');
  return rest.slice(0, end + 1).map(node => node.role.value === 'spinbutton' ? `[${node.name.value}]` : node.name.value);
}

// The input's parts in display order, as { name: value } pairs; an empty part
// reads 0.
async function parts(page) {
  const backendNodeId = (await page.cdp.send('DOM.describeNode', {
    objectId: (await page.cdp.send('Runtime.evaluate', { expression: "document.getElementById('probe')" })).result.objectId,
  })).node.backendNodeId;
  const { nodes } = await page.cdp.send('Accessibility.getFullAXTree');
  const byId = new Map(nodes.map(node => [node.nodeId, node]));
  const found = [];
  const walk = node => {
    if (!node) return;
    if (node.role && node.role.value === 'spinbutton') found.push([node.name.value, node.value.value]);
    (node.childIds || []).forEach(id => walk(byId.get(id)));
  };
  walk(nodes.find(node => node.backendDOMNodeId === backendNodeId));
  return found;
}

async function partNames(page) {
  return (await parts(page)).map(([name]) => name);
}

async function part(page, name) {
  return (await parts(page)).find(([partName]) => partName === name)[1];
}

async function focusPart(page, locator, name) {
  const names = await partNames(page);
  await locator.focus();
  for (let index = 0; index < names.indexOf(name); index++) await page.keyboard.press('Tab');
}

test.describe('digits', () => {
  test('a digit that completes a month moves on to the next part', async ({ page }) => {
    const date = await mount(page, 'type="date"');
    const names = await partNames(page);
    await focusPart(page, date, 'Month');
    await page.keyboard.type('2');
    const next = names[names.indexOf('Month') + 1];
    if (next) {
      await page.keyboard.type('7');
      expect(await part(page, 'Month')).toBe(2);
      expect(await part(page, next)).toBe(7);
    } else {
      expect(await part(page, 'Month')).toBe(2);
    }
  });

  test('a 1 waits for a second digit, which completes the month', async ({ page }) => {
    const date = await mount(page, 'type="date"');
    await focusPart(page, date, 'Month');
    await page.keyboard.type('1');
    expect(await part(page, 'Month')).toBe(1);
    await page.keyboard.type('1');
    expect(await part(page, 'Month')).toBe(11);
  });

  test('the year takes up to six digits, so four digits stay in the year', async ({ page }) => {
    const date = await mount(page, 'type="date"');
    await focusPart(page, date, 'Year');
    await page.keyboard.type('2028');
    expect(await part(page, 'Year')).toBe(2028);
    await page.keyboard.type('1');
    expect(await part(page, 'Year')).toBe(20281);
    await page.keyboard.type('0');
    expect(await part(page, 'Year')).toBe(202810);
    const names = await partNames(page);
    const next = names[names.indexOf('Year') + 1];
    if (next) {
      await page.keyboard.type('5');
      expect(await part(page, 'Year')).toBe(202810);
      expect(await part(page, next)).toBe(5);
    }
  });

  test('a digit that completes an hour moves on to the minute', async ({ page }) => {
    const time = await mount(page, 'type="time"');
    await time.focus();
    await page.keyboard.type('945');
    expect(await part(page, 'Hours')).toBe(9);
    expect(await part(page, 'Minutes')).toBe(45);
  });
});

test.describe('Backspace and Delete', () => {
  for (const key of ['Backspace', 'Delete']) {
    test(`${key} empties the whole focused part, and the value`, async ({ page }) => {
      const date = await mount(page, 'type="date" value="2028-03-15"');
      await focusPart(page, date, 'Year');
      await page.keyboard.press(key);
      expect(await part(page, 'Year')).toBe(0);
      expect(await part(page, 'Month')).toBe(3);
      expect(await date.inputValue()).toBe('');
    });
  }
});

test.describe('an empty part', () => {
  test('an empty month goes to 1 on Up and 12 on Down', async ({ page }) => {
    const date = await mount(page, 'type="date"');
    await focusPart(page, date, 'Month');
    await page.keyboard.press('ArrowUp');
    expect(await part(page, 'Month')).toBe(1);
    await page.keyboard.press('Backspace');
    await page.keyboard.press('ArrowDown');
    expect(await part(page, 'Month')).toBe(12);
  });

  test('an empty day goes to 1 on Up and 31 on Down', async ({ page }) => {
    const date = await mount(page, 'type="date"');
    await focusPart(page, date, 'Day');
    await page.keyboard.press('ArrowUp');
    expect(await part(page, 'Day')).toBe(1);
    await page.keyboard.press('Backspace');
    await page.keyboard.press('ArrowDown');
    expect(await part(page, 'Day')).toBe(31);
  });

  test('an empty hour goes to its least value on Up and its greatest on Down', async ({ page }) => {
    const time = await mount(page, 'type="time"');
    const [least, greatest] = (await partNames(page)).includes('AM/PM') ? [1, 12] : [0, 23];
    await time.focus();
    await page.keyboard.press('ArrowUp');
    expect(await part(page, 'Hours')).toBe(least);
    await page.keyboard.press('Backspace');
    await page.keyboard.press('ArrowDown');
    expect(await part(page, 'Hours')).toBe(greatest);
  });

  test('an empty minute goes to 00 on Up and 59 on Down', async ({ page }) => {
    // An empty minute and 00 both read 0, so the value tells them apart.
    const time = await mount(page, 'type="time" value="09:15"');
    await focusPart(page, time, 'Minutes');
    await page.keyboard.press('Backspace');
    await page.keyboard.press('ArrowUp');
    expect(await time.inputValue()).toBe('09:00');
    await page.keyboard.press('Backspace');
    await page.keyboard.press('ArrowDown');
    expect(await time.inputValue()).toBe('09:59');
  });

  const years = [
    ['no bounds', '', CURRENT_YEAR, CURRENT_YEAR],
    ['both bounds', 'min="2027-03-05" max="2029-06-20"', 2027, 2029],
    ['only a min, before the current year', 'min="2027-03-05"', 2027, CURRENT_YEAR],
    ['only a min, after the current year', 'min="2035-01-01"', 2035, 275760],
    ['only a max, after the current year', 'max="2035-01-01"', CURRENT_YEAR, 2035],
    ['only a max, before the current year', 'max="2029-06-20"', 1, 2029],
  ];

  for (const [bounds, attributes, up, down] of years) {
    test(`an empty year with ${bounds} goes to ${up} on Up and ${down} on Down`, async ({ page }) => {
      const date = await mount(page, `type="date" ${attributes}`);
      await focusPart(page, date, 'Year');
      await page.keyboard.press('ArrowUp');
      expect(await part(page, 'Year')).toBe(up);
      await page.keyboard.press('Backspace');
      await page.keyboard.press('ArrowDown');
      expect(await part(page, 'Year')).toBe(down);
    });
  }
});

test.describe('day and month', () => {
  test('the day wraps from 31 to 1 whatever the month, and a day the month lacks empties the value', async ({ page }) => {
    const date = await mount(page, 'type="date" value="2028-02-28"');
    await focusPart(page, date, 'Day');
    const values = [];
    for (const key of ['ArrowUp', 'ArrowUp', 'ArrowUp', 'ArrowUp', 'ArrowDown']) {
      await page.keyboard.press(key);
      values.push([await part(page, 'Day'), await date.inputValue()]);
    }
    expect(values).toEqual([[29, '2028-02-29'], [30, ''], [31, ''], [1, '2028-02-01'], [31, '']]);
  });

  test('changing the month never changes the day', async ({ page }) => {
    const date = await mount(page, 'type="date" value="2028-01-31"');
    await focusPart(page, date, 'Month');
    await page.keyboard.press('ArrowUp');
    expect([await part(page, 'Month'), await part(page, 'Day'), await date.inputValue()]).toEqual([2, 31, '']);
    await page.keyboard.press('ArrowUp');
    expect([await part(page, 'Month'), await part(page, 'Day'), await date.inputValue()]).toEqual([3, 31, '2028-03-31']);
  });
});

test.describe('seconds', () => {
  for (const [label, attributes, shown] of [
    ['a value with seconds', 'value="10:30:15"', true],
    ['a value without seconds', 'value="10:30"', false],
    ['a value whose seconds are zero', 'value="10:30:00"', false],
    ['a step that is not whole minutes', 'value="10:30" step="1"', true],
    ['a step of whole minutes', 'value="10:30" step="900"', false],
  ]) {
    test(`a time ${shown ? 'shows' : 'hides'} seconds for ${label}`, async ({ page }) => {
      await mount(page, `type="time" ${attributes}`);
      expect((await partNames(page)).includes('Seconds')).toBe(shown);
    });
  }
});

test.describe('date and time', () => {
  test("the date's parts come first in the date's order, then the time's parts", async ({ page }) => {
    await mount(page, 'type="date"');
    const dateNames = await partNames(page);
    await mount(page, 'type="time"');
    const timeNames = await partNames(page);
    await mount(page, 'type="datetime-local"');
    expect(await partNames(page)).toEqual([...dateNames, ...timeNames]);
  });

  test('Tab moves from the first part to the last without leaving the input', async ({ page }) => {
    // A bare input has no Armature stylesheet, so Chrome's picker indicator
    // is a Tab stop after the last part; bounded-inputs.spec.js proves that
    // an Armature input is left after its last part.
    const moment = await mount(page, 'type="datetime-local" value="2028-03-15T10:30"');
    const names = await partNames(page);
    await focusPart(page, moment, names[names.length - 1]);
    await expect(moment).toBeFocused();
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('ArrowDown');
    expect(await moment.inputValue()).toBe('2028-03-15T10:30');
  });

  test('an hour wraps without carrying into the day', async ({ page }) => {
    const moment = await mount(page, 'type="datetime-local" value="2028-03-15T23:30"');
    await focusPart(page, moment, 'Hours');
    await page.keyboard.press('ArrowUp');
    expect(await moment.inputValue()).toBe('2028-03-15T00:30');
    await page.keyboard.press('ArrowDown');
    expect(await moment.inputValue()).toBe('2028-03-15T23:30');
  });

  test('a minute wraps without carrying into the hour', async ({ page }) => {
    const moment = await mount(page, 'type="datetime-local" value="2028-03-15T10:59"');
    await focusPart(page, moment, 'Minutes');
    await page.keyboard.press('ArrowUp');
    expect(await moment.inputValue()).toBe('2028-03-15T10:00');
  });

  test('an empty AM/PM goes to AM on Up and PM on Down', async ({ page }) => {
    const moment = await mount(page, 'type="datetime-local"');
    test.skip(!(await partNames(page)).includes('AM/PM'), 'this locale has a 24-hour clock');
    await moment.fill('2028-03-15T10:30');
    await focusPart(page, moment, 'AM/PM');
    await page.keyboard.press('Backspace');
    await page.keyboard.press('ArrowUp');
    expect(await moment.inputValue()).toBe('2028-03-15T10:30');
    await page.keyboard.press('Backspace');
    await page.keyboard.press('ArrowDown');
    expect(await moment.inputValue()).toBe('2028-03-15T22:30');
  });

  test('AM/PM switches between the halves of the day', async ({ page }) => {
    const moment = await mount(page, 'type="datetime-local" value="2028-03-15T10:30"');
    test.skip(!(await partNames(page)).includes('AM/PM'), 'this locale has a 24-hour clock');
    await focusPart(page, moment, 'AM/PM');
    await page.keyboard.press('ArrowUp');
    expect(await moment.inputValue()).toBe('2028-03-15T22:30');
  });

  for (const [label, attributes, shown] of [
    ['a value with seconds', 'value="2028-03-15T10:30:15"', true],
    ['a value whose seconds are zero', 'value="2028-03-15T10:30:00"', false],
    ['a step that is not whole minutes', 'value="2028-03-15T10:30" step="1"', true],
    ['a step of whole minutes', 'value="2028-03-15T10:30" step="900"', false],
  ]) {
    test(`a date and time ${shown ? 'shows' : 'hides'} seconds for ${label}`, async ({ page }) => {
      await mount(page, `type="datetime-local" ${attributes}`);
      expect((await partNames(page)).includes('Seconds')).toBe(shown);
    });
  }

  test('its value drops zero seconds, unlike a time', async ({ page }) => {
    const moment = await mount(page, 'type="datetime-local" value="2028-03-15T10:30:00"');
    expect(await moment.inputValue()).toBe('2028-03-15T10:30');
    const time = await mount(page, 'type="time" value="10:30:00"');
    expect(await time.inputValue()).toBe('10:30:00');
  });

  test('a comma and a space separate the date from the time, and a colon the hour from the minute', async ({ page }) => {
    await mount(page, 'type="datetime-local" value="2028-03-15T10:30:15"');
    const shown = await layout(page);
    expect(shown[shown.indexOf('[Hours]') - 1]).toBe(', ');
    expect(shown.slice(shown.indexOf('[Hours]'), shown.indexOf('[Seconds]') + 1)).toEqual(['[Hours]', ':', '[Minutes]', ':', '[Seconds]']);
    // The space before AM/PM is the locale's: U+0020 from macOS, and U+202F
    // NARROW NO-BREAK SPACE from Chromium's own en-US data on Linux.
    if (shown.includes('[AM/PM]')) expect(shown[shown.indexOf('[AM/PM]') - 1]).toMatch(/^\p{Zs}$/u);
  });

  test('on a year-first system, a hyphen separates the year, month and day', async ({ page }) => {
    await mount(page, 'type="datetime-local" value="2028-03-15T10:30"');
    const shown = await layout(page);
    test.skip(shown[0] !== '[Year]', 'this locale does not put the year first');
    expect(shown).toEqual(['[Year]', '-', '[Month]', '-', '[Day]', ', ', '[Hours]', ':', '[Minutes]', ...(shown.includes('[AM/PM]') ? [' ', '[AM/PM]'] : [])]);
  });

  for (const [type, day] of [['time', ''], ['datetime-local', '2028-03-15T']]) {
    test(`a ${type} without seconds counts as :00 against min and max`, async ({ page }) => {
      const exact = await mount(page, `type="${type}" max="${day}10:30" value="${day}10:30:00"`);
      expect(await exact.evaluate(el => el.validity.rangeOverflow)).toBe(false);
      const after = await mount(page, `type="${type}" max="${day}10:30" value="${day}10:30:01"`);
      expect(await after.evaluate(el => el.validity.rangeOverflow)).toBe(true);
      const atMin = await mount(page, `type="${type}" min="${day}10:30:00" value="${day}10:30"`);
      expect(await atMin.evaluate(el => el.validity.rangeUnderflow)).toBe(false);
    });
  }

  test('a value before min is a range underflow and stays as entered', async ({ page }) => {
    const moment = await mount(page, 'type="datetime-local" min="2028-03-15T09:00" value="2028-03-15T08:30"');
    expect(await moment.inputValue()).toBe('2028-03-15T08:30');
    expect(await moment.evaluate(el => el.validity.rangeUnderflow)).toBe(true);
  });
});
