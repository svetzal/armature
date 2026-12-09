const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Step list, on the step_list example: a numbered launch
// whose second stage runs (Advance moves it on; the third stage fails when
// reached), and an unnumbered flow with the step the reader is on.
const launch = page => page.locator('#example-launch');
const stage = (page, id) => page.locator(`#example-launch-${id}`);
const flow = (page, id) => page.locator(`#example-signup-${id}`);
const style = (locator, ...names) => locator.evaluate((el, names) => {
  const s = getComputedStyle(el);
  return Object.fromEntries(names.map(name => [name, s.getPropertyValue(name)]));
}, names);
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));
const wordsLeft = locator => locator.evaluate(e => {
  const range = document.createRange();
  range.selectNodeContents(e);
  return range.getBoundingClientRect().left;
});

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=step_list');
});

test.describe('semantics', () => {
  test('an ordered list named by its label, a list item per step', async ({ page }) => {
    expect(await launch(page).evaluate(el => el.tagName)).toBe('OL');
    await expect(page.getByRole('list', { name: 'Launch stages' })).toHaveId('example-launch');
    await expect(launch(page).getByRole('listitem')).toHaveCount(4);
  });

  test('each step reads its number, title, state words, then detail', async ({ page }) => {
    expect(await stage(page, 'copy').textContent()).toMatch(/1\s+Copy the system\s+Done\s+Finished\s+September 26, 2026, 14:05 UTC/);
    expect(await stage(page, 'open').textContent()).toMatch(/4\s+Open to visitors\s+Not started/);
  });

  test('the running step is current, and its words are a polite status', async ({ page }) => {
    await expect(stage(page, 'agent')).toHaveAttribute('aria-current', 'step');
    await expect(launch(page).locator('[aria-current]')).toHaveCount(1);
    await expect(stage(page, 'agent').getByRole('status')).toHaveText('Running');
    await expect(launch(page).getByRole('status')).toHaveCount(1);
  });

  test('in a flow, the step the reader is on is current', async ({ page }) => {
    await expect(flow(page, 'number')).toHaveAttribute('aria-current', 'step');
    await expect(flow(page, 'number')).toContainText('Current');
  });

  test('the icons are hidden; the step list takes no Tab stop', async ({ page }) => {
    for (const icon of await launch(page).locator('.armature-icon').all()) {
      await expect(icon).toHaveAttribute('aria-hidden', 'true');
    }
    await expect(launch(page).locator('a, button, [tabindex]')).toHaveCount(0);
  });
});

test.describe('behaviour', () => {
  test('the application moves the states on, in order, and a failure says why', async ({ page }) => {
    await page.locator('#example-launch-advance').click();
    await expect(stage(page, 'agent')).toContainText('Done');
    await expect(stage(page, 'check')).toContainText('Failed');
    await expect(stage(page, 'check')).toContainText('The address did not answer within 30 seconds.');
    await expect(launch(page).locator('[aria-current]')).toHaveCount(0);
    const titles = await launch(page).locator('.armature-step-title').allTextContents();
    expect(titles).toEqual(['Copy the system', 'Start the agent', 'Check the address', 'Open to visitors']);
  });

  test('a long title wraps instead of widening the list', async ({ page }) => {
    await launch(page).evaluate(el => { el.style.inlineSize = '200px'; });
    const sizes = await stage(page, 'copy').evaluate(el => ({ scroll: el.scrollWidth, client: el.clientWidth }));
    expect(sizes.scroll).toBeLessThanOrEqual(sizes.client);
  });
});

test.describe('appearance', () => {
  test('a step is a row at least the target size: number, title, state, space-2 apart', async ({ page }) => {
    const scope = stage(page, 'open');
    const [row, number, title, state] = await Promise.all([
      scope.locator('.armature-step-row').boundingBox(),
      scope.locator('.armature-step-number').boundingBox(),
      scope.locator('.armature-step-title').boundingBox(),
      scope.locator('.armature-step-state').boundingBox(),
    ]);
    expect(row.height).toBeGreaterThanOrEqual(await px(scope, '--armature-target-size') - 0.5);
    const gap = await px(scope, '--armature-space-2');
    expect(title.x - (number.x + number.width)).toBeCloseTo(gap, 0);
    expect(state.x + state.width).toBeCloseTo(row.x + row.width, 0);
  });

  test('numbers are muted tabular figures at the end of an icon-wide column', async ({ page }) => {
    const number = stage(page, 'copy').locator('.armature-step-number');
    const s = await style(number, 'color', 'font-variant-numeric', 'font-size', 'text-align');
    expect(s.color).toBe(await tokenValue(number, 'color', '--armature-muted'));
    expect(s['font-variant-numeric']).toBe('tabular-nums');
    expect(parseFloat(s['font-size'])).toBe(await px(number, '--armature-text-control'));
    expect((await number.boundingBox()).width).toBeCloseTo(await px(number, '--armature-text-large'), 0);
  });

  test('a current step has an emphasised title and ink state words; others are normal and muted', async ({ page }) => {
    const current = flow(page, 'number');
    const emphasis = await tokenValue(current, 'font-weight', '--armature-weight-emphasis');
    expect((await style(current.locator('.armature-step-title'), 'font-weight'))['font-weight']).toBe(emphasis);
    expect((await style(current.locator('.armature-step-state'), 'color')).color).toBe(await tokenValue(current, 'color', '--armature-ink'));
    const other = flow(page, 'confirm');
    expect((await style(other.locator('.armature-step-title'), 'font-weight'))['font-weight']).toBe(await tokenValue(other, 'font-weight', '--armature-weight-normal'));
    expect((await style(other.locator('.armature-step-state'), 'color')).color).toBe(await tokenValue(other, 'color', '--armature-muted'));
  });

  test('state words line up whether or not the state has an icon', async ({ page }) => {
    const done = await stage(page, 'copy').locator('.armature-step-state > span:not(.armature-icon)').boundingBox();
    const waiting = await stage(page, 'open').locator('.armature-step-state > span:not(.armature-step-icon-space)').boundingBox();
    const doneIcon = await stage(page, 'copy').locator('.armature-step-state .armature-icon').boundingBox();
    const space = await stage(page, 'open').locator('.armature-step-icon-space').boundingBox();
    expect(space.width).toBeCloseTo(doneIcon.width, 0);
    expect(waiting.x - (space.x + space.width)).toBeCloseTo(done.x - (doneIcon.x + doneIcon.width), 0);
  });

  test('a failed step\'s icon and words are error emphasis', async ({ page }) => {
    await page.locator('#example-launch-advance').click();
    const scope = stage(page, 'check');
    await expect(scope).toContainText('Failed');
    const emphasis = await tokenValue(scope, 'color', '--armature-error-emphasis');
    expect((await style(scope.locator('.armature-step-state'), 'color')).color).toBe(emphasis);
    expect((await style(scope.locator('.armature-step-state .armature-icon'), 'color')).color).toBe(emphasis);
  });

  test('a running step shows a turning ring, still with reduced motion', async ({ page }) => {
    const ring = stage(page, 'agent').locator('.armature-spinner-ring');
    await expect(ring).toBeVisible();
    expect(await ring.evaluate(el => getComputedStyle(el).animationName)).toBe('armature-spin');
    await page.emulateMedia({ reducedMotion: 'reduce' });
    expect(await ring.evaluate(el => {
      const s = getComputedStyle(el);
      return s.animationName === 'none' || parseFloat(s.animationDuration) === 0 || s.animationPlayState === 'paused' || s.animationIterationCount === '1';
    })).toBe(true);
  });

  test('the detail is small and muted, indented to the title', async ({ page }) => {
    const detail = stage(page, 'agent').locator('.armature-step-detail');
    const s = await style(detail, 'font-size', 'color');
    expect(parseFloat(s['font-size'])).toBe(await px(detail, '--armature-text-small'));
    expect(s.color).toBe(await tokenValue(detail, 'color', '--armature-muted'));
    expect(await wordsLeft(detail)).toBeCloseTo(await wordsLeft(stage(page, 'agent').locator('.armature-step-title')), 0);
  });

  test('in a right-to-left page the state is on the left of the title', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const [title, state] = [
      await stage(page, 'open').locator('.armature-step-title').boundingBox(),
      await stage(page, 'open').locator('.armature-step-state').boundingBox(),
    ];
    expect(state.x).toBeLessThan(title.x);
  });
});

// Site checks: steps that say their state in their own words. How a site
// takes shape: numbered stages with no state at all.
const check = (page, id) => page.locator(`#example-checks-${id}`);
const shape = (page, id) => page.locator(`#example-stages-${id}`);

test.describe('a step in its own words', () => {
  test('reads its own words in place of the state word', async ({ page }) => {
    await expect(check(page, 'renew').locator('.armature-step-state')).toHaveText('Waiting for attention');
    await expect(check(page, 'backup').locator('.armature-step-state')).toHaveText('Not yet verified');
  });

  test('keeps its state\'s icon and error emphasis', async ({ page }) => {
    const scope = check(page, 'mail');
    await expect(scope.locator('.armature-step-state')).toHaveText('Needs attention');
    await expect(scope.locator('.armature-step-state .armature-icon')).toBeVisible();
    const emphasis = await tokenValue(scope, 'color', '--armature-error-emphasis');
    expect((await style(scope.locator('.armature-step-state'), 'color')).color).toBe(emphasis);
  });

  test('lines its words up with the list\'s other state words', async ({ page }) => {
    const words = locator => locator.locator('.armature-step-state > span:not(.armature-icon):not(.armature-step-icon-space)').boundingBox();
    const [own, plain] = await Promise.all([words(check(page, 'renew')), words(check(page, 'address'))]);
    expect(own.x + own.width).toBeCloseTo(plain.x + plain.width, 0);
  });
});

test.describe('a stage with no state', () => {
  test('shows no state words or marker', async ({ page }) => {
    await expect(page.locator('#example-stages .armature-step-state')).toHaveCount(0);
  });

  test('reads its number and title, then its detail', async ({ page }) => {
    expect(await shape(page, 'describe').textContent()).toMatch(/1\s+Describe the work\s+What you do and where you do it\./);
  });

  test('its title runs to the inline end of the row', async ({ page }) => {
    const scope = shape(page, 'shape');
    const [row, title] = await Promise.all([
      scope.locator('.armature-step-row').boundingBox(),
      scope.locator('.armature-step-title').boundingBox(),
    ]);
    expect(title.x + title.width).toBeCloseTo(row.x + row.width, 0);
  });

  test('marks no step current', async ({ page }) => {
    await expect(page.locator('#example-stages [aria-current]')).toHaveCount(0);
  });
});
