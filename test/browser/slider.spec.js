const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Slider field, on the field example's sliders:
// Brightness from 0 to 100% in steps of 5, at 40, with a hint; Search
// distance from 0 to 50 km in steps of 1, at 12, invalid past 40; and a
// disabled Volume at 70%. The paragraph below shows what the server has.
const slider = (page, id) => page.locator(`#example-${id}`);
const words = (page, id) => page.locator(`#example-${id}-value`);
const received = page => page.locator('#example-sliders-received');
const focused = page => page.evaluate(() => document.activeElement.id);
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=field');
});

async function press(page, ...keys) {
  for (const key of keys) await page.keyboard.press(key);
}

async function expectValue(page, id, value, unit) {
  await expect(slider(page, id)).toHaveValue(String(value));
  await expect(slider(page, id)).toHaveAttribute('aria-valuetext', `${value}${unit}`);
  await expect(words(page, id)).toHaveText(`${value}${unit}`);
}

// Where the thumb's centre sits for a share of the range: the thumb travels
// the input's width less its own.
async function thumbX(page, id, share) {
  const box = await slider(page, id).boundingBox();
  const thumb = await px(page.locator(`#example-${id}-slider`), '--armature-space-4');
  return box.x + thumb / 2 + share * (box.width - thumb);
}

test.describe('semantics', () => {
  test('a slider named by its label, with its value text, range and hint', async ({ page }) => {
    const brightness = page.getByRole('slider', { name: 'Brightness' });
    await expect(brightness).toHaveAttribute('aria-valuetext', '40%');
    await expect(brightness).toHaveAccessibleDescription('Applies to every screen.');
    const distance = page.getByRole('slider', { name: 'Search distance' });
    await expect(distance).toHaveAttribute('aria-valuetext', '12 km');
    await expect(distance).toHaveAttribute('min', '0');
    await expect(distance).toHaveAttribute('max', '50');
    await expect(words(page, 'brightness')).toHaveText('40%');
  });

  test('a slider is invalid and described by its errors while it has them', async ({ page }) => {
    await slider(page, 'distance').focus();
    await press(page, 'End');
    await expectValue(page, 'distance', 50, ' km');
    await expect(slider(page, 'distance')).toHaveAttribute('aria-invalid', 'true');
    await expect(slider(page, 'distance')).toHaveAccessibleDescription('Choose 40 km or less.');
    await press(page, 'Home');
    await expect(slider(page, 'distance')).not.toHaveAttribute('aria-invalid', /.*/);
  });
});

test.describe('keys', () => {
  test('each slider is one Tab stop, and a disabled slider is none', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-distance');
    await press(page, 'Tab');
    expect(await focused(page)).not.toBe('example-volume');
    await expect(slider(page, 'volume')).toBeDisabled();
  });

  test('Right and Up increase by a step, Left and Down decrease, and the server receives each', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'ArrowRight');
    await expectValue(page, 'brightness', 45, '%');
    await expect(received(page)).toHaveText('The server has brightness 45% and distance 12 km.');
    await press(page, 'ArrowUp');
    await expectValue(page, 'brightness', 50, '%');
    await press(page, 'ArrowLeft', 'ArrowDown', 'ArrowDown');
    await expectValue(page, 'brightness', 35, '%');
    await expect(received(page)).toHaveText('The server has brightness 35% and distance 12 km.');
  });

  test('Page Up and Page Down move a tenth of the range, and at least a step', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'PageUp');
    await expectValue(page, 'brightness', 50, '%');
    await press(page, 'PageDown', 'PageDown');
    await expectValue(page, 'brightness', 30, '%');
    await slider(page, 'distance').focus();
    await press(page, 'PageUp');
    await expectValue(page, 'distance', 17, ' km');
  });

  test('Home and End set the ends, where every key stops', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'End', 'ArrowRight', 'ArrowUp', 'PageUp');
    await expectValue(page, 'brightness', 100, '%');
    await press(page, 'Home', 'ArrowLeft', 'ArrowDown', 'PageDown');
    await expectValue(page, 'brightness', 0, '%');
    await expect(received(page)).toHaveText('The server has brightness 0% and distance 12 km.');
  });

  test('in a right-to-left page Left increases and Right decreases', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    await slider(page, 'brightness').focus();
    await press(page, 'ArrowLeft');
    await expectValue(page, 'brightness', 45, '%');
    await press(page, 'ArrowRight', 'ArrowRight');
    await expectValue(page, 'brightness', 35, '%');
    await press(page, 'ArrowUp');
    await expectValue(page, 'brightness', 40, '%');
  });
});

test.describe('pointer', () => {
  test('a press on the track moves the thumb there, on a step', async ({ page }) => {
    await slider(page, 'brightness').scrollIntoViewIfNeeded();
    const box = await slider(page, 'brightness').boundingBox();
    await page.mouse.click(await thumbX(page, 'brightness', 0.76), box.y + box.height / 2);
    await expectValue(page, 'brightness', 75, '%');
    await expect(received(page)).toHaveText('The server has brightness 75% and distance 12 km.');
  });

  test('a drag moves the thumb with the pointer, and the value words follow', async ({ page }) => {
    await slider(page, 'brightness').scrollIntoViewIfNeeded();
    const box = await slider(page, 'brightness').boundingBox();
    const y = box.y + box.height / 2;
    await page.mouse.move(await thumbX(page, 'brightness', 0.4), y);
    await page.mouse.down();
    await page.mouse.move(await thumbX(page, 'brightness', 0.3), y, { steps: 4 });
    await expect(words(page, 'brightness')).toHaveText('30%');
    await page.mouse.move(await thumbX(page, 'brightness', 0.2), y, { steps: 4 });
    await page.mouse.up();
    await expectValue(page, 'brightness', 20, '%');
  });
});

test.describe('appearance', () => {
  test('the value sits at the inline end of the label row in tabular figures', async ({ page }) => {
    const label = await page.locator('label[for=example-brightness]').boundingBox();
    const value = await words(page, 'brightness').boundingBox();
    const control = await slider(page, 'brightness').boundingBox();
    expect(value.x + value.width).toBeCloseTo(control.x + control.width, 0);
    expect(value.y).toBeLessThan(control.y);
    expect(label.x).toBeCloseTo(control.x, 0);
    expect(await words(page, 'brightness').evaluate(el => getComputedStyle(el).fontVariantNumeric)).toBe('tabular-nums');
  });

  test('a space-1 track in line, filled in accent from the minimum to the thumb, at least target-size tall', async ({ page }) => {
    const field = page.locator('#example-brightness-slider');
    const track = field.locator('.armature-slider-track');
    const fill = field.locator('.armature-slider-fill');
    expect((await track.boundingBox()).height).toBeCloseTo(await px(field, '--armature-space-1'), 0);
    expect(await track.evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(field, 'color', '--armature-line'));
    expect(await fill.evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(field, 'color', '--armature-accent'));
    const fillBox = await fill.boundingBox();
    expect(fillBox.x + fillBox.width).toBeCloseTo(await thumbX(page, 'brightness', 0.4), 0);
    expect((await slider(page, 'brightness').boundingBox()).height).toBeGreaterThanOrEqual(await px(field, '--armature-target-size'));
    await slider(page, 'brightness').focus();
    await press(page, 'End');
    await expect(words(page, 'brightness')).toHaveText('100%');
    const full = await fill.boundingBox();
    expect(full.x + full.width).toBeCloseTo(await thumbX(page, 'brightness', 1), 0);
  });

  test('in a right-to-left page the fill runs from the right', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const fill = await page.locator('#example-brightness-slider .armature-slider-fill').boundingBox();
    const box = await slider(page, 'brightness').boundingBox();
    expect(fill.x + fill.width).toBeCloseTo(box.x + box.width, 0);
    const field = page.locator('#example-brightness-slider');
    expect(fill.width).toBeCloseTo(await px(field, '--armature-space-2') + 0.4 * (box.width - await px(field, '--armature-space-4')), 0);
  });

  test('an invalid slider draws the error border of other invalid inputs, at twice the border width', async ({ page }) => {
    await slider(page, 'distance').focus();
    await press(page, 'End');
    await expect(slider(page, 'distance')).toHaveAttribute('aria-invalid', 'true');
    const field = page.locator('#example-distance-slider');
    const error = await tokenValue(field, 'color', '--armature-error-emphasis');
    const border = await px(field, '--armature-border-width');
    const style = await slider(page, 'distance').evaluate(el => {
      const s = getComputedStyle(el);
      return { width: parseFloat(s.borderTopWidth), colour: s.borderTopColor, shadow: s.boxShadow };
    });
    expect(style.width).toBeCloseTo(border, 0);
    expect(style.colour).toBe(error);
    expect(style.shadow).toContain('inset');
    expect(style.shadow).toContain(error);
  });

  test('a disabled slider has a muted fill, label and value', async ({ page }) => {
    const field = page.locator('#example-volume-slider');
    const muted = await tokenValue(field, 'color', '--armature-muted');
    expect(await field.locator('.armature-slider-fill').evaluate(el => getComputedStyle(el).backgroundColor)).toBe(muted);
    expect(await words(page, 'volume').evaluate(el => getComputedStyle(el).color)).toBe(muted);
    expect(await page.locator('label[for=example-volume]').evaluate(el => getComputedStyle(el).color)).toBe(muted);
  });
});
