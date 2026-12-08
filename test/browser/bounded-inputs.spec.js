const { test, expect, connected, visitLive, tokenValue } = require('./helpers');

// The UX contract's Number, date and time fields, on the input example.
// A date's part order follows the browser process's locale, which
// playwright.config.js can fix on Linux but not on macOS, so the tests learn
// the order from a scratch input and move to a part by name.

const input = (page, id) => page.locator(`#example-input-${id}`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=input');
});

async function invalidForAssistiveTechnology(page, name) {
  const cdp = await page.context().newCDPSession(page);
  const { nodes } = await cdp.send('Accessibility.getFullAXTree');
  const node = nodes.find(n => n.name && n.name.value === name && n.role && n.role.value !== 'LabelText' && (n.properties || []).some(p => p.name === 'invalid'));
  return node.properties.find(p => p.name === 'invalid').value.value;
}

async function datePartOrder(page) {
  await page.evaluate(() => {
    const scratch = document.createElement('input');
    scratch.type = 'date';
    scratch.id = 'scratch-date';
    scratch.value = '2000-06-15';
    document.body.appendChild(scratch);
  });
  const scratch = page.locator('#scratch-date');
  await scratch.focus();
  const order = [];
  for (let index = 0; index < 3; index++) {
    if (index > 0) await page.keyboard.press('Tab');
    const before = (await scratch.inputValue()).split('-');
    await page.keyboard.press('ArrowUp');
    const after = (await scratch.inputValue()).split('-');
    order.push(['year', 'month', 'day'][after.findIndex((part, at) => part !== before[at])]);
  }
  await scratch.evaluate(el => el.remove());
  return order;
}

async function focusPart(page, locator, part) {
  const order = await datePartOrder(page);
  await locator.focus();
  for (let index = 0; index < order.indexOf(part); index++) await page.keyboard.press('Tab');
}

async function focusYear(page, locator) {
  await focusPart(page, locator, 'year');
}

async function press(page, locator, keys) {
  const values = [];
  for (const key of keys) {
    await page.keyboard.press(key);
    values.push(await locator.inputValue());
  }
  return values;
}

test.describe('outside its bounds', () => {
  for (const [id, name] of [['seats', 'Seats, 1 to 10 in threes'], ['departure', 'Departure, 2027 to 2029'], ['early', 'Early start, 09:00 to 17:00']]) {
    test(`${name} is invalid for assistive technology, with no error border`, async ({ page }) => {
      const field = input(page, id);
      expect(await field.evaluate(el => el.validity.rangeUnderflow || el.validity.rangeOverflow)).toBe(true);
      await expect(field).not.toHaveAttribute('aria-invalid', /.*/);
      expect(await invalidForAssistiveTechnology(page, name)).toBe('true');
      const borders = await field.evaluate(el => {
        const valid = document.getElementById('example-input-guests');
        return { outside: getComputedStyle(el).borderTopColor, inside: getComputedStyle(valid).borderTopColor };
      });
      expect(borders.outside).toBe(borders.inside);
    });
  }

  test('a value inside its bounds is valid for assistive technology', async ({ page }) => {
    expect(await invalidForAssistiveTechnology(page, 'Guests, 1 to 10 in threes')).toBe('false');
  });
});

test.describe('number', () => {
  test('Up and Down step by step, counted from min, and stay within the bounds', async ({ page }) => {
    const guests = input(page, 'guests');
    await guests.focus();
    expect(await press(page, guests, ['ArrowUp', 'ArrowUp', 'ArrowUp'])).toEqual(['7', '10', '10']);
    expect(await press(page, guests, ['ArrowDown', 'ArrowDown', 'ArrowDown', 'ArrowDown'])).toEqual(['7', '4', '1', '1']);
  });

  test('above its bounds, Up does nothing and Down goes to the nearest allowed value', async ({ page }) => {
    const seats = input(page, 'seats');
    await seats.focus();
    expect(await press(page, seats, ['ArrowUp'])).toEqual(['12']);
    expect(await press(page, seats, ['ArrowDown', 'ArrowDown'])).toEqual(['10', '7']);
  });

  test('below its bounds, Down does nothing and Up goes to the nearest allowed value', async ({ page }) => {
    const seats = input(page, 'seats');
    await seats.fill('-2');
    expect(await press(page, seats, ['ArrowDown'])).toEqual(['-2']);
    expect(await press(page, seats, ['ArrowUp'])).toEqual(['1']);
  });
});

test.describe('date', () => {
  test('Up and Down change the focused part, and Tab moves to the next part', async ({ page }) => {
    const arrival = input(page, 'arrival');
    const order = await datePartOrder(page);
    // 2028-03-15, stepped up by one in the named part.
    const up = { year: '2029-03-15', month: '2028-04-15', day: '2028-03-16' };
    await arrival.focus();
    expect(await press(page, arrival, ['ArrowUp', 'ArrowDown'])).toEqual([up[order[0]], '2028-03-15']);
    await page.keyboard.press('Tab');
    expect(await press(page, arrival, ['ArrowUp', 'ArrowDown'])).toEqual([up[order[1]], '2028-03-15']);
    await page.keyboard.press('Tab');
    expect(await press(page, arrival, ['ArrowUp', 'ArrowDown'])).toEqual([up[order[2]], '2028-03-15']);
    await page.keyboard.press('Shift+Tab');
    expect(await press(page, arrival, ['ArrowUp'])).toEqual([up[order[1]]]);
  });

  test('the year wraps within the years from min to max', async ({ page }) => {
    const arrival = input(page, 'arrival');
    await focusYear(page, arrival);
    expect(await press(page, arrival, ['ArrowUp', 'ArrowUp', 'ArrowDown'])).toEqual(['2029-03-15', '2027-03-15', '2029-03-15']);
  });

  test('outside its bounds, Up goes to the year of min and Down to the year of max; the other parts stay outside', async ({ page }) => {
    const departure = input(page, 'departure');
    await focusYear(page, departure);
    expect(await press(page, departure, ['ArrowUp'])).toEqual(['2027-12-31']);
    for (const [year, key, stepped] of [['2026', 'ArrowDown', '2029'], ['2031', 'ArrowUp', '2027'], ['2031', 'ArrowDown', '2029']]) {
      await page.reload();
      await connected(page);
      await departure.evaluate((el, value) => { el.value = value; }, `${year}-12-31`);
      await focusYear(page, departure);
      expect(await press(page, departure, [key])).toEqual([`${stepped}-12-31`]);
    }
    await page.reload();
    await connected(page);
    await focusPart(page, departure, 'month');
    expect(await press(page, departure, ['ArrowUp'])).toEqual(['2026-01-31']);
    expect(await departure.evaluate(el => el.validity.rangeUnderflow)).toBe(true);
  });
});

test.describe('time', () => {
  test('Up and Down change the focused part, and Tab moves to the next part', async ({ page }) => {
    const start = input(page, 'start');
    await start.focus();
    expect(await press(page, start, ['ArrowUp', 'ArrowDown'])).toEqual(['11:30', '10:30']);
    await page.keyboard.press('Tab');
    expect(await press(page, start, ['ArrowUp'])).toEqual(['10:31']);
  });

  test('a stepped time can stay or fall outside the bounds', async ({ page }) => {
    const early = input(page, 'early');
    await early.focus();
    expect(await press(page, early, ['ArrowDown'])).toEqual(['07:30']);
    expect(await early.evaluate(el => el.validity.rangeUnderflow)).toBe(true);
    const start = input(page, 'start');
    await start.fill('16:30');
    await start.focus();
    expect(await press(page, start, ['ArrowUp', 'ArrowUp'])).toEqual(['17:30', '18:30']);
    expect(await start.evaluate(el => el.validity.rangeOverflow)).toBe(true);
  });
});

// The contract: Tab and Shift+Tab move between a date or time's parts, then
// leave it. Chrome's picker indicator would be one more Tab stop, so
// Armature hides it: a plain input is typed, and date_picker gives a
// calendar.
test.describe('Tab stops', () => {
  // The input's parts and buttons in Chromium's accessibility tree, as
  // [role, name] pairs.
  async function controls(page, locator) {
    const cdp = await page.context().newCDPSession(page);
    const id = await locator.getAttribute('id');
    const { result } = await cdp.send('Runtime.evaluate', { expression: `document.getElementById(${JSON.stringify(id)})` });
    const { node } = await cdp.send('DOM.describeNode', { objectId: result.objectId });
    const { nodes } = await cdp.send('Accessibility.getFullAXTree');
    const byId = new Map(nodes.map(each => [each.nodeId, each]));
    const found = [];
    const walk = each => {
      if (!each) return;
      if (each.role && ['spinbutton', 'button'].includes(each.role.value)) found.push([each.role.value, each.name.value]);
      (each.childIds || []).forEach(child => walk(byId.get(child)));
    };
    walk(nodes.find(each => each.backendDOMNodeId === node.backendNodeId));
    return found;
  }

  for (const [id, kind] of [['arrival', 'date'], ['start', 'time'], ['meeting', 'date and time']]) {
    test(`a ${kind} input has no picker indicator, and Tab leaves it after its last part`, async ({ page }) => {
      const field = input(page, id);
      const found = await controls(page, field);
      expect(found.filter(([role]) => role === 'button')).toEqual([]);
      const parts = found.length;
      expect(parts).toBeGreaterThan(1);
      await field.focus();
      for (let index = 1; index < parts; index++) {
        await page.keyboard.press('Tab');
        await expect(field).toBeFocused();
      }
      await page.keyboard.press('Tab');
      await expect(field).not.toBeFocused();
      await page.keyboard.press('Shift+Tab');
      await expect(field).toBeFocused();
      for (let index = 1; index < parts; index++) await page.keyboard.press('Shift+Tab');
      await expect(field).toBeFocused();
      await page.keyboard.press('Shift+Tab');
      await expect(field).not.toBeFocused();
    });
  }

  test('a tap on a date input still focuses it and leaves the platform picker reachable', async ({ browser }) => {
    const context = await browser.newContext({ hasTouch: true, isMobile: true, viewport: { width: 390, height: 844 } });
    const page = await context.newPage();
    await visitLive(page, '/ui?node=input');
    const field = input(page, 'arrival');
    await field.evaluate(el => {
      window.tapped = [];
      el.addEventListener('click', event => {
        window.tapped.push(event.defaultPrevented ? 'prevented' : 'click');
        try { el.showPicker(); window.tapped.push('picker'); } catch (error) { window.tapped.push(error.name); }
      });
    });
    await field.tap();
    await expect(field).toBeFocused();
    expect(await page.evaluate(() => window.tapped)).toEqual(['click', 'picker']);
    await context.close();
  });
});

test.describe('height', () => {
  test('number, date, time and date and time inputs are as tall as a text input', async ({ page }) => {
    // A text input sits at its minimum height, the control height.
    const text = await page.locator('#example-input').evaluate(el => el.getBoundingClientRect().height);
    expect(`${text}px`).toBe(await page.locator('#example-input').evaluate(el => getComputedStyle(el).minHeight));
    const heights = {};
    for (const id of ['guests', 'seats', 'arrival', 'departure', 'start', 'early', 'meeting', 'follow-up']) {
      heights[id] = await input(page, id).evaluate(el => el.getBoundingClientRect().height);
    }
    expect(heights).toEqual({ guests: text, seats: text, arrival: text, departure: text, start: text, early: text, meeting: text, 'follow-up': text });
  });
});

// The contract: an input with every part empty is muted, like a placeholder;
// once any part has a value, all parts are ink.
test.describe('empty parts', () => {
  // An input holds no children, so the tokens resolve in its field.
  async function colours(page, locator) {
    const scope = locator.locator('..');
    return {
      muted: await tokenValue(scope, 'color', '--armature-muted'),
      ink: await tokenValue(scope, 'color', '--armature-ink'),
    };
  }

  for (const [id, kind] of [['return', 'date'], ['finish', 'time'], ['follow-up', 'date and time']]) {
    test(`an empty ${kind} input is muted`, async ({ page }) => {
      const field = input(page, id);
      const { muted, ink } = await colours(page, field);
      expect(muted).not.toBe(ink);
      await expect(field).toHaveValue('');
      await expect(field).toHaveCSS('color', muted);
    });
  }

  test('one date part with a value makes every part ink, and emptying it mutes them again', async ({ page }) => {
    const field = input(page, 'return');
    const { muted, ink } = await colours(page, field);
    await focusPart(page, field, 'year');
    await page.keyboard.press('ArrowUp');
    await expect(field).toHaveValue('');
    await expect(field).toHaveCSS('color', ink);
    await page.keyboard.press('Backspace');
    await expect(field).toHaveCSS('color', muted);
  });

  test('a digit typed into one time part makes every part ink', async ({ page }) => {
    const field = input(page, 'finish');
    const { ink } = await colours(page, field);
    await field.focus();
    await page.keyboard.type('9');
    await expect(field).toHaveValue('');
    await expect(field).toHaveCSS('color', ink);
  });

  for (const [id, label] of [['arrival', 'a complete date'], ['start', 'a complete time'], ['meeting', 'a complete date and time'], ['departure', 'a complete date outside its bounds'], ['early', 'a complete time outside its bounds']]) {
    test(`${label} is ink`, async ({ page }) => {
      const field = input(page, id);
      const { ink } = await colours(page, field);
      await expect(field).toHaveCSS('color', ink);
    });
  }

  test('one date and time part with a value makes every part ink', async ({ page }) => {
    const field = input(page, 'follow-up');
    const { muted, ink } = await colours(page, field);
    await focusPart(page, field, 'year');
    await page.keyboard.press('ArrowUp');
    await expect(field).toHaveValue('');
    await expect(field).toHaveCSS('color', ink);
    await page.keyboard.press('Backspace');
    await expect(field).toHaveCSS('color', muted);
  });

  test('clearing a complete date mutes it', async ({ page }) => {
    const field = input(page, 'arrival');
    const { muted } = await colours(page, field);
    await field.fill('');
    await expect(field).toHaveCSS('color', muted);
  });
});
