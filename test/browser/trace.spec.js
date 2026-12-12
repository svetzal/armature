const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Trace, on the trace example: a reply from the
// bookkeeping assistant with a trace of three steps in its note, each with
// details (the last failed), and a trace still working whose steps have no
// details. Next step finishes the running step and starts the next.
const trace = page => page.locator('#example-trace');
const button = (page, id) => page.locator(`#example-${id}-button`);
const step = (page, id) => page.locator(`#example-trace-${id}`);
const style = (locator, ...names) => locator.evaluate((el, names) => {
  const s = getComputedStyle(el);
  return Object.fromEntries(names.map(name => [name, s.getPropertyValue(name)]));
}, names);
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=trace');
});

async function open(page, id) {
  await button(page, id).click();
  await expect(button(page, id)).toHaveAttribute('aria-expanded', 'true');
}

test.describe('semantics', () => {
  test('collapsed by default: a button named by its words that controls the steps', async ({ page }) => {
    const named = page.getByRole('button', { name: 'Worked through 3 steps' });
    await expect(named).toHaveAttribute('aria-expanded', 'false');
    await expect(named).toHaveAttribute('aria-controls', 'example-trace-steps');
    await expect(page.locator('#example-trace-steps')).toHaveCount(0);
  });

  test('the steps are an ordered list', async ({ page }) => {
    await open(page, 'trace');
    const list = page.locator('#example-trace-steps');
    expect(await list.evaluate(el => el.tagName)).toBe('OL');
    await expect(list).toHaveRole('list');
    await expect(list.getByRole('listitem')).toHaveCount(3);
  });

  test('a step reads its title before its state words', async ({ page }) => {
    await open(page, 'trace');
    expect(await step(page, 'invoices').textContent()).toMatch(/Searched the March invoices\s+Done/);
    expect(await step(page, 'bank').textContent()).toMatch(/Checked the bank feed\s+Failed/);
  });

  test('a step with details is a collapsed button', async ({ page }) => {
    await open(page, 'trace');
    await expect(page.getByRole('button', { name: 'Checked the bank feed' })).toHaveAttribute('aria-expanded', 'false');
    await expect(page.locator('#example-trace-bank-details')).toHaveCount(0);
  });

  test('a step button controls its details', async ({ page }) => {
    await open(page, 'trace');
    await expect(page.getByRole('button', { name: 'Checked the bank feed' })).toHaveAttribute('aria-controls', 'example-trace-bank-details');
  });

  test('the icons are hidden from assistive technology', async ({ page }) => {
    await open(page, 'trace');
    await expect(page.locator('#example-trace-steps')).toBeVisible();
    for (const icon of await trace(page).locator('.armature-icon').all()) {
      await expect(icon).toHaveAttribute('aria-hidden', 'true');
    }
  });

  test('a step without details is plain words', async ({ page }) => {
    await open(page, 'working');
    const steps = page.locator('#example-working-steps');
    await expect(steps.getByRole('listitem')).toHaveCount(2);
    await expect(steps.getByRole('button')).toHaveCount(0);
  });

  test('a running step\'s words are a polite status', async ({ page }) => {
    await open(page, 'working');
    const running = page.locator('#example-working-customer').getByRole('status');
    await expect(running).toHaveText('Running');
  });

  test('a finished step\'s words are not a status', async ({ page }) => {
    await open(page, 'working');
    await expect(page.locator('#example-working-request')).toBeVisible();
    await expect(page.locator('#example-working-request').getByRole('status')).toHaveCount(0);
  });

  test('nothing else in a trace is a live region', async ({ page }) => {
    await open(page, 'trace');
    await expect(trace(page).locator('[aria-live], [role=status], [role=alert], [role=log]')).toHaveCount(0);
  });
});

test.describe('keys', () => {
  test.describe('Enter on a collapsed trace', () => {
    test.beforeEach(async ({ page }) => {
      await button(page, 'trace').focus();
      await page.keyboard.press('Enter');
      await expect(button(page, 'trace')).toHaveAttribute('aria-expanded', 'true');
    });

    test('shows the steps', async ({ page }) => {
      await expect(page.locator('#example-trace-steps')).toBeVisible();
    });

    test('keeps focus on the button', async ({ page }) => {
      await expect(page.locator('#example-trace-steps')).toBeVisible();
      await expect(button(page, 'trace')).toBeFocused();
    });
  });

  test.describe('Space on an open trace', () => {
    test.beforeEach(async ({ page }) => {
      await open(page, 'trace');
      await button(page, 'trace').focus();
      await page.keyboard.press('Space');
      await expect(button(page, 'trace')).toHaveAttribute('aria-expanded', 'false');
    });

    test('hides the steps', async ({ page }) => {
      await expect(page.locator('#example-trace-steps')).toHaveCount(0);
    });

    test('keeps focus on the button', async ({ page }) => {
      await expect(page.locator('#example-trace-steps')).toHaveCount(0);
      await expect(button(page, 'trace')).toBeFocused();
    });
  });

  test.describe('while open', () => {
    test.beforeEach(async ({ page }) => {
      await open(page, 'trace');
      await button(page, 'trace').focus();
    });

    test('Tab moves to each step button in turn', async ({ page }) => {
      await page.keyboard.press('Tab');
      await expect(button(page, 'trace-invoices')).toBeFocused();
      await page.keyboard.press('Tab');
      await expect(button(page, 'trace-quote')).toBeFocused();
      await page.keyboard.press('Tab');
      await expect(button(page, 'trace-bank')).toBeFocused();
    });

    test('Shift+Tab moves back through the step buttons to the trace button', async ({ page }) => {
      await button(page, 'trace-bank').focus();
      await page.keyboard.press('Shift+Tab');
      await page.keyboard.press('Shift+Tab');
      await page.keyboard.press('Shift+Tab');
      await expect(button(page, 'trace')).toBeFocused();
    });

    test.describe('Enter on a step', () => {
      test.beforeEach(async ({ page }) => {
        await button(page, 'trace-invoices').focus();
        await page.keyboard.press('Enter');
      });

      test('shows its details', async ({ page }) => {
        await expect(page.locator('#example-trace-invoices-details')).toHaveText('Found 14 invoices; 2 are unpaid.');
      });

      test('keeps focus on its button', async ({ page }) => {
        await expect(page.locator('#example-trace-invoices-details')).toBeVisible();
        await expect(button(page, 'trace-invoices')).toBeFocused();
      });

      test('leaves the next step button one Tab away when its details are plain words', async ({ page }) => {
        await expect(page.locator('#example-trace-invoices-details')).toBeVisible();
        await page.keyboard.press('Tab');
        await expect(button(page, 'trace-quote')).toBeFocused();
      });
    });
  });

  test.describe('on a step with its details open', () => {
    test.beforeEach(async ({ page }) => {
      await open(page, 'trace');
      await open(page, 'trace-quote');
      await button(page, 'trace-quote').focus();
    });

    test('Down does not move focus', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(button(page, 'trace-quote')).toBeFocused();
    });

    test('Space hides its details', async ({ page }) => {
      await page.keyboard.press('Space');
      await expect(button(page, 'trace-quote')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('#example-trace-quote-details')).toHaveCount(0);
    });
  });
});

test.describe('behaviour', () => {
  test('a redraw keeps an open trace open', async ({ page }) => {
    await open(page, 'working');
    await page.locator('#example-trace-next').click();
    await expect(page.locator('#example-working-steps').getByRole('listitem')).toHaveCount(3);
    await expect(button(page, 'working')).toHaveAttribute('aria-expanded', 'true');
  });

  test('the application\'s words follow along', async ({ page }) => {
    await open(page, 'working');
    await expect(button(page, 'working')).toHaveText('Working: Look up the customer');
    await page.locator('#example-trace-next').click();
    await expect(button(page, 'working')).toHaveText('Working: Check the open invoices');
    for (let n = 0; n < 2; n++) await page.locator('#example-trace-next').click();
    await expect(button(page, 'working')).toHaveText('Worked through 4 steps');
  });

  test('a step that finishes reads Done', async ({ page }) => {
    await open(page, 'working');
    await page.locator('#example-trace-next').click();
    await expect(page.locator('#example-working-customer')).toContainText('Done');
  });

  test.describe('once every step has finished', () => {
    test.beforeEach(async ({ page }) => {
      await open(page, 'working');
      for (let n = 0; n < 3; n++) await page.locator('#example-trace-next').click();
      await expect(button(page, 'working')).toHaveText('Worked through 4 steps');
    });

    test('the steps have kept their order', async ({ page }) => {
      const titles = await page.locator('#example-working-steps li .armature-step-title').allTextContents();
      expect(titles.map(t => t.trim())).toEqual(['Read the request', 'Look up the customer', 'Check the open invoices', 'Draft the reply']);
    });

    test('no step is a status', async ({ page }) => {
      await expect(page.locator('#example-working-steps').getByRole('listitem')).toHaveCount(4);
      await expect(page.locator('#example-working-steps').getByRole('status')).toHaveCount(0);
    });
  });

  test('a long title wraps instead of widening the trace', async ({ page }) => {
    await open(page, 'trace');
    await trace(page).evaluate(el => { el.style.inlineSize = '240px'; });
    const sizes = await step(page, 'invoices').evaluate(el => ({ scroll: el.scrollWidth, client: el.clientWidth }));
    expect(sizes.scroll).toBeLessThanOrEqual(sizes.client);
  });
});

test.describe('appearance', () => {
  const wordsStart = el => el.evaluate(e => {
    const range = document.createRange();
    range.selectNodeContents(e);
    return range.getBoundingClientRect().left;
  });

  test('the steps are indented to the trace button\'s words', async ({ page }) => {
    await open(page, 'trace');
    const traceWords = await wordsStart(button(page, 'trace').locator('span'));
    const list = await page.locator('#example-trace-steps > li').first().boundingBox();
    expect(list.x).toBeCloseTo(traceWords, 0);
  });

  test('the words of a step without details line up with those of a step with details', async ({ page }) => {
    await open(page, 'trace');
    await open(page, 'working');
    const traceWords = await wordsStart(button(page, 'trace').locator('span'));
    const stepWords = await wordsStart(button(page, 'trace-invoices').locator('span'));
    const workingWords = await wordsStart(button(page, 'working').locator('span'));
    const plainWords = await wordsStart(page.locator('#example-working-request .armature-step-title'));
    expect(plainWords - workingWords).toBeCloseTo(stepWords - traceWords, 0);
  });

  test('a step is a row at least the target size', async ({ page }) => {
    await open(page, 'trace');
    await open(page, 'working');
    const target = await px(trace(page), '--armature-target-size');
    for (const row of [step(page, 'quote'), page.locator('#example-working-request')]) {
      expect((await row.locator('.armature-step-row').boundingBox()).height).toBeGreaterThanOrEqual(target - 0.5);
    }
  });

  test('a step button is at normal weight', async ({ page }) => {
    await open(page, 'trace');
    const s = await style(button(page, 'trace-quote'), 'font-weight');
    expect(s['font-weight']).toBe(await tokenValue(trace(page), 'font-weight', '--armature-weight-normal'));
  });

  test('a step button is at the control text size', async ({ page }) => {
    await open(page, 'trace');
    const s = await style(button(page, 'trace-quote'), 'font-size');
    expect(parseFloat(s['font-size'])).toBe(await px(trace(page), '--armature-text-control'));
  });

  test('a step button is ink', async ({ page }) => {
    await open(page, 'trace');
    const s = await style(button(page, 'trace-quote'), 'color');
    expect(s.color).toBe(await tokenValue(trace(page), 'color', '--armature-ink'));
  });

  test('the trace button is at emphasis weight', async ({ page }) => {
    await open(page, 'trace');
    const t = await style(button(page, 'trace'), 'font-weight');
    expect(t['font-weight']).toBe(await tokenValue(trace(page), 'font-weight', '--armature-weight-emphasis'));
  });

  test.describe('the state of a step', () => {
    const scope = page => step(page, 'quote');
    const state = page => scope(page).locator('.armature-step-state');
    const icon = page => state(page).locator('.armature-icon');

    test.beforeEach(async ({ page }) => {
      await open(page, 'trace');
    });

    test('sits at the inline end of the row', async ({ page }) => {
      const row = await scope(page).locator('.armature-step-row').boundingBox();
      const box = await state(page).boundingBox();
      expect(box.x + box.width).toBeCloseTo(row.x + row.width, 0);
    });

    test('starts space-2 from the title', async ({ page }) => {
      const title = await button(page, 'trace-quote').boundingBox();
      const box = await state(page).boundingBox();
      expect(box.x - (title.x + title.width)).toBeCloseTo(await px(scope(page), '--armature-space-2'), 0);
    });

    test('has its words space-control after its icon', async ({ page }) => {
      const iconBox = await icon(page).boundingBox();
      const words = await state(page).locator(':scope > span:not(.armature-icon)').boundingBox();
      expect(words.x - (iconBox.x + iconBox.width)).toBeCloseTo(await px(scope(page), '--armature-space-control'), 0);
    });

    test('has an icon text-large wide', async ({ page }) => {
      expect((await icon(page).boundingBox()).width).toBeCloseTo(await px(scope(page), '--armature-text-large'), 0);
    });

    test('is at the small text size', async ({ page }) => {
      const s = await style(state(page), 'font-size');
      expect(parseFloat(s['font-size'])).toBe(await px(scope(page), '--armature-text-small'));
    });

    test('is muted', async ({ page }) => {
      const s = await style(state(page), 'color');
      expect(s.color).toBe(await tokenValue(scope(page), 'color', '--armature-muted'));
    });
  });

  for (const [part, selector] of [['words', '.armature-step-state'], ['icon', '.armature-step-state .armature-icon']]) {
    test(`a failed step has its ${part} in error emphasis`, async ({ page }) => {
      await open(page, 'trace');
      const scope = step(page, 'bank');
      const emphasis = await tokenValue(scope, 'color', '--armature-error-emphasis');
      expect((await style(scope.locator(selector), 'color')).color).toBe(emphasis);
    });
  }

  test('a running step shows a turning ring', async ({ page }) => {
    await open(page, 'working');
    const ring = page.locator('#example-working-customer .armature-spinner-ring');
    await expect(ring).toBeVisible();
    expect(await ring.evaluate(el => getComputedStyle(el).animationName)).toBe('armature-spin');
  });

  test('the ring of a running step is still with reduced motion', async ({ page }) => {
    await open(page, 'working');
    const ring = page.locator('#example-working-customer .armature-spinner-ring');
    await expect(ring).toBeVisible();
    await page.emulateMedia({ reducedMotion: 'reduce' });
    expect(await ring.evaluate(el => {
      const s = getComputedStyle(el);
      return s.animationName === 'none' || parseFloat(s.animationDuration) === 0 || s.animationPlayState === 'paused' || s.animationIterationCount === '1';
    })).toBe(true);
  });

  test('details are small ink words indented to the step\'s words', async ({ page }) => {
    await open(page, 'trace');
    await open(page, 'trace-invoices');
    const details = page.locator('#example-trace-invoices-details');
    const s = await style(details, 'font-size', 'color');
    expect(parseFloat(s['font-size'])).toBe(await px(details, '--armature-text-small'));
    expect(s.color).toBe(await tokenValue(details, 'color', '--armature-ink'));
    const textLeft = await details.locator('p').evaluate(e => {
      const range = document.createRange();
      range.selectNodeContents(e);
      return range.getBoundingClientRect().left;
    });
    const wordsLeft = await button(page, 'trace-invoices').locator('span').evaluate(e => {
      const range = document.createRange();
      range.selectNodeContents(e);
      return range.getBoundingClientRect().left;
    });
    expect(textLeft).toBeCloseTo(wordsLeft, 0);
  });

  test('in a right-to-left page the state is on the left', async ({ page }) => {
    await open(page, 'trace');
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const [title, state] = [await button(page, 'trace-quote').boundingBox(), await step(page, 'quote').locator('.armature-step-state').boundingBox()];
    expect(state.x).toBeLessThan(title.x);
  });
});
