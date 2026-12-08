const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Split with a separator, on the split example: the list
// takes 40% of the width, from 20% to 80% in steps of 5. The paragraph below
// shows the position the server keeps and how often it was reported.
const split = page => page.locator('#example-split');
const separator = page => page.locator('#example-split-separator');
const position = page => page.locator('#example-split-position');
const reported = (percent, times) =>
  `The list takes ${percent}% of the width. Positions reported: ${times}.`;
const focused = page => page.evaluate(() => document.activeElement.id);
const pseudo = (locator, which, property) =>
  locator.evaluate((element, [which, property]) => getComputedStyle(element, which)[property], [which, property]);
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=split');
});

async function press(page, ...keys) {
  for (const key of keys) await page.keyboard.press(key);
}

// The primary region's width as a share of the split, with the half gap the
// separator takes added back.
async function share(page) {
  const box = await split(page).boundingBox();
  const primary = await page.locator('#example-split-primary').boundingBox();
  const halfGap = await px(split(page), '--armature-space-2');
  return ((primary.width + halfGap) / box.width) * 100;
}

async function dragTo(page, percent) {
  const box = await split(page).boundingBox();
  const handle = await separator(page).boundingBox();
  await page.mouse.move(handle.x + handle.width / 2, handle.y + handle.height / 2);
  await page.mouse.down();
  for (const step of [0.25, 0.5, 0.75, 1]) {
    const from = handle.x + handle.width / 2;
    const to = box.x + (box.width * percent) / 100;
    await page.mouse.move(from + (to - from) * step, handle.y + handle.height / 2);
  }
}

test.describe('semantics', () => {
  test('a vertical separator named by its label, with its value and range, controlling the list', async ({ page }) => {
    const handle = page.getByRole('separator', { name: 'Resize the list' });
    await expect(handle).toBeVisible();
    await expect(handle).toHaveAttribute('aria-orientation', 'vertical');
    await expect(handle).toHaveAttribute('aria-valuenow', '40');
    await expect(handle).toHaveAttribute('aria-valuemin', '20');
    await expect(handle).toHaveAttribute('aria-valuemax', '80');
    await expect(handle).toHaveAttribute('aria-controls', 'example-split-primary');
    expect(await share(page)).toBeCloseTo(40, 0);
  });

  test('a split without a resize event has no separator', async ({ page }) => {
    await expect(page.getByRole('separator')).toHaveCount(1);
  });
});

test.describe('keys', () => {
  test('the separator is one Tab stop between the panes', async ({ page }) => {
    await page.locator('#example-split-first').focus();
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-split-separator');
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-split-second');
    await press(page, 'Shift+Tab');
    expect(await focused(page)).toBe('example-split-separator');
  });

  test('Right and Left move one step and report each position', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'ArrowRight');
    await expect(position(page)).toHaveText(reported(45, 1));
    await expect(separator(page)).toHaveAttribute('aria-valuenow', '45');
    expect(await share(page)).toBeCloseTo(45, 0);
    await press(page, 'ArrowLeft', 'ArrowLeft');
    await expect(position(page)).toHaveText(reported(35, 3));
    expect(await share(page)).toBeCloseTo(35, 0);
    expect(await focused(page)).toBe('example-split-separator');
  });

  test('Home and End go to the minimum and maximum, where the arrows stop', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'End');
    await expect(position(page)).toHaveText(reported(80, 1));
    await press(page, 'ArrowRight', 'Home');
    await expect(position(page)).toHaveText(reported(20, 2));
    await press(page, 'ArrowLeft', 'ArrowRight');
    await expect(position(page)).toHaveText(reported(25, 3));
    expect(await share(page)).toBeCloseTo(25, 0);
  });

  test('Up, Down, Page Up, Page Down and Enter do nothing', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', 'Enter', 'ArrowRight');
    await expect(position(page)).toHaveText(reported(45, 1));
  });

  test('in a right-to-left page the list is on the right and Right makes it smaller', async ({ page }) => {
    // On the root, outside the LiveView, so a patch keeps it.
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const primary = await page.locator('#example-split-primary').boundingBox();
    const handle = await separator(page).boundingBox();
    expect(primary.x).toBeGreaterThan(handle.x);
    await separator(page).focus();
    await press(page, 'ArrowRight');
    await expect(position(page)).toHaveText(reported(35, 1));
    await press(page, 'ArrowLeft', 'ArrowLeft');
    await expect(position(page)).toHaveText(reported(45, 3));
  });
});

test.describe('pointer', () => {
  test('a drag moves the separator with the pointer, reports once on release and leaves focus', async ({ page }) => {
    await page.locator('#example-split-first').focus();
    await dragTo(page, 61.4);
    await expect(separator(page)).toHaveAttribute('aria-valuenow', '61');
    expect(await share(page)).toBeCloseTo(61, 0);
    await expect(position(page)).toHaveText(reported(40, 0));
    await page.mouse.up();
    await expect(position(page)).toHaveText(reported(61, 1));
    expect(await focused(page)).toBe('example-split-first');
  });

  test('during a drag the list follows the pointer between whole percentages, then settles', async ({ page }) => {
    const width = (await split(page).boundingBox()).width;
    const list = page.locator('#example-split-primary');
    await dragTo(page, 50.2);
    const before = (await list.boundingBox()).width;
    const handle = await separator(page).boundingBox();
    const y = handle.y + handle.height / 2;
    const box = await split(page).boundingBox();
    await page.mouse.move(box.x + (box.width * 50.6) / 100, y);
    const after = (await list.boundingBox()).width;
    expect(after - before).toBeCloseTo((width * 0.4) / 100, 0);
    await expect(separator(page)).toHaveAttribute('aria-valuenow', '51');
    await page.mouse.up();
    await expect(position(page)).toHaveText(reported(51, 1));
    expect(await list.evaluate(el => el.style.flexBasis)).toBe('');
    expect(await share(page)).toBeCloseTo(51, 0);
  });

  test('a drag is held between the minimum and the maximum', async ({ page }) => {
    await dragTo(page, 3);
    await page.mouse.up();
    await expect(position(page)).toHaveText(reported(20, 1));
    await dragTo(page, 97);
    await page.mouse.up();
    await expect(position(page)).toHaveText(reported(80, 2));
  });
});

test.describe('narrow', () => {
  test('the panes stack below two minimum widths and a gap, and sit side by side from there', async ({ page }) => {
    const threshold = await split(page).evaluate(el => {
      const probe = document.createElement('span');
      probe.style.width = 'calc(var(--armature-layout-min-width) * 2 + var(--armature-space-4))';
      probe.style.display = 'block';
      el.parentElement.appendChild(probe);
      const width = probe.getBoundingClientRect().width;
      probe.remove();
      return width;
    });
    const sizeTo = width => split(page).evaluate((el, width) => { el.style.width = `${width}px`; }, width);
    await sizeTo(threshold - 1);
    await expect(separator(page)).toBeHidden();
    await sizeTo(threshold);
    await expect(separator(page)).toBeVisible();
    const first = await page.locator('#example-split-primary').boundingBox();
    const handle = await separator(page).boundingBox();
    expect(handle.y).toBeCloseTo(first.y, 0);
  });

  test('a split too narrow for both panes stacks them and hides the separator', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 900 });
    await expect(separator(page)).toBeHidden();
    const first = await page.locator('#example-split-primary').boundingBox();
    const second = await page.locator('#example-split-second').boundingBox();
    expect(second.y).toBeGreaterThan(first.y + first.height);
    await page.locator('#example-split-first').focus();
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-split-second');
  });
});

test.describe('appearance', () => {
  test('a line in the middle of the gap, with a target-size hit area showing the resize cursor', async ({ page }) => {
    const handle = separator(page);
    const box = await handle.boundingBox();
    const primary = await page.locator('#example-split-primary').boundingBox();
    expect(box.width).toBeCloseTo(await px(split(page), '--armature-space-4'), 0);
    expect(box.x).toBeCloseTo(primary.x + primary.width, 0);
    expect(box.height).toBeCloseTo((await split(page).boundingBox()).height, 0);
    expect(parseFloat(await pseudo(handle, '::after', 'borderInlineStartWidth'))).toBeCloseTo(await px(handle, '--armature-border-width'), 0);
    expect(await pseudo(handle, '::after', 'borderInlineStartColor')).toBe(await tokenValue(handle, 'color', '--armature-line'));
    expect(parseFloat(await pseudo(handle, '::before', 'width'))).toBeCloseTo(await px(split(page), '--armature-target-size'), 0);
    expect(await handle.evaluate(el => getComputedStyle(el).cursor)).toBe('col-resize');
  });

  test('on hover the line is the cue width in accent', async ({ page }) => {
    const handle = separator(page);
    await handle.hover();
    expect(parseFloat(await pseudo(handle, '::after', 'borderInlineStartWidth'))).toBeCloseTo(await px(handle, '--armature-cue-width'), 0);
    expect(await pseudo(handle, '::after', 'borderInlineStartColor')).toBe(await tokenValue(handle, 'color', '--armature-accent'));
  });

  test('the focus ring is drawn around the hit area', async ({ page }) => {
    await page.locator('#example-split-first').focus();
    await press(page, 'Tab');
    const handle = separator(page);
    expect(await handle.evaluate(el => getComputedStyle(el).outlineStyle)).toBe('none');
    expect(await pseudo(handle, '::before', 'outlineStyle')).toBe('solid');
    expect(await pseudo(handle, '::before', 'outlineColor')).toBe(await tokenValue(handle, 'color', '--armature-focus'));
  });
});
