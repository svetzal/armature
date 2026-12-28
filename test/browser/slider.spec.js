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

async function middleY(page, id) {
  const box = await slider(page, id).boundingBox();
  return box.y + box.height / 2;
}

test.describe('semantics', () => {
  test('a slider is named by its label', async ({ page }) => {
    await expect(page.getByRole('slider', { name: 'Brightness' })).toHaveId('example-brightness');
    await expect(page.getByRole('slider', { name: 'Search distance' })).toHaveId('example-distance');
  });

  test('a slider exposes its value text', async ({ page }) => {
    await expect(page.getByRole('slider', { name: 'Brightness' })).toHaveAttribute('aria-valuetext', '40%');
    await expect(page.getByRole('slider', { name: 'Search distance' })).toHaveAttribute('aria-valuetext', '12 km');
  });

  test('a slider shows its value in words', async ({ page }) => {
    await expect(words(page, 'brightness')).toHaveText('40%');
  });

  test('a slider exposes its range', async ({ page }) => {
    const distance = page.getByRole('slider', { name: 'Search distance' });
    await expect(distance).toHaveAttribute('min', '0');
    await expect(distance).toHaveAttribute('max', '50');
  });

  test('a slider is described by its hint', async ({ page }) => {
    await expect(page.getByRole('slider', { name: 'Brightness' })).toHaveAccessibleDescription('Applies to every screen.');
  });

  test('a slider is invalid while it has errors', async ({ page }) => {
    await slider(page, 'distance').focus();
    await press(page, 'End');
    await expectValue(page, 'distance', 50, ' km');
    await expect(slider(page, 'distance')).toHaveAttribute('aria-invalid', 'true');
    await press(page, 'Home');
    await expect(slider(page, 'distance')).not.toHaveAttribute('aria-invalid', /.*/);
  });

  test('a slider is described by its errors', async ({ page }) => {
    await slider(page, 'distance').focus();
    await press(page, 'End');
    await expect(slider(page, 'distance')).toHaveAccessibleDescription('Choose 40 km or less.');
  });
});

test.describe('keys', () => {
  test('each slider is one Tab stop', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'Tab');
    expect(await focused(page)).toBe('example-distance');
  });

  test('a disabled slider is no Tab stop', async ({ page }) => {
    await expect(slider(page, 'volume')).toBeDisabled();
    await slider(page, 'distance').focus();
    await expect(slider(page, 'distance')).toBeFocused();
    await press(page, 'Tab');
    expect(await focused(page)).not.toBe('example-volume');
  });

  for (const { name, key, verb, value } of [
    { name: 'Right', key: 'ArrowRight', verb: 'increases', value: 45 },
    { name: 'Up', key: 'ArrowUp', verb: 'increases', value: 45 },
    { name: 'Left', key: 'ArrowLeft', verb: 'decreases', value: 35 },
    { name: 'Down', key: 'ArrowDown', verb: 'decreases', value: 35 },
  ]) {
    test(`${name} ${verb} by a step`, async ({ page }) => {
      await slider(page, 'brightness').focus();
      await press(page, key);
      await expectValue(page, 'brightness', value, '%');
    });
  }

  test('the server receives a step', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'ArrowRight');
    await expect(received(page)).toHaveText('The server has brightness 45% and distance 12 km.');
  });

  test('the server receives the last of several quick steps', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'ArrowRight', 'ArrowUp', 'ArrowLeft', 'ArrowDown', 'ArrowDown');
    await expectValue(page, 'brightness', 35, '%');
    await expect(received(page)).toHaveText('The server has brightness 35% and distance 12 km.');
  });

  test('Page Up increases by a tenth of the range', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'PageUp');
    await expectValue(page, 'brightness', 50, '%');
    await slider(page, 'distance').focus();
    await press(page, 'PageUp');
    await expectValue(page, 'distance', 17, ' km');
  });

  test('Page Down decreases by a tenth of the range', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'PageDown');
    await expectValue(page, 'brightness', 30, '%');
  });

  test('End sets the maximum', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'End');
    await expectValue(page, 'brightness', 100, '%');
  });

  test('Home sets the minimum', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'Home');
    await expectValue(page, 'brightness', 0, '%');
  });

  test('every increasing key stops at the maximum', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'End', 'ArrowRight', 'ArrowUp', 'PageUp');
    await expectValue(page, 'brightness', 100, '%');
  });

  test('every decreasing key stops at the minimum', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'Home', 'ArrowLeft', 'ArrowDown', 'PageDown');
    await expectValue(page, 'brightness', 0, '%');
  });

  test('the server receives the minimum', async ({ page }) => {
    await slider(page, 'brightness').focus();
    await press(page, 'Home');
    await expect(received(page)).toHaveText('The server has brightness 0% and distance 12 km.');
  });

  test('a key held with Ctrl is left to the browser', async ({ page }) => {
    const prevented = await slider(page, 'brightness').evaluate(element => {
      const event = new KeyboardEvent('keydown', { key: 'ArrowRight', ctrlKey: true, bubbles: true, cancelable: true });
      return !element.dispatchEvent(event);
    });
    expect(prevented).toBe(false);
  });

  test('in a right-to-left page Left increases by a step', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    await slider(page, 'brightness').focus();
    await press(page, 'ArrowLeft');
    await expectValue(page, 'brightness', 45, '%');
  });

  test('in a right-to-left page Right decreases by a step', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    await slider(page, 'brightness').focus();
    await press(page, 'ArrowRight');
    await expectValue(page, 'brightness', 35, '%');
  });

  test('in a right-to-left page Up increases by a step', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    await slider(page, 'brightness').focus();
    await press(page, 'ArrowUp');
    await expectValue(page, 'brightness', 45, '%');
  });
});

test.describe('pointer', () => {
  test('a press on the track moves the thumb to the nearest step', async ({ page }) => {
    await slider(page, 'brightness').scrollIntoViewIfNeeded();
    await page.mouse.click(await thumbX(page, 'brightness', 0.76), await middleY(page, 'brightness'));
    await expectValue(page, 'brightness', 75, '%');
  });

  test('the server receives a press on the track', async ({ page }) => {
    await slider(page, 'brightness').scrollIntoViewIfNeeded();
    await page.mouse.click(await thumbX(page, 'brightness', 0.76), await middleY(page, 'brightness'));
    await expect(received(page)).toHaveText('The server has brightness 75% and distance 12 km.');
  });

  test.describe('a drag', () => {
    test.beforeEach(async ({ page }) => {
      await slider(page, 'brightness').scrollIntoViewIfNeeded();
      const y = await middleY(page, 'brightness');
      await page.mouse.move(await thumbX(page, 'brightness', 0.4), y);
      await page.mouse.down();
      await page.mouse.move(await thumbX(page, 'brightness', 0.3), y, { steps: 4 });
    });

    test('changes the value words before the pointer lifts', async ({ page }) => {
      await expect(words(page, 'brightness')).toHaveText('30%');
    });

    test('leaves the thumb where the pointer lifts', async ({ page }) => {
      await page.mouse.move(await thumbX(page, 'brightness', 0.2), await middleY(page, 'brightness'), { steps: 4 });
      await page.mouse.up();
      await expectValue(page, 'brightness', 20, '%');
    });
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

  test('the track is space-1 tall', async ({ page }) => {
    const field = page.locator('#example-brightness-slider');
    const track = field.locator('.armature-slider-track');
    expect((await track.boundingBox()).height).toBeCloseTo(await px(field, '--armature-space-1'), 0);
  });

  test('the track is the line colour', async ({ page }) => {
    const field = page.locator('#example-brightness-slider');
    const track = field.locator('.armature-slider-track');
    expect(await track.evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(field, 'color', '--armature-line'));
  });

  test('the fill is the accent colour', async ({ page }) => {
    const field = page.locator('#example-brightness-slider');
    const fill = field.locator('.armature-slider-fill');
    expect(await fill.evaluate(el => getComputedStyle(el).backgroundColor)).toBe(await tokenValue(field, 'color', '--armature-accent'));
  });

  test('the fill ends at the thumb', async ({ page }) => {
    const fill = page.locator('#example-brightness-slider .armature-slider-fill');
    const fillBox = await fill.boundingBox();
    expect(fillBox.x + fillBox.width).toBeCloseTo(await thumbX(page, 'brightness', 0.4), 0);
    await slider(page, 'brightness').focus();
    await press(page, 'End');
    await expect(words(page, 'brightness')).toHaveText('100%');
    const full = await fill.boundingBox();
    expect(full.x + full.width).toBeCloseTo(await thumbX(page, 'brightness', 1), 0);
  });

  test('a slider is at least target-size tall', async ({ page }) => {
    const field = page.locator('#example-brightness-slider');
    expect((await slider(page, 'brightness').boundingBox()).height).toBeGreaterThanOrEqual(await px(field, '--armature-target-size'));
  });

  test('in a right-to-left page the fill runs from the right', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const fill = await page.locator('#example-brightness-slider .armature-slider-fill').boundingBox();
    const box = await slider(page, 'brightness').boundingBox();
    expect(fill.x + fill.width).toBeCloseTo(box.x + box.width, 0);
    const field = page.locator('#example-brightness-slider');
    expect(fill.width).toBeCloseTo(await px(field, '--armature-space-2') + 0.4 * (box.width - await px(field, '--armature-space-4')), 0);
  });

  test.describe('an invalid slider', () => {
    const field = page => page.locator('#example-distance-slider');
    const border = page => slider(page, 'distance').evaluate(el => {
      const s = getComputedStyle(el);
      return { width: parseFloat(s.borderTopWidth), colour: s.borderTopColor, shadow: s.boxShadow };
    });

    test.beforeEach(async ({ page }) => {
      await slider(page, 'distance').focus();
      await press(page, 'End');
      await expect(slider(page, 'distance')).toHaveAttribute('aria-invalid', 'true');
    });

    test('has a border in the error colour', async ({ page }) => {
      const error = await tokenValue(field(page), 'color', '--armature-error-emphasis');
      expect((await border(page)).colour).toBe(error);
    });

    test('thickens its border with an inset error shadow', async ({ page }) => {
      const error = await tokenValue(field(page), 'color', '--armature-error-emphasis');
      const style = await border(page);
      expect(style.width).toBeCloseTo(await px(field(page), '--armature-border-width'), 0);
      expect(style.shadow).toContain('inset');
      expect(style.shadow).toContain(error);
    });
  });

  for (const { part, selector, property } of [
    { part: 'fill', selector: '#example-volume-slider .armature-slider-fill', property: 'backgroundColor' },
    { part: 'label', selector: 'label[for=example-volume]', property: 'color' },
    { part: 'value', selector: '#example-volume-value', property: 'color' },
  ]) {
    test(`a disabled slider has a muted ${part}`, async ({ page }) => {
      const muted = await tokenValue(page.locator('#example-volume-slider'), 'color', '--armature-muted');
      expect(await page.locator(selector).evaluate((el, name) => getComputedStyle(el)[name], property)).toBe(muted);
    });
  }
});
