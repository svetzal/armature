const { test, expect, overlayShadow, visitLive, tokenValue } = require('./helpers');

// The date picker example: a "Due date" field in a form whose change event
// the application echoes in a status, today 18 March 2027, and days from
// 5 March to 20 June 2027 enabled.
const field = page => page.locator('#example-due');
const button = page => page.locator('#example-due-open');
const dialog = page => page.locator('#example-due-dialog');
const heading = page => page.locator('#example-due-calendar-heading');
const status = page => page.locator('#example-due-status');
const day = (page, iso) => page.locator(`#example-due-calendar-grid [data-date="${iso}"]`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=date_picker');
});

async function open(page, key = 'Enter') {
  await button(page).focus();
  await page.keyboard.press(key);
  await expect(dialog(page)).toBeVisible();
  // The dialog opens on the next task and the hook then moves focus in.
  await expect(dialog(page).locator(':focus')).toHaveCount(1);
}

test.describe('semantics', () => {
  test('the button named Choose date announces a dialog popup', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Choose date' })).toHaveAttribute('aria-haspopup', 'dialog');
  });

  test('the button is collapsed while the dialog is closed', async ({ page }) => {
    await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
  });

  test('the dialog named Choose date is modal', async ({ page }) => {
    await open(page);
    await expect(page.getByRole('dialog', { name: 'Choose date' })).toHaveAttribute('aria-modal', 'true');
  });

  test('the button is expanded while the dialog is open', async ({ page }) => {
    await open(page);
    await expect(button(page)).toHaveAttribute('aria-expanded', 'true');
  });

  test('the input keeps its native type', async ({ page }) => {
    await expect(field(page)).toHaveAttribute('type', 'date');
  });

  test('the input keeps its native bounds', async ({ page }) => {
    await expect(field(page)).toHaveAttribute('min', '2027-03-05');
    await expect(field(page)).toHaveAttribute('max', '2027-06-20');
  });

  test("the input does not show the browser's picker indicator", async ({ page }) => {
    // The indicator is the "Show date picker" button in Chromium's tree.
    const cdp = await page.context().newCDPSession(page);
    const { nodes } = await cdp.send('Accessibility.getFullAXTree');
    const names = nodes.filter(node => node.role && node.role.value === 'button').map(node => node.name && node.name.value);
    expect(names).toContain('Choose date');
    expect(names).not.toContain('Show date picker');
  });

  test('the input sits at the control height', async ({ page }) => {
    const { height, minHeight } = await field(page).evaluate(el => ({
      height: `${el.getBoundingClientRect().height}px`,
      minHeight: getComputedStyle(el).minHeight,
    }));
    expect(height).toBe(minHeight);
  });

  test('the button is the Tab stop after the input', async ({ page }) => {
    await field(page).focus();
    for (let part = 0; part < 3; part++) await page.keyboard.press('Tab');
    await expect(button(page)).toBeFocused();
  });
});

test.describe('opening', () => {
  for (const key of ['Enter', ' ']) {
    test(`${key === ' ' ? 'Space' : key} opens the dialog with focus on today`, async ({ page }) => {
      await open(page, key);
      await expect(day(page, '2027-03-18')).toBeFocused();
    });
  }

  test.describe('a click on the button', () => {
    test.beforeEach(async ({ page }) => {
      await button(page).click();
      await expect(dialog(page)).toBeVisible();
    });

    test('a click opens the dialog with focus on today', async ({ page }) => {
      await expect(day(page, '2027-03-18')).toBeFocused();
    });

    test('a click opens the dialog below the input', async ({ page }) => {
      const input = await field(page).boundingBox();
      const panel = await dialog(page).boundingBox();
      expect(panel.y).toBeGreaterThanOrEqual(input.y + input.height);
    });

    test('a click opens the dialog aligned to the start of the input', async ({ page }) => {
      const input = await field(page).boundingBox();
      const panel = await dialog(page).boundingBox();
      expect(panel.x).toBeCloseTo(input.x, 0);
    });
  });

  for (const scheme of ['light', 'dark']) {
    test(`the dialog sits the small space below the input in ${scheme}`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme });
      await button(page).click();
      await expect(dialog(page)).toBeVisible();
      const scope = page.locator('#example-due-picker');
      const space = parseFloat(await tokenValue(scope, 'width', '--armature-space-1'));
      const input = await field(page).boundingBox();
      const panel = await dialog(page).boundingBox();
      expect(panel.y - (input.y + input.height)).toBeCloseTo(space, 0);
    });

    test(`the dialog casts the overlay shadow in ${scheme}`, async ({ page }) => {
      await page.emulateMedia({ colorScheme: scheme });
      await button(page).click();
      await expect(dialog(page)).toBeVisible();
      const scope = page.locator('#example-due-picker');
      await expect(dialog(page)).toHaveCSS('box-shadow', await overlayShadow(scope));
    });
  }

  test("the dialog opens with focus on the input's date", async ({ page }) => {
    await field(page).fill('2027-05-09');
    await expect(status(page)).toHaveText('Due: 2027-05-09.');
    await open(page);
    await expect(heading(page)).toHaveText('May 2027');
    await expect(day(page, '2027-05-09')).toBeFocused();
  });
});

test.describe('bounds', () => {
  test.describe('an input date past max', () => {
    test.beforeEach(async ({ page }) => {
      await field(page).fill('2027-09-09');
      await expect(status(page)).toHaveText('Due: 2027-09-09.');
      await open(page);
    });

    test('an input date past max opens the month of max', async ({ page }) => {
      await expect(heading(page)).toHaveText('June 2027');
    });

    test('an input date past max puts focus on max', async ({ page }) => {
      await expect(day(page, '2027-06-20')).toBeFocused();
    });

    test('an input date past max opens with Next month disabled', async ({ page }) => {
      await expect(page.locator('#example-due-calendar-next')).toHaveAttribute('aria-disabled', 'true');
    });
  });

  test('Shift+Page Down in the dialog stops at max', async ({ page }) => {
    await open(page);
    await page.keyboard.press('Shift+PageDown');
    await expect(heading(page)).toHaveText('June 2027');
    await expect(day(page, '2027-06-20')).toBeFocused();
  });
});

test.describe('choosing', () => {
  for (const key of ['Enter', ' ']) {
    test.describe(`${key === ' ' ? 'Space' : key} on a day`, () => {
      test.beforeEach(async ({ page }) => {
        await open(page);
        await page.keyboard.press('ArrowRight');
        await page.keyboard.press(key);
      });

      test(`${key === ' ' ? 'Space' : key} on a day closes the dialog`, async ({ page }) => {
        await expect(dialog(page)).toBeHidden();
      });

      test(`${key === ' ' ? 'Space' : key} on a day fills the input`, async ({ page }) => {
        await expect(field(page)).toHaveValue('2027-03-19');
      });

      test(`${key === ' ' ? 'Space' : key} on a day sends the form its change event`, async ({ page }) => {
        await expect(status(page)).toHaveText('Due: 2027-03-19.');
      });

      test(`${key === ' ' ? 'Space' : key} on a day returns focus to the button`, async ({ page }) => {
        await expect(button(page)).toBeFocused();
      });

      test(`${key === ' ' ? 'Space' : key} on a day collapses the button`, async ({ page }) => {
        await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
      });
    });
  }

  test('the empty input is muted', async ({ page }) => {
    const muted = await tokenValue(field(page).locator('..'), 'color', '--armature-muted');
    await expect(field(page)).toHaveCSS('color', muted);
  });

  test('a chosen date stays ink after the redraw', async ({ page }) => {
    const ink = await tokenValue(field(page).locator('..'), 'color', '--armature-ink');
    await open(page);
    await page.keyboard.press('Enter');
    await expect(status(page)).toHaveText('Due: 2027-03-18.');
    await expect(field(page)).toHaveCSS('color', ink);
  });

  test('a click on a day fills the input', async ({ page }) => {
    await button(page).click();
    await day(page, '2027-03-24').click();
    await expect(dialog(page)).toBeHidden();
    await expect(status(page)).toHaveText('Due: 2027-03-24.');
  });

  test('a disabled day does nothing', async ({ page }) => {
    await open(page);
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('ArrowUp');
    await expect(day(page, '2027-03-04')).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(dialog(page)).toBeVisible();
    await expect(field(page)).toHaveValue('');
  });

  test.describe('Page Down inside the dialog', () => {
    test.beforeEach(async ({ page }) => {
      await open(page);
      await page.keyboard.press('PageDown');
      await expect(heading(page)).toHaveText('April 2027');
    });

    test('Page Down inside the dialog goes to the same day of the next month', async ({ page }) => {
      await expect(day(page, '2027-04-18')).toBeFocused();
    });

    test('Page Down inside the dialog keeps the dialog open', async ({ page }) => {
      await expect(dialog(page)).toBeVisible();
    });

    test('a day in the next month can be chosen', async ({ page }) => {
      await expect(day(page, '2027-04-18')).toBeFocused();
      await page.keyboard.press('Enter');
      await expect(status(page)).toHaveText('Due: 2027-04-18.');
    });
  });
});

test.describe('closing', () => {
  test.describe('Escape', () => {
    test.beforeEach(async ({ page }) => {
      await open(page);
      await page.keyboard.press('ArrowRight');
      await page.keyboard.press('Escape');
    });

    test('Escape closes the dialog', async ({ page }) => {
      await expect(dialog(page)).toBeHidden();
    });

    test('Escape returns focus to the button', async ({ page }) => {
      await expect(button(page)).toBeFocused();
    });

    test('Escape collapses the button', async ({ page }) => {
      await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
    });

    test('Escape leaves the input empty', async ({ page }) => {
      await expect(dialog(page)).toBeHidden();
      await expect(button(page)).toBeFocused();
      await expect(field(page)).toHaveValue('');
    });
  });

  test('a click outside closes it', async ({ page }) => {
    await open(page);
    await page.locator('#example-due-status').click();
    await expect(dialog(page)).toBeHidden();
    await expect(button(page)).toHaveAttribute('aria-expanded', 'false');
  });
});

test.describe('Tab', () => {
  test('Tab wraps inside the dialog', async ({ page }) => {
    await open(page);
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-due-calendar-previous')).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(page.locator('#example-due-calendar-next')).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(day(page, '2027-03-18')).toBeFocused();
  });

  test('Shift+Tab wraps inside the dialog', async ({ page }) => {
    await open(page);
    await page.keyboard.press('Shift+Tab');
    await expect(page.locator('#example-due-calendar-next')).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(page.locator('#example-due-calendar-previous')).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await expect(day(page, '2027-03-18')).toBeFocused();
  });

  test.describe('Enter on Next month inside the dialog', () => {
    test.beforeEach(async ({ page }) => {
      await open(page);
      await page.keyboard.press('Shift+Tab');
      await page.keyboard.press('Enter');
      await expect(heading(page)).toHaveText('April 2027');
    });

    test('Next month keeps focus', async ({ page }) => {
      await expect(page.locator('#example-due-calendar-next')).toBeFocused();
    });

    test('Next month keeps the dialog open', async ({ page }) => {
      await expect(dialog(page)).toBeVisible();
    });
  });
});
