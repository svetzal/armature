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

  test('the steps are an ordered list; each reads its title, then its state words', async ({ page }) => {
    await open(page, 'trace');
    const list = page.locator('#example-trace-steps');
    expect(await list.evaluate(el => el.tagName)).toBe('OL');
    await expect(list).toHaveRole('list');
    await expect(list.getByRole('listitem')).toHaveCount(3);
    expect(await step(page, 'invoices').textContent()).toMatch(/Searched the March invoices\s+Done/);
    expect(await step(page, 'bank').textContent()).toMatch(/Checked the bank feed\s+Failed/);
  });

  test('a step with details is a collapsed button that controls them; the icons are hidden', async ({ page }) => {
    await open(page, 'trace');
    const stepButton = page.getByRole('button', { name: 'Checked the bank feed' });
    await expect(stepButton).toHaveAttribute('aria-expanded', 'false');
    await expect(stepButton).toHaveAttribute('aria-controls', 'example-trace-bank-details');
    await expect(page.locator('#example-trace-bank-details')).toHaveCount(0);
    for (const icon of await trace(page).locator('.armature-icon').all()) {
      await expect(icon).toHaveAttribute('aria-hidden', 'true');
    }
  });

  test('a step without details is plain words; a running step\'s words are a polite status', async ({ page }) => {
    await open(page, 'working');
    const steps = page.locator('#example-working-steps');
    await expect(steps.getByRole('button')).toHaveCount(0);
    await expect(steps.getByRole('listitem')).toHaveCount(2);
    const running = page.locator('#example-working-customer').getByRole('status');
    await expect(running).toHaveText('Running');
    await expect(page.locator('#example-working-request').getByRole('status')).toHaveCount(0);
  });

  test('nothing else in a trace is a live region', async ({ page }) => {
    await open(page, 'trace');
    await expect(trace(page).locator('[aria-live], [role=status], [role=alert], [role=log]')).toHaveCount(0);
  });
});

test.describe('keys', () => {
  test('Enter and Space show and hide the steps; focus stays on the button', async ({ page }) => {
    await button(page, 'trace').focus();
    await page.keyboard.press('Enter');
    await expect(button(page, 'trace')).toHaveAttribute('aria-expanded', 'true');
    await expect(page.locator('#example-trace-steps')).toBeVisible();
    await expect(button(page, 'trace')).toBeFocused();
    await page.keyboard.press('Space');
    await expect(button(page, 'trace')).toHaveAttribute('aria-expanded', 'false');
    await expect(page.locator('#example-trace-steps')).toHaveCount(0);
    await expect(button(page, 'trace')).toBeFocused();
  });

  test('while open, Tab moves to each step button, and into a step\'s details while it is open', async ({ page }) => {
    await open(page, 'trace');
    await button(page, 'trace').focus();
    await page.keyboard.press('Tab');
    await expect(button(page, 'trace-invoices')).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(page.locator('#example-trace-invoices-details')).toHaveText('Found 14 invoices; 2 are unpaid.');
    await expect(button(page, 'trace-invoices')).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(button(page, 'trace-quote')).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(button(page, 'trace-bank')).toBeFocused();
    await page.keyboard.press('Shift+Tab');
    await page.keyboard.press('Shift+Tab');
    await page.keyboard.press('Shift+Tab');
    await expect(button(page, 'trace')).toBeFocused();
  });

  test('Space on a step hides its details again; the arrow keys do nothing', async ({ page }) => {
    await open(page, 'trace');
    await open(page, 'trace-quote');
    await button(page, 'trace-quote').focus();
    await page.keyboard.press('ArrowDown');
    await expect(button(page, 'trace-quote')).toBeFocused();
    await page.keyboard.press('Space');
    await expect(button(page, 'trace-quote')).toHaveAttribute('aria-expanded', 'false');
    await expect(page.locator('#example-trace-quote-details')).toHaveCount(0);
  });
});

test.describe('behaviour', () => {
  test('a redraw keeps the trace and its steps open', async ({ page }) => {
    await open(page, 'working');
    await page.locator('#example-trace-next').click();
    await expect(page.locator('#example-working-steps').getByRole('listitem')).toHaveCount(3);
    await expect(button(page, 'working')).toHaveAttribute('aria-expanded', 'true');
  });

  test('the application\'s words follow along, and the steps keep their order', async ({ page }) => {
    await open(page, 'working');
    await expect(button(page, 'working')).toHaveText('Working: Look up the customer');
    await page.locator('#example-trace-next').click();
    await expect(button(page, 'working')).toHaveText('Working: Check the open invoices');
    await expect(page.locator('#example-working-customer')).toContainText('Done');
    for (let n = 0; n < 2; n++) await page.locator('#example-trace-next').click();
    await expect(button(page, 'working')).toHaveText('Worked through 4 steps');
    const titles = await page.locator('#example-working-steps li .armature-trace-title').allTextContents();
    expect(titles.map(t => t.trim())).toEqual(['Read the request', 'Look up the customer', 'Check the open invoices', 'Draft the reply']);
    await expect(page.locator('#example-working-steps').getByRole('status')).toHaveCount(0);
  });

  test('a long title wraps instead of widening the trace', async ({ page }) => {
    await open(page, 'trace');
    await trace(page).evaluate(el => { el.style.inlineSize = '240px'; });
    const sizes = await step(page, 'invoices').evaluate(el => ({ scroll: el.scrollWidth, client: el.clientWidth }));
    expect(sizes.scroll).toBeLessThanOrEqual(sizes.client);
  });
});

test.describe('appearance', () => {
  test('the steps are indented to the trace button\'s words; step words line up with or without details', async ({ page }) => {
    await open(page, 'trace');
    await open(page, 'working');
    const words = el => el.evaluate(e => {
      const range = document.createRange();
      range.selectNodeContents(e);
      return range.getBoundingClientRect().left;
    });
    const traceWords = await words(button(page, 'trace').locator('span'));
    const list = await page.locator('#example-trace-steps > li').first().boundingBox();
    expect(list.x).toBeCloseTo(traceWords, 0);
    const stepWords = await words(button(page, 'trace-invoices').locator('span'));
    const workingWords = await words(button(page, 'working').locator('span'));
    const plainWords = await words(page.locator('#example-working-request .armature-trace-title'));
    expect(plainWords - workingWords).toBeCloseTo(stepWords - traceWords, 0);
  });

  test('a step is a row at least the target size; a step button is the disclosure at normal weight', async ({ page }) => {
    await open(page, 'trace');
    await open(page, 'working');
    const target = await px(trace(page), '--armature-target-size');
    for (const row of [step(page, 'quote'), page.locator('#example-working-request')]) {
      expect((await row.locator('.armature-trace-row').boundingBox()).height).toBeGreaterThanOrEqual(target - 0.5);
    }
    const s = await style(button(page, 'trace-quote'), 'font-weight', 'font-size', 'color', 'min-height');
    expect(s['font-weight']).toBe(await tokenValue(trace(page), 'font-weight', '--armature-weight-normal'));
    expect(parseFloat(s['font-size'])).toBe(await px(trace(page), '--armature-text-control'));
    expect(s.color).toBe(await tokenValue(trace(page), 'color', '--armature-ink'));
    const t = await style(button(page, 'trace'), 'font-weight');
    expect(t['font-weight']).toBe(await tokenValue(trace(page), 'font-weight', '--armature-weight-emphasis'));
  });

  test('the state sits at the inline end, space-2 from the title: an icon, then small muted words, space-control apart', async ({ page }) => {
    await open(page, 'trace');
    const scope = step(page, 'quote');
    const [row, title, state, icon, stateWords] = await Promise.all([
      scope.locator('.armature-trace-row').boundingBox(),
      button(page, 'trace-quote').boundingBox(),
      scope.locator('.armature-trace-state').boundingBox(),
      scope.locator('.armature-trace-state .armature-icon').boundingBox(),
      scope.locator('.armature-trace-state > span:not(.armature-icon)').boundingBox(),
    ]);
    expect(state.x + state.width).toBeCloseTo(row.x + row.width, 0);
    expect(state.x - (title.x + title.width)).toBeCloseTo(await px(scope, '--armature-space-2'), 0);
    expect(stateWords.x - (icon.x + icon.width)).toBeCloseTo(await px(scope, '--armature-space-control'), 0);
    expect(icon.width).toBeCloseTo(await px(scope, '--armature-text-large'), 0);
    const s = await style(scope.locator('.armature-trace-state'), 'font-size', 'color');
    expect(parseFloat(s['font-size'])).toBe(await px(scope, '--armature-text-small'));
    expect(s.color).toBe(await tokenValue(scope, 'color', '--armature-muted'));
  });

  test('a failed step\'s icon and words are error emphasis', async ({ page }) => {
    await open(page, 'trace');
    const scope = step(page, 'bank');
    const emphasis = await tokenValue(scope, 'color', '--armature-error-emphasis');
    expect((await style(scope.locator('.armature-trace-state'), 'color')).color).toBe(emphasis);
    expect((await style(scope.locator('.armature-trace-state .armature-icon'), 'color')).color).toBe(emphasis);
  });

  test('a running step shows a turning ring before its words, still with reduced motion', async ({ page }) => {
    await open(page, 'working');
    const ring = page.locator('#example-working-customer .armature-spinner-ring');
    await expect(ring).toBeVisible();
    expect(await ring.evaluate(el => getComputedStyle(el).animationName)).toBe('armature-spin');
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
    const [title, state] = [await button(page, 'trace-quote').boundingBox(), await step(page, 'quote').locator('.armature-trace-state').boundingBox()];
    expect(state.x).toBeLessThan(title.x);
  });
});
