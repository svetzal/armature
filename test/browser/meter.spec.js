const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Meter, on the meter example. Storage free is out of
// 64 GB with low 10, high 30 and optimum 64, so above 30 is good, 10 to 30
// fair and below 10 poor; it starts at 40 and Use and Free move it by 8.
// Profile complete has no thresholds, so it is neutral. Response time has
// its optimum at 0, so 180 ms is good.
const meter = (page, id) => page.locator(`#example-${id}`);
const bar = (page, id) => page.locator(`#example-${id}-bar`);
const words = (page, id) => meter(page, id).locator('.armature-meter-value');
const px = async (scope, token) => parseFloat(await tokenValue(scope, 'width', token));

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=meter');
});

// The colour drawn at a fraction across and down an element, read from a
// screenshot, as rgb(r, g, b).
async function colourAt(page, locator, across, down) {
  const png = (await locator.screenshot()).toString('base64');
  return page.evaluate(async ([data, across, down]) => {
    const image = new Image();
    image.src = `data:image/png;base64,${data}`;
    await image.decode();
    const canvas = document.createElement('canvas');
    canvas.width = image.width;
    canvas.height = image.height;
    const context = canvas.getContext('2d');
    context.drawImage(image, 0, 0);
    const [r, g, b] = context.getImageData(Math.floor(image.width * across), Math.floor(image.height * down), 1, 1).data;
    return `rgb(${r}, ${g}, ${b})`;
  }, [png, across, down]);
}

// The fill fills the bar's whole height, so it is sampled near the top and
// near the bottom.
async function expectFill(page, id, token, across = 0.1) {
  const colour = await tokenValue(meter(page, id), 'color', token);
  await expect.poll(() => colourAt(page, bar(page, id), across, 0.3)).toBe(colour);
  await expect.poll(() => colourAt(page, bar(page, id), across, 0.7)).toBe(colour);
}

async function use(page, times) {
  for (let press = 0; press < times; press++) await page.locator('#example-storage-use').click();
}

test.describe('semantics', () => {
  test('a meter is named by its visible label', async ({ page }) => {
    await expect(page.getByRole('meter', { name: 'Storage free' })).toHaveId('example-storage-free-bar');
    await expect(page.getByRole('meter', { name: 'Profile complete' })).toHaveId('example-profile-bar');
  });

  test('a meter exposes its value', async ({ page }) => {
    await expect(page.getByRole('meter', { name: 'Storage free' })).toHaveAttribute('value', '40');
  });

  test('a meter exposes its range', async ({ page }) => {
    const storage = page.getByRole('meter', { name: 'Storage free' });
    await expect(storage).toHaveAttribute('min', '0');
    await expect(storage).toHaveAttribute('max', '64');
  });

  test('a meter exposes its value words', async ({ page }) => {
    await expect(page.getByRole('meter', { name: 'Storage free' })).toHaveAttribute('aria-valuetext', '40 GB free, plenty');
    await expect(page.getByRole('meter', { name: 'Profile complete' })).toHaveAttribute('aria-valuetext', '72%');
  });

  test('a meter shows its value words', async ({ page }) => {
    await expect(words(page, 'profile')).toHaveText('72%');
  });

  test('a meter is not focusable', async ({ page }) => {
    await bar(page, 'storage-free').evaluate(el => el.focus());
    expect(await page.evaluate(() => document.activeElement.id)).not.toBe('example-storage-free-bar');
    await expect(bar(page, 'storage-free')).not.toHaveAttribute('tabindex', /.*/);
  });

  test('a meter is not a live region', async ({ page }) => {
    await expect(meter(page, 'storage-free').locator('[aria-live], [role=status]')).toHaveCount(0);
  });
});

test.describe('tones', () => {
  test('a value in the region holding the optimum is good', async ({ page }) => {
    await expectFill(page, 'storage-free', '--armature-success-emphasis');
  });

  test('a value in the next region is fair', async ({ page }) => {
    await use(page, 2);
    await expect(words(page, 'storage-free')).toHaveText('24 GB free, getting low');
    await expectFill(page, 'storage-free', '--armature-warning-emphasis');
  });

  test('a value in the furthest region is poor', async ({ page }) => {
    await use(page, 4);
    await expect(words(page, 'storage-free')).toHaveText('8 GB free, low');
    await expectFill(page, 'storage-free', '--armature-error-emphasis', 0.05);
  });

  test('a value that rises out of the furthest region is fair again', async ({ page }) => {
    await use(page, 4);
    await expect(words(page, 'storage-free')).toHaveText('8 GB free, low');
    await page.locator('#example-storage-free-up').click();
    await expect(words(page, 'storage-free')).toHaveText('16 GB free, getting low');
    await expectFill(page, 'storage-free', '--armature-warning-emphasis');
  });

  test('the visible words say which region holds the value', async ({ page }) => {
    await use(page, 2);
    await expect(words(page, 'storage-free')).toHaveText('24 GB free, getting low');
    await use(page, 2);
    await expect(words(page, 'storage-free')).toHaveText('8 GB free, low');
  });

  test('the exposed words say which region holds the value', async ({ page }) => {
    await use(page, 2);
    await expect(bar(page, 'storage-free')).toHaveAttribute('aria-valuetext', '24 GB free, getting low');
  });

  test('an empty meter draws only its track', async ({ page }) => {
    await use(page, 5);
    await expect(words(page, 'storage-free')).toHaveText('0 GB free, low');
    await expect.poll(() => colourAt(page, bar(page, 'storage-free'), 0.05, 0.5)).toBe(await tokenValue(meter(page, 'storage-free'), 'color', '--armature-line'));
  });

  test('a meter with no thresholds is drawn in neutral ink', async ({ page }) => {
    await expectFill(page, 'profile', '--armature-ink');
  });

  test('an optimum at the low end makes a low value good', async ({ page }) => {
    await expectFill(page, 'response', '--armature-success-emphasis', 0.05);
  });
});

test.describe('appearance', () => {
  test('the bar is as wide as the meter', async ({ page }) => {
    const box = await bar(page, 'profile').boundingBox();
    const whole = await meter(page, 'profile').boundingBox();
    expect(box.width).toBeCloseTo(whole.width, 0);
  });

  test('the bar is space-2 tall', async ({ page }) => {
    const box = await bar(page, 'profile').boundingBox();
    expect(box.height).toBeCloseTo(await px(meter(page, 'profile'), '--armature-space-2'), 0);
  });

  test('the label sits above the bar', async ({ page }) => {
    const box = await bar(page, 'profile').boundingBox();
    const label = await page.locator('#example-profile-label').boundingBox();
    expect(label.y + label.height).toBeLessThanOrEqual(box.y);
  });

  test('the bar has round ends', async ({ page }) => {
    const box = await bar(page, 'profile').boundingBox();
    const radius = await bar(page, 'profile').evaluate(el => parseFloat(getComputedStyle(el).borderTopLeftRadius));
    expect(radius).toBeCloseTo(box.height / 2, 0);
  });

  test('the bar has no border', async ({ page }) => {
    expect(await bar(page, 'profile').evaluate(el => getComputedStyle(el).borderTopStyle)).toBe('none');
  });

  test('the track is the line colour', async ({ page }) => {
    await expect.poll(() => colourAt(page, bar(page, 'profile'), 0.9, 0.5)).toBe(await tokenValue(meter(page, 'profile'), 'color', '--armature-line'));
  });

  test('the value words sit at the inline end of the label row in tabular figures', async ({ page }) => {
    const value = await words(page, 'profile').boundingBox();
    const box = await meter(page, 'profile').boundingBox();
    expect(value.x + value.width).toBeCloseTo(box.x + box.width, 0);
    expect(await words(page, 'profile').evaluate(el => getComputedStyle(el).fontVariantNumeric)).toBe('tabular-nums');
  });

  test('in a right-to-left page the fill runs from the right', async ({ page }) => {
    await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    await expectFill(page, 'profile', '--armature-ink', 0.9);
    await expect.poll(() => colourAt(page, bar(page, 'profile'), 0.1, 0.5)).toBe(await tokenValue(meter(page, 'profile'), 'color', '--armature-line'));
  });

  test('nothing moves', async ({ page }) => {
    expect(await meter(page, 'storage-free').evaluate(el => el.getAnimations({ subtree: true }).length)).toBe(0);
  });
});
