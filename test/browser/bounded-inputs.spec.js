const { test, expect, visitLive, tokenValue } = require('./helpers');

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
  for (const [id, name, kind] of [['seats', 'Seats, 1 to 10 in threes', 'number'], ['departure', 'Departure, 2027 to 2029', 'date'], ['early', 'Early start, 09:00 to 17:00', 'time']]) {
    test.describe(kind, () => {
      test.beforeEach(async ({ page }) => {
        expect(await input(page, id).evaluate(el => el.validity.rangeUnderflow || el.validity.rangeOverflow)).toBe(true);
      });

      test(`a ${kind} outside its bounds is invalid for assistive technology`, async ({ page }) => {
        expect(await invalidForAssistiveTechnology(page, name)).toBe('true');
      });

      test(`a ${kind} outside its bounds has no aria-invalid attribute`, async ({ page }) => {
        await expect(input(page, id)).not.toHaveAttribute('aria-invalid', /.*/);
      });

      test(`a ${kind} outside its bounds has no error border`, async ({ page }) => {
        const borders = await input(page, id).evaluate(el => {
          const valid = document.getElementById('example-input-guests');
          return { outside: getComputedStyle(el).borderTopColor, inside: getComputedStyle(valid).borderTopColor };
        });
        expect(borders.outside).toBe(borders.inside);
      });
    });
  }

  test('a value inside its bounds is valid for assistive technology', async ({ page }) => {
    expect(await invalidForAssistiveTechnology(page, 'Guests, 1 to 10 in threes')).toBe('false');
  });
});

test.describe('number', () => {
  // The guests start at 4, in threes from a min of 1 to a max of 10.
  test('Up steps by the step counted from min', async ({ page }) => {
    const guests = input(page, 'guests');
    await guests.focus();
    expect(await press(page, guests, ['ArrowUp', 'ArrowUp'])).toEqual(['7', '10']);
  });

  test('Up stays at max', async ({ page }) => {
    const guests = input(page, 'guests');
    await guests.focus();
    expect(await press(page, guests, ['ArrowUp', 'ArrowUp', 'ArrowUp'])).toEqual(['7', '10', '10']);
  });

  test('Down steps by the step counted from min', async ({ page }) => {
    const guests = input(page, 'guests');
    await guests.focus();
    await press(page, guests, ['ArrowUp', 'ArrowUp']);
    expect(await press(page, guests, ['ArrowDown', 'ArrowDown', 'ArrowDown'])).toEqual(['7', '4', '1']);
  });

  test('Down stays at min', async ({ page }) => {
    const guests = input(page, 'guests');
    await guests.focus();
    expect(await press(page, guests, ['ArrowDown', 'ArrowDown'])).toEqual(['1', '1']);
  });

  test('Up does nothing above the bounds', async ({ page }) => {
    const seats = input(page, 'seats');
    await seats.focus();
    expect(await press(page, seats, ['ArrowUp'])).toEqual(['12']);
  });

  test('Down from above the bounds goes to the nearest allowed value', async ({ page }) => {
    const seats = input(page, 'seats');
    await seats.focus();
    expect(await press(page, seats, ['ArrowDown', 'ArrowDown'])).toEqual(['10', '7']);
  });

  test('Down does nothing below the bounds', async ({ page }) => {
    const seats = input(page, 'seats');
    await seats.fill('-2');
    expect(await press(page, seats, ['ArrowDown'])).toEqual(['-2']);
  });

  test('Up from below the bounds goes to the nearest allowed value', async ({ page }) => {
    const seats = input(page, 'seats');
    await seats.fill('-2');
    expect(await press(page, seats, ['ArrowUp'])).toEqual(['1']);
  });
});

test.describe('date', () => {
  // 2028-03-15, stepped up by one in the named part.
  const steppedUp = { year: '2029-03-15', month: '2028-04-15', day: '2028-03-16' };

  for (const part of ['year', 'month', 'day']) {
    test(`Up steps the focused ${part} up by one`, async ({ page }) => {
      const arrival = input(page, 'arrival');
      await focusPart(page, arrival, part);
      expect(await press(page, arrival, ['ArrowUp'])).toEqual([steppedUp[part]]);
    });

    test(`Down steps the focused ${part} down by one`, async ({ page }) => {
      const arrival = input(page, 'arrival');
      await focusPart(page, arrival, part);
      await press(page, arrival, ['ArrowUp']);
      expect(await press(page, arrival, ['ArrowDown'])).toEqual(['2028-03-15']);
    });
  }

  test('Tab moves to the next part', async ({ page }) => {
    const arrival = input(page, 'arrival');
    const order = await datePartOrder(page);
    await arrival.focus();
    expect(await press(page, arrival, ['ArrowUp', 'ArrowDown'])).toEqual([steppedUp[order[0]], '2028-03-15']);
    await page.keyboard.press('Tab');
    expect(await press(page, arrival, ['ArrowUp', 'ArrowDown'])).toEqual([steppedUp[order[1]], '2028-03-15']);
    await page.keyboard.press('Tab');
    expect(await press(page, arrival, ['ArrowUp', 'ArrowDown'])).toEqual([steppedUp[order[2]], '2028-03-15']);
  });

  test('Shift+Tab moves to the previous part', async ({ page }) => {
    const arrival = input(page, 'arrival');
    const order = await datePartOrder(page);
    await focusPart(page, arrival, order[2]);
    await page.keyboard.press('Shift+Tab');
    expect(await press(page, arrival, ['ArrowUp'])).toEqual([steppedUp[order[1]]]);
  });

  test('the year wraps within the years from min to max', async ({ page }) => {
    const arrival = input(page, 'arrival');
    await focusYear(page, arrival);
    expect(await press(page, arrival, ['ArrowUp', 'ArrowUp', 'ArrowDown'])).toEqual(['2029-03-15', '2027-03-15', '2029-03-15']);
  });

  for (const [year, direction, bound, stepped] of [
    ['2026', 'Up', 'min', '2027'],
    ['2026', 'Down', 'max', '2029'],
    ['2031', 'Up', 'min', '2027'],
    ['2031', 'Down', 'max', '2029'],
  ]) {
    test(`${direction} from ${year} goes to the year of ${bound}`, async ({ page }) => {
      const departure = input(page, 'departure');
      await departure.evaluate((el, value) => { el.value = value; }, `${year}-12-31`);
      await focusYear(page, departure);
      expect(await press(page, departure, [`Arrow${direction}`])).toEqual([`${stepped}-12-31`]);
    });
  }

  test('Up on the month of a date before min leaves the date before min', async ({ page }) => {
    const departure = input(page, 'departure');
    await focusPart(page, departure, 'month');
    expect(await press(page, departure, ['ArrowUp'])).toEqual(['2026-01-31']);
    expect(await departure.evaluate(el => el.validity.rangeUnderflow)).toBe(true);
  });
});

test.describe('time', () => {
  test('Up steps the focused hour up by one', async ({ page }) => {
    const start = input(page, 'start');
    await start.focus();
    expect(await press(page, start, ['ArrowUp'])).toEqual(['11:30']);
  });

  test('Down steps the focused hour down by one', async ({ page }) => {
    const start = input(page, 'start');
    await start.focus();
    await press(page, start, ['ArrowUp']);
    expect(await press(page, start, ['ArrowDown'])).toEqual(['10:30']);
  });

  test('Tab moves from the hour to the minute', async ({ page }) => {
    const start = input(page, 'start');
    await start.focus();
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

  async function partCount(page, locator) {
    const found = await controls(page, locator);
    const parts = found.filter(([role]) => role === 'spinbutton').length;
    expect(parts).toBeGreaterThan(1);
    return parts;
  }

  for (const [id, kind] of [['arrival', 'date'], ['start', 'time'], ['meeting', 'datetime-local']]) {
    test(`a ${kind} input has no picker indicator`, async ({ page }) => {
      const found = await controls(page, input(page, id));
      expect(found.length).toBeGreaterThan(1);
      expect(found.filter(([role]) => role === 'button')).toEqual([]);
    });

    test(`Tab leaves a ${kind} input after its last part`, async ({ page }) => {
      const field = input(page, id);
      const parts = await partCount(page, field);
      await field.focus();
      for (let index = 1; index < parts; index++) {
        await page.keyboard.press('Tab');
        await expect(field).toBeFocused();
      }
      await page.keyboard.press('Tab');
      await expect(field).not.toBeFocused();
    });

    test(`Shift+Tab leaves a ${kind} input before its first part`, async ({ page }) => {
      const field = input(page, id);
      const parts = await partCount(page, field);
      await field.focus();
      for (let index = 0; index < parts; index++) await page.keyboard.press('Tab');
      await expect(field).not.toBeFocused();
      await page.keyboard.press('Shift+Tab');
      await expect(field).toBeFocused();
      for (let index = 1; index < parts; index++) await page.keyboard.press('Shift+Tab');
      await expect(field).toBeFocused();
      await page.keyboard.press('Shift+Tab');
      await expect(field).not.toBeFocused();
    });
  }

  test.describe('on a touch device', () => {
    test.use({ hasTouch: true, isMobile: true, viewport: { width: 390, height: 844 } });

    test.beforeEach(async ({ page }) => {
      const field = input(page, 'arrival');
      await field.evaluate(el => {
        window.tapped = [];
        el.addEventListener('click', event => {
          window.tapped.push(event.defaultPrevented ? 'prevented' : 'click');
          try { el.showPicker(); window.tapped.push('picker'); } catch (error) { window.tapped.push(error.name); }
        });
      });
      await field.tap();
    });

    test('a tap on a date input still focuses it', async ({ page }) => {
      await expect(input(page, 'arrival')).toBeFocused();
    });

    test('a tap on a date input leaves the platform picker reachable', async ({ page }) => {
      await expect(input(page, 'arrival')).toBeFocused();
      expect(await page.evaluate(() => window.tapped)).toEqual(['click', 'picker']);
    });
  });
});

test.describe('height', () => {
  // A text input sits at its minimum height, the control height.
  test('a text input is as tall as its minimum height', async ({ page }) => {
    const text = await page.locator('#example-input').evaluate(el => el.getBoundingClientRect().height);
    expect(`${text}px`).toBe(await page.locator('#example-input').evaluate(el => getComputedStyle(el).minHeight));
  });

  for (const [kind, ids] of [
    ['number', ['guests', 'seats']],
    ['date', ['arrival', 'departure']],
    ['time', ['start', 'early']],
    ['datetime-local', ['meeting', 'follow-up']],
  ]) {
    test(`a ${kind} input is as tall as a text input`, async ({ page }) => {
      const text = await page.locator('#example-input').evaluate(el => el.getBoundingClientRect().height);
      for (const id of ids) {
        expect(await input(page, id).evaluate(el => el.getBoundingClientRect().height)).toBe(text);
      }
    });
  }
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

  for (const [id, kind] of [['return', 'date'], ['finish', 'time'], ['follow-up', 'datetime-local']]) {
    test(`an empty ${kind} input is muted`, async ({ page }) => {
      const field = input(page, id);
      const { muted, ink } = await colours(page, field);
      expect(muted).not.toBe(ink);
      await expect(field).toHaveValue('');
      await expect(field).toHaveCSS('color', muted);
    });
  }

  for (const [id, kind] of [['return', 'date'], ['follow-up', 'datetime-local']]) {
    test(`one ${kind} part with a value makes every part ink`, async ({ page }) => {
      const field = input(page, id);
      const { ink } = await colours(page, field);
      await focusPart(page, field, 'year');
      await page.keyboard.press('ArrowUp');
      await expect(field).toHaveValue('');
      await expect(field).toHaveCSS('color', ink);
    });

    test(`emptying the only ${kind} part with a value mutes every part`, async ({ page }) => {
      const field = input(page, id);
      const { muted, ink } = await colours(page, field);
      await focusPart(page, field, 'year');
      await page.keyboard.press('ArrowUp');
      await expect(field).toHaveCSS('color', ink);
      await page.keyboard.press('Backspace');
      await expect(field).toHaveCSS('color', muted);
    });
  }

  test('a digit typed into one time part makes every part ink', async ({ page }) => {
    const field = input(page, 'finish');
    const { ink } = await colours(page, field);
    await field.focus();
    await page.keyboard.type('9');
    await expect(field).toHaveValue('');
    await expect(field).toHaveCSS('color', ink);
  });

  for (const [id, label] of [['arrival', 'a complete date'], ['start', 'a complete time'], ['meeting', 'a complete datetime-local value'], ['departure', 'a complete date outside its bounds'], ['early', 'a complete time outside its bounds']]) {
    test(`${label} is ink`, async ({ page }) => {
      const field = input(page, id);
      const { ink } = await colours(page, field);
      await expect(field).toHaveCSS('color', ink);
    });
  }

  test('clearing a complete date mutes it', async ({ page }) => {
    const field = input(page, 'arrival');
    const { muted } = await colours(page, field);
    await field.fill('');
    await expect(field).toHaveCSS('color', muted);
  });
});
