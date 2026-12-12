const { test, expect, visitLive } = require('./helpers');

// The button example: Export records and Export as CSV are busy from a click
// on Export records until Finish export.
const exportButton = page => page.locator('#example-export');
const secondary = page => page.locator('#example-export-secondary');
const finish = page => page.getByRole('button', { name: 'Finish export' });
const status = page => page.locator('#example-export-status');

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=button');
});

async function startExport(page) {
  await exportButton(page).focus();
  await page.keyboard.press('Enter');
  await expect(exportButton(page)).toHaveAttribute('aria-busy', 'true');
}

async function look(locator) {
  return locator.evaluate(el => {
    const box = el.getBoundingClientRect();
    const style = getComputedStyle(el);
    return { width: box.width, height: box.height, background: style.backgroundColor, color: style.color, border: style.borderStyle };
  });
}

test('Enter on the button starts the action', async ({ page }) => {
  await startExport(page);
  await expect(status(page)).toHaveText('Exporting… Exports started: 1.');
});

test('a busy button is marked disabled', async ({ page }) => {
  await startExport(page);
  await expect(exportButton(page)).toHaveAttribute('aria-disabled', 'true');
});

test('a button that turns busy keeps focus', async ({ page }) => {
  await startExport(page);
  await expect(exportButton(page)).toBeFocused();
});

test('Space on the button starts the action too', async ({ page }) => {
  await exportButton(page).focus();
  await page.keyboard.press('Space');
  await expect(exportButton(page)).toHaveAttribute('aria-busy', 'true');
  await expect(exportButton(page)).toBeFocused();
});

test('a busy button keeps its name', async ({ page }) => {
  await startExport(page);
  await expect(exportButton(page)).toHaveAccessibleName('Export records');
  await expect(secondary(page)).toHaveAccessibleName('Export as CSV');
});

test('a busy button keeps its size', async ({ page }) => {
  const before = await look(exportButton(page));
  const beforeSecondary = await look(secondary(page));
  await startExport(page);
  const after = await look(exportButton(page));
  const afterSecondary = await look(secondary(page));
  expect(after.width).toBeCloseTo(before.width, 0);
  expect(after.height).toBeCloseTo(before.height, 0);
  expect(afterSecondary.width).toBeCloseTo(beforeSecondary.width, 0);
});

test('a busy button keeps its variant colours', async ({ page }) => {
  const before = await look(exportButton(page));
  const beforeSecondary = await look(secondary(page));
  await startExport(page);
  const after = await look(exportButton(page));
  const afterSecondary = await look(secondary(page));
  expect(after).toMatchObject({ background: before.background, color: before.color, border: 'solid' });
  expect(afterSecondary).toMatchObject({ background: beforeSecondary.background, color: beforeSecondary.color });
});

test('a busy button hides its words without giving up their space', async ({ page }) => {
  await startExport(page);
  const drawn = await exportButton(page).evaluate(el => {
    const words = el.querySelector('.armature-button-words');
    return { opacity: getComputedStyle(words).opacity, wordsWidth: words.getBoundingClientRect().width };
  });
  expect(drawn.opacity).toBe('0');
  expect(drawn.wordsWidth).toBeGreaterThan(0);
});

test('a busy button turns a spinner once a second', async ({ page }) => {
  await startExport(page);
  const drawn = await exportButton(page).evaluate(el => {
    const ring = getComputedStyle(el, '::after');
    return { content: ring.content, animation: ring.animationName, duration: ring.animationDuration };
  });
  expect(drawn.content).toBe('""');
  expect(drawn.animation).toBe('armature-spin');
  expect(drawn.duration).toBe('1s');
});

test('a busy button draws its spinner in its own colour', async ({ page }) => {
  await startExport(page);
  const drawn = await exportButton(page).evaluate(el => ({
    ringColour: getComputedStyle(el, '::after').borderTopColor,
    colour: getComputedStyle(el).color
  }));
  expect(drawn.ringColour).toBe(drawn.colour);
});

test('a busy button shows the not-allowed cursor', async ({ page }) => {
  await startExport(page);
  const cursor = await exportButton(page).evaluate(el => getComputedStyle(el).cursor);
  expect(cursor).toBe('not-allowed');
});

for (const [action, act] of [
  ['Enter', page => page.keyboard.press('Enter')],
  ['Space', page => page.keyboard.press('Space')],
  ['a click', page => exportButton(page).click({ force: true })],
]) {
  test(`${action} on a busy button does nothing`, async ({ page }) => {
    await startExport(page);
    await act(page);
    await expect(exportButton(page)).toHaveAttribute('aria-busy', 'true');
    await expect(exportButton(page)).toBeFocused();
    await expect(status(page)).toHaveText('Exporting… Exports started: 1.');
    await finish(page).click();
    await expect(status(page)).toHaveText('Exports finished: 1.');
  });
}

test('a busy button stays a Tab stop', async ({ page }) => {
  await startExport(page);
  await page.keyboard.press('Tab');
  await expect(secondary(page)).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(finish(page)).toBeFocused();
  await page.keyboard.press('Shift+Tab');
  await page.keyboard.press('Shift+Tab');
  await expect(exportButton(page)).toBeFocused();
});

test('when the action ends the button is ready again', async ({ page }) => {
  await startExport(page);
  await finish(page).focus();
  await page.keyboard.press('Enter');
  await expect(exportButton(page)).not.toHaveAttribute('aria-busy', /.*/);
  await expect(exportButton(page)).not.toHaveAttribute('aria-disabled', /.*/);
  await expect(finish(page)).toBeDisabled();
  await expect(status(page)).toHaveText('Exports finished: 1.');
  const words = await exportButton(page).evaluate(el => ({
    opacity: getComputedStyle(el).opacity,
    after: getComputedStyle(el, '::after').content
  }));
  expect(words).toEqual({ opacity: '1', after: 'none' });
});

test('with reduced motion the busy spinner stands still', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await startExport(page);
  const duration = await exportButton(page).evaluate(el => getComputedStyle(el, '::after').animationDuration);
  expect(duration).toBe('0s');
});

test.describe('spinner', () => {
  test.beforeEach(async ({ page }) => {
    await visitLive(page, '/ui?node=spinner');
  });

  test('is a status that says Loading', async ({ page }) => {
    const spinner = page.locator('#example-spinner');
    await expect(spinner).toHaveRole('status');
    await expect(spinner).toHaveText('Loading');
  });

  test('hides its words visually', async ({ page }) => {
    const hidden = await page.locator('#example-spinner .armature-sr-only').evaluate(el => el.getBoundingClientRect().width <= 1);
    expect(hidden).toBe(true);
  });

  test('can show its words', async ({ page }) => {
    await expect(page.locator('#example-spinner-shown')).toHaveText('Loading records');
    await expect(page.locator('#example-spinner-shown').getByText('Loading records')).toBeVisible();
  });

  test('is a ring the icon size', async ({ page }) => {
    const ring = await page.locator('#example-spinner .armature-spinner-ring').evaluate(el => {
      const probe = document.createElement('span');
      probe.style.display = 'block';
      probe.style.inlineSize = 'var(--armature-text-large)';
      el.parentElement.appendChild(probe);
      const size = probe.getBoundingClientRect().width;
      probe.remove();
      // The ring turns, so its layout size is read rather than its drawn box.
      return { width: el.offsetWidth, height: el.offsetHeight, size };
    });
    expect(ring.width).toBeCloseTo(ring.size, 0);
    expect(ring.height).toBeCloseTo(ring.size, 0);
  });

  test('turns once a second', async ({ page }) => {
    const ring = await page.locator('#example-spinner .armature-spinner-ring').evaluate(el => {
      const style = getComputedStyle(el);
      return { animation: style.animationName, duration: style.animationDuration, iterations: style.animationIterationCount };
    });
    expect(ring).toMatchObject({ animation: 'armature-spin', duration: '1s', iterations: 'infinite' });
  });

  test('is not a Tab stop', async ({ page }) => {
    await expect(page.locator('#example-spinner [tabindex]')).toHaveCount(0);
  });

  test('stands still with reduced motion', async ({ page }) => {
    await page.emulateMedia({ reducedMotion: 'reduce' });
    const duration = await page.locator('#example-spinner .armature-spinner-ring').evaluate(el => getComputedStyle(el).animationDuration);
    expect(duration).toBe('0s');
  });
});
