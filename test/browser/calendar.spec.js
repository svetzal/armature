const { test, expect, visitLive, tokenValue } = require('./helpers');

// The calendar example: March 2027, today 18 March, days from 5 March to
// 20 June 2027 enabled, the week starting on Sunday, nothing chosen yet.
const calendar = page => page.locator('#example-calendar');
const previous = page => page.locator('#example-calendar-previous');
const next = page => page.locator('#example-calendar-next');
const heading = page => page.locator('#example-calendar-heading');
const status = page => page.locator('#example-calendar-status');
const day = (page, iso) => page.locator(`#example-calendar-grid [data-date="${iso}"]`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=calendar');
});

async function focusDay(page, iso, ...keys) {
  await day(page, iso).focus();
  for (const key of keys) await page.keyboard.press(key);
}

test.describe('semantics', () => {
  test('a grid labelled by the month heading, which is a polite live region', async ({ page }) => {
    await expect(page.getByRole('grid', { name: 'March 2027' })).toBeVisible();
    await expect(heading(page)).toHaveAttribute('aria-live', 'polite');
  });

  test('the week starts on Sunday, with the full weekday names as abbreviations', async ({ page }) => {
    const headers = page.locator('#example-calendar-grid th');
    await expect(headers).toHaveText(['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']);
    await expect(headers.first()).toHaveAttribute('abbr', 'Sunday');
  });

  test('today is the current date, and days outside the bounds are disabled', async ({ page }) => {
    await expect(day(page, '2027-03-18')).toHaveAttribute('aria-current', 'date');
    await expect(day(page, '2027-03-04')).toHaveAttribute('aria-disabled', 'true');
    await expect(day(page, '2027-03-05')).not.toHaveAttribute('aria-disabled', /.*/);
  });

  test('the adjacent months fill the first and last weeks as hidden numbers, not buttons', async ({ page }) => {
    await expect(day(page, '2027-02-28')).toHaveCount(0);
    await expect(day(page, '2027-04-01')).toHaveCount(0);
    const outside = page.locator('#example-calendar-grid .armature-calendar-outside');
    await expect(outside).toHaveText(['28', '1', '2', '3']);
    for (const cell of await outside.all()) await expect(cell).toHaveAttribute('aria-hidden', 'true');
  });
});

test.describe('Tab', () => {
  test('Previous month, Next month and the grid are three Tab stops, the grid on today', async ({ page }) => {
    await previous(page).focus();
    await page.keyboard.press('Tab');
    await expect(next(page)).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(day(page, '2027-03-18')).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(next(page)).toBeFocused();
  });

  test('the grid is one Tab stop on the selected day once a day is chosen', async ({ page }) => {
    await focusDay(page, '2027-03-18', 'ArrowRight', 'ArrowRight', 'Enter');
    await expect(status(page)).toHaveText('Chosen: 2027-03-20.');
    await next(page).focus();
    await page.keyboard.press('Tab');
    await expect(day(page, '2027-03-20')).toBeFocused();
    await expect(page.locator('#example-calendar-grid [tabindex="0"]')).toHaveCount(1);
  });

  test('in a month without today or a chosen day, the Tab stop is the first enabled day', async ({ page }) => {
    await next(page).click();
    await expect(heading(page)).toHaveText('April 2027');
    await expect(day(page, '2027-04-01')).toHaveAttribute('tabindex', '0');
  });

});

test.describe('arrows', () => {
  for (const [key, target] of [
    ['ArrowRight', '2027-03-19'],
    ['ArrowLeft', '2027-03-17'],
    ['ArrowDown', '2027-03-25'],
    ['ArrowUp', '2027-03-11'],
  ]) {
    test(`${key} from 18 March moves to ${target} and makes it the Tab stop`, async ({ page }) => {
      await focusDay(page, '2027-03-18', key);
      await expect(day(page, target)).toBeFocused();
      await expect(day(page, target)).toHaveAttribute('tabindex', '0');
      await expect(day(page, '2027-03-18')).toHaveAttribute('tabindex', '-1');
    });
  }

  test('a move into the next month shows it and keeps focus on the day', async ({ page }) => {
    await focusDay(page, '2027-03-25', 'ArrowDown');
    await expect(heading(page)).toHaveText('April 2027');
    await expect(day(page, '2027-04-01')).toBeFocused();
    await page.keyboard.press('ArrowLeft');
    await expect(heading(page)).toHaveText('March 2027');
    await expect(day(page, '2027-03-31')).toBeFocused();
  });

  test('a disabled day is reachable', async ({ page }) => {
    await focusDay(page, '2027-03-11', 'ArrowUp');
    await expect(day(page, '2027-03-04')).toBeFocused();
  });
});

test.describe('Home and End', () => {
  test('Home goes to Sunday and End to Saturday of the week', async ({ page }) => {
    await focusDay(page, '2027-03-18', 'Home');
    await expect(day(page, '2027-03-14')).toBeFocused();
    await page.keyboard.press('End');
    await expect(day(page, '2027-03-20')).toBeFocused();
  });

  test('End on the last week moves into the next month', async ({ page }) => {
    await focusDay(page, '2027-03-31', 'End');
    await expect(heading(page)).toHaveText('April 2027');
    await expect(day(page, '2027-04-03')).toBeFocused();
  });
});

test.describe('Page Up and Page Down', () => {
  test('Page Down and Page Up move by a month to the same day', async ({ page }) => {
    await focusDay(page, '2027-03-18', 'PageDown');
    await expect(heading(page)).toHaveText('April 2027');
    await expect(day(page, '2027-04-18')).toBeFocused();
    await page.keyboard.press('PageUp');
    await expect(heading(page)).toHaveText('March 2027');
    await expect(day(page, '2027-03-18')).toBeFocused();
  });

  test('a day the target month lacks goes to its last day', async ({ page }) => {
    await focusDay(page, '2027-03-31', 'PageDown');
    await expect(day(page, '2027-04-30')).toBeFocused();
    await page.keyboard.press('PageDown');
    await page.keyboard.press('PageDown');
    await expect(heading(page)).toHaveText('June 2027');
    await expect(day(page, '2027-06-30')).toBeFocused();
    await expect(day(page, '2027-06-30')).toHaveAttribute('aria-disabled', 'true');
  });
});

test.describe('quick presses', () => {
  test('two Page Downs pressed before the next month arrives move two months', async ({ page }) => {
    await focusDay(page, '2027-03-18');
    await page.keyboard.press('PageDown');
    await page.keyboard.press('PageDown');
    await expect(heading(page)).toHaveText('May 2027');
    await expect(day(page, '2027-05-18')).toBeFocused();
  });
});

test.describe('choosing', () => {
  for (const key of ['Enter', ' ']) {
    test(`${key === ' ' ? 'Space' : key} chooses the focused day and keeps focus on it`, async ({ page }) => {
      await focusDay(page, '2027-03-18', 'ArrowRight', key);
      await expect(status(page)).toHaveText('Chosen: 2027-03-19.');
      await expect(day(page, '2027-03-19')).toBeFocused();
      await expect(day(page, '2027-03-19').locator('xpath=..')).toHaveAttribute('aria-selected', 'true');
    });

    test(`${key === ' ' ? 'Space' : key} on a disabled day does nothing`, async ({ page }) => {
      await focusDay(page, '2027-03-04', key);
      await expect(day(page, '2027-03-04')).toBeFocused();
      await expect(status(page)).toHaveText('No day chosen yet.');
    });
  }

  test('a click chooses an enabled day', async ({ page }) => {
    await day(page, '2027-03-22').click();
    await expect(status(page)).toHaveText('Chosen: 2027-03-22.');
  });

  test('a click on a disabled day does nothing', async ({ page }) => {
    await day(page, '2027-03-04').click({ force: true });
    await expect(status(page)).toHaveText('No day chosen yet.');
  });
});

test.describe('month buttons', () => {
  for (const key of ['Enter', ' ']) {
    test(`${key === ' ' ? 'Space' : key} on a month button shows that month and keeps focus`, async ({ page }) => {
      await next(page).focus();
      await page.keyboard.press(key);
      await expect(heading(page)).toHaveText('April 2027');
      await expect(next(page)).toBeFocused();
      await previous(page).focus();
      await page.keyboard.press(key);
      await expect(heading(page)).toHaveText('March 2027');
      await expect(previous(page)).toBeFocused();
    });
  }

});

// March 2027 holds min, 5 March; June 2027 holds max, 20 June.
async function showJune(page) {
  for (const month of ['April 2027', 'May 2027', 'June 2027']) {
    await next(page).click();
    await expect(heading(page)).toHaveText(month);
  }
}

test.describe('month buttons at the bounds', () => {
  test('in the month of min, Previous month is disabled and Next month is not', async ({ page }) => {
    await expect(previous(page)).toHaveAttribute('aria-disabled', 'true');
    await expect(next(page)).not.toHaveAttribute('aria-disabled', /.*/);
  });

  test('in the month of max, Next month is disabled and Previous month is not', async ({ page }) => {
    await showJune(page);
    await expect(next(page)).toHaveAttribute('aria-disabled', 'true');
    await expect(previous(page)).not.toHaveAttribute('aria-disabled', /.*/);
  });

  test('between the bounds, neither is disabled', async ({ page }) => {
    await next(page).click();
    await expect(heading(page)).toHaveText('April 2027');
    await expect(previous(page)).not.toHaveAttribute('aria-disabled', /.*/);
    await expect(next(page)).not.toHaveAttribute('aria-disabled', /.*/);
  });

  test('a disabled month button is a Tab stop', async ({ page }) => {
    await next(page).focus();
    await page.keyboard.press('Shift+Tab');
    await expect(previous(page)).toBeFocused();
  });

  for (const key of ['Enter', ' ']) {
    test(`${key === ' ' ? 'Space' : key} on a disabled month button does nothing`, async ({ page }) => {
      await previous(page).focus();
      await page.keyboard.press(key);
      await expect(heading(page)).toHaveText('March 2027');
      await expect(previous(page)).toBeFocused();
      await showJune(page);
      await next(page).focus();
      await page.keyboard.press(key);
      await expect(heading(page)).toHaveText('June 2027');
      await expect(next(page)).toBeFocused();
    });
  }

  test('a click on a disabled month button does nothing', async ({ page }) => {
    await previous(page).click({ force: true });
    await expect(heading(page)).toHaveText('March 2027');
  });

  test('focus stays on the button that becomes disabled', async ({ page }) => {
    await next(page).click();
    await next(page).click();
    await expect(heading(page)).toHaveText('May 2027');
    await next(page).focus();
    await page.keyboard.press('Enter');
    await expect(heading(page)).toHaveText('June 2027');
    await expect(next(page)).toHaveAttribute('aria-disabled', 'true');
    await expect(next(page)).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await page.keyboard.press('Enter');
    await expect(heading(page)).toHaveText('May 2027');
    await previous(page).click();
    await expect(heading(page)).toHaveText('April 2027');
    await previous(page).focus();
    await page.keyboard.press('Enter');
    await expect(heading(page)).toHaveText('March 2027');
    await expect(previous(page)).toHaveAttribute('aria-disabled', 'true');
    await expect(previous(page)).toBeFocused();
  });

  test('a disabled month button looks like a disabled pagination button', async ({ page }) => {
    const muted = await tokenValue(calendar(page), 'color', '--armature-muted');
    const style = await previous(page).evaluate(el => {
      const computed = getComputedStyle(el);
      return { border: computed.borderTopStyle, words: computed.color, cursor: computed.cursor };
    });
    expect(style).toEqual({ border: 'dashed', words: muted, cursor: 'not-allowed' });
  });
});

test.describe('keys at the bounds', () => {
  test('Page Up in the month of min goes to min', async ({ page }) => {
    await focusDay(page, '2027-03-18', 'PageUp');
    await expect(heading(page)).toHaveText('March 2027');
    await expect(day(page, '2027-03-05')).toBeFocused();
  });

  test('Shift+Page Up goes no earlier than min, in its month', async ({ page }) => {
    await showJune(page);
    await focusDay(page, '2027-06-18', 'Shift+PageUp');
    await expect(heading(page)).toHaveText('March 2027');
    await expect(day(page, '2027-03-05')).toBeFocused();
  });

  test('Page Down in the month of max goes to max', async ({ page }) => {
    await showJune(page);
    await focusDay(page, '2027-06-18', 'PageDown');
    await expect(heading(page)).toHaveText('June 2027');
    await expect(day(page, '2027-06-20')).toBeFocused();
  });

  test('Shift+Page Down goes no later than max, in its month', async ({ page }) => {
    await focusDay(page, '2027-03-18', 'Shift+PageDown');
    await expect(heading(page)).toHaveText('June 2027');
    await expect(day(page, '2027-06-20')).toBeFocused();
  });

  test('Page Up into the month of min keeps the same day, disabled but reachable', async ({ page }) => {
    await next(page).click();
    await expect(heading(page)).toHaveText('April 2027');
    await focusDay(page, '2027-04-02', 'PageUp');
    await expect(heading(page)).toHaveText('March 2027');
    await expect(day(page, '2027-03-02')).toBeFocused();
    await expect(day(page, '2027-03-02')).toHaveAttribute('aria-disabled', 'true');
  });

  // 1 March 2027 is a Monday; 30 June 2027 is a Wednesday.
  for (const [key, from, label] of [
    ['ArrowLeft', '2027-03-01', 'Left on 1 March'],
    ['ArrowUp', '2027-03-03', 'Up on 3 March'],
    ['Home', '2027-03-01', 'Home on 1 March'],
  ]) {
    test(`${label} does nothing, as February has no day in the bounds`, async ({ page }) => {
      await focusDay(page, from, key);
      await expect(heading(page)).toHaveText('March 2027');
      await expect(day(page, from)).toBeFocused();
    });
  }

  for (const [key, from, label] of [
    ['ArrowRight', '2027-06-30', 'Right on 30 June'],
    ['ArrowDown', '2027-06-28', 'Down on 28 June'],
    ['End', '2027-06-30', 'End on 30 June'],
  ]) {
    test(`${label} does nothing, as July has no day in the bounds`, async ({ page }) => {
      await showJune(page);
      await focusDay(page, from, key);
      await expect(heading(page)).toHaveText('June 2027');
      await expect(day(page, from)).toBeFocused();
    });
  }

  test('two quick Page Ups that reach the bound stop at min', async ({ page }) => {
    await next(page).click();
    await expect(heading(page)).toHaveText('April 2027');
    await focusDay(page, '2027-04-18');
    await page.keyboard.press('PageUp');
    await page.keyboard.press('PageUp');
    await expect(heading(page)).toHaveText('March 2027');
    await expect(day(page, '2027-03-05')).toBeFocused();
  });

  test('two quick Page Downs that reach the bound stop at max', async ({ page }) => {
    await next(page).click();
    await next(page).click();
    await expect(heading(page)).toHaveText('May 2027');
    await focusDay(page, '2027-05-18');
    await page.keyboard.press('PageDown');
    await page.keyboard.press('PageDown');
    await expect(heading(page)).toHaveText('June 2027');
    await expect(day(page, '2027-06-20')).toBeFocused();
  });
});

test.describe('appearance', () => {
  test('a day is a square cell at least the target size', async ({ page }) => {
    const box = await day(page, '2027-03-10').boundingBox();
    expect(box.width).toBeCloseTo(box.height, 0);
    expect(box.width).toBeGreaterThanOrEqual(24);
  });

  test('today has an inset ring in the selected cue', async ({ page }) => {
    const cue = await tokenValue(calendar(page), 'color', '--armature-selected-cue');
    const shadow = await day(page, '2027-03-18').evaluate(el => getComputedStyle(el).boxShadow);
    expect(shadow).toContain('inset');
    expect(shadow).toContain(cue);
  });

  test('the selected day has the accent fill and on-accent words', async ({ page }) => {
    await focusDay(page, '2027-03-19', 'Enter');
    await expect(status(page)).toHaveText('Chosen: 2027-03-19.');
    await page.mouse.move(0, 0);
    const accent = await tokenValue(calendar(page), 'background-color', '--armature-accent');
    const onAccent = await tokenValue(calendar(page), 'color', '--armature-on-accent');
    const style = await day(page, '2027-03-19').evaluate(el => ({ fill: getComputedStyle(el).backgroundColor, words: getComputedStyle(el).color }));
    expect(style).toEqual({ fill: accent, words: onAccent });
  });

  test('a disabled day is muted with a line through it', async ({ page }) => {
    const muted = await tokenValue(calendar(page), 'color', '--armature-muted');
    const style = await day(page, '2027-03-04').evaluate(el => ({ words: getComputedStyle(el).color, line: getComputedStyle(el).textDecorationLine, cursor: getComputedStyle(el).cursor }));
    expect(style).toEqual({ words: muted, line: 'line-through', cursor: 'not-allowed' });
  });

  test('the focus ring is drawn inside the cell', async ({ page }) => {
    await focusDay(page, '2027-03-18', 'ArrowRight');
    const offset = await day(page, '2027-03-19').evaluate(el => parseFloat(getComputedStyle(el).outlineOffset));
    expect(offset).toBeLessThan(0);
  });
});
