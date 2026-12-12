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
  test('a step list is an ordered list', async ({ page }) => {
    expect(await launch(page).evaluate(el => el.tagName)).toBe('OL');
  });

  test('a step list is named by its label', async ({ page }) => {
    await expect(page.getByRole('list', { name: 'Launch stages' })).toHaveId('example-launch');
  });

  test('each step is a list item', async ({ page }) => {
    await expect(launch(page).getByRole('listitem')).toHaveCount(4);
  });

  test('each step reads in order from its number to its detail', async ({ page }) => {
    expect(await stage(page, 'copy').textContent()).toMatch(/1\s+Copy the system\s+Done\s+Finished\s+September 26, 2026, 14:05 UTC/);
    expect(await stage(page, 'open').textContent()).toMatch(/4\s+Open to visitors\s+Not started/);
  });

  test('only the running step is current', async ({ page }) => {
    await expect(stage(page, 'agent')).toHaveAttribute('aria-current', 'step');
    await expect(launch(page).locator('[aria-current]')).toHaveCount(1);
  });

  test('only the running step\'s words are a polite status', async ({ page }) => {
    await expect(stage(page, 'agent').getByRole('status')).toHaveText('Running');
    await expect(launch(page).getByRole('status')).toHaveCount(1);
  });

  test('the step the reader is on in a flow is current', async ({ page }) => {
    await expect(flow(page, 'number')).toHaveAttribute('aria-current', 'step');
  });

  test('the step the reader is on in a flow says so in words', async ({ page }) => {
    await expect(flow(page, 'number')).toContainText('Current');
  });

  test('the icons are hidden from assistive technology', async ({ page }) => {
    for (const icon of await launch(page).locator('.armature-icon').all()) {
      await expect(icon).toHaveAttribute('aria-hidden', 'true');
    }
  });

  test('a step list takes no Tab stop', async ({ page }) => {
    await expect(launch(page).locator('a, button, [tabindex]')).toHaveCount(0);
  });
});

test.describe('behaviour', () => {
  test.describe('when the application moves the states on', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-launch-advance').click();
      await expect(stage(page, 'check')).toContainText('Failed');
    });

    test('each step shows its new state', async ({ page }) => {
      await expect(stage(page, 'agent')).toContainText('Done');
      await expect(stage(page, 'check')).toContainText('Failed');
    });

    test('a failure says why', async ({ page }) => {
      await expect(stage(page, 'check')).toContainText('The address did not answer within 30 seconds.');
    });

    test('no step is current once none is running', async ({ page }) => {
      await expect(launch(page).locator('[aria-current]')).toHaveCount(0);
    });

    test('the steps keep their order', async ({ page }) => {
      const titles = await launch(page).locator('.armature-step-title').allTextContents();
      expect(titles).toEqual(['Copy the system', 'Start the agent', 'Check the address', 'Open to visitors']);
    });
  });

  test('a long title wraps instead of widening the list', async ({ page }) => {
    await launch(page).evaluate(el => { el.style.inlineSize = '200px'; });
    const sizes = await stage(page, 'copy').evaluate(el => ({ scroll: el.scrollWidth, client: el.clientWidth }));
    expect(sizes.scroll).toBeLessThanOrEqual(sizes.client);
  });
});

test.describe('appearance', () => {
  test('a step\'s row is at least the target size', async ({ page }) => {
    const scope = stage(page, 'open');
    const row = await scope.locator('.armature-step-row').boundingBox();
    expect(row.height).toBeGreaterThanOrEqual(await px(scope, '--armature-target-size') - 0.5);
  });

  test('a step\'s title starts space-2 after its number', async ({ page }) => {
    const scope = stage(page, 'open');
    const [number, title] = await Promise.all([
      scope.locator('.armature-step-number').boundingBox(),
      scope.locator('.armature-step-title').boundingBox(),
    ]);
    const gap = await px(scope, '--armature-space-2');
    expect(title.x - (number.x + number.width)).toBeCloseTo(gap, 0);
  });

  test('a step\'s state sits at the inline end of its row', async ({ page }) => {
    const scope = stage(page, 'open');
    const [row, state] = await Promise.all([
      scope.locator('.armature-step-row').boundingBox(),
      scope.locator('.armature-step-state').boundingBox(),
    ]);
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

  test('a current step has an emphasised title', async ({ page }) => {
    const current = flow(page, 'number');
    const emphasis = await tokenValue(current, 'font-weight', '--armature-weight-emphasis');
    expect((await style(current.locator('.armature-step-title'), 'font-weight'))['font-weight']).toBe(emphasis);
  });

  test('a current step has ink state words', async ({ page }) => {
    const current = flow(page, 'number');
    expect((await style(current.locator('.armature-step-state'), 'color')).color).toBe(await tokenValue(current, 'color', '--armature-ink'));
  });

  test('a step that is not current has a title of normal weight', async ({ page }) => {
    const other = flow(page, 'confirm');
    expect((await style(other.locator('.armature-step-title'), 'font-weight'))['font-weight']).toBe(await tokenValue(other, 'font-weight', '--armature-weight-normal'));
  });

  test('a step that is not current has muted state words', async ({ page }) => {
    const other = flow(page, 'confirm');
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

  for (const { part, selector } of [
    { part: 'words', selector: '.armature-step-state' },
    { part: 'icon', selector: '.armature-step-state .armature-icon' },
  ]) {
    test(`a failed step draws its ${part} in error emphasis`, async ({ page }) => {
      await page.locator('#example-launch-advance').click();
      const scope = stage(page, 'check');
      await expect(scope).toContainText('Failed');
      const emphasis = await tokenValue(scope, 'color', '--armature-error-emphasis');
      expect((await style(scope.locator(selector), 'color')).color).toBe(emphasis);
    });
  }

  test('a running step shows a turning ring', async ({ page }) => {
    const ring = stage(page, 'agent').locator('.armature-spinner-ring');
    await expect(ring).toBeVisible();
    expect(await ring.evaluate(el => getComputedStyle(el).animationName)).toBe('armature-spin');
  });

  test('a running step\'s ring stands still with reduced motion', async ({ page }) => {
    const ring = stage(page, 'agent').locator('.armature-spinner-ring');
    await page.emulateMedia({ reducedMotion: 'reduce' });
    await expect(ring).toBeVisible();
    expect(await ring.evaluate(el => {
      const s = getComputedStyle(el);
      return s.animationName === 'none' || parseFloat(s.animationDuration) === 0 || s.animationPlayState === 'paused' || s.animationIterationCount === '1';
    })).toBe(true);
  });

  test('the detail is small', async ({ page }) => {
    const detail = stage(page, 'agent').locator('.armature-step-detail');
    const s = await style(detail, 'font-size');
    expect(parseFloat(s['font-size'])).toBe(await px(detail, '--armature-text-small'));
  });

  test('the detail is muted', async ({ page }) => {
    const detail = stage(page, 'agent').locator('.armature-step-detail');
    const s = await style(detail, 'color');
    expect(s.color).toBe(await tokenValue(detail, 'color', '--armature-muted'));
  });

  test('the detail is indented to the title', async ({ page }) => {
    const detail = stage(page, 'agent').locator('.armature-step-detail');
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

  test('keeps its state\'s icon', async ({ page }) => {
    const scope = check(page, 'mail');
    await expect(scope.locator('.armature-step-state')).toHaveText('Needs attention');
    await expect(scope.locator('.armature-step-state .armature-icon')).toBeVisible();
  });

  test('keeps its state\'s error emphasis', async ({ page }) => {
    const scope = check(page, 'mail');
    await expect(scope.locator('.armature-step-state')).toHaveText('Needs attention');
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

  test('reads in order from its number to its detail', async ({ page }) => {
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
