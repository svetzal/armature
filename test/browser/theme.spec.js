const { test, expect, appearance, visitLive } = require('./helpers');

const NAMES = { auto: 'System', light: 'Light', dark: 'Dark' };
const choice = (page, id, theme) => page.locator(`#${id}-${theme}`);

for (const event of ['change', 'submit']) {
  test.describe(`standalone ${event}`, () => {
    const panel = page => page.locator('#first-panel');
    const choose = async (page, theme) => {
      if (event === 'change') {
        await choice(page, 'theme-one', theme).check();
      } else {
        await choice(page, 'theme-one', theme).evaluate(el => { el.checked = true; });
        await page.getByRole('button', { name: 'Apply theme' }).click();
      }
    };

    test.beforeEach(async ({ page }) => {
      await page.emulateMedia({ colorScheme: 'light' });
      await page.goto('/fixtures');
    });

    // Each choice is made from a different one, so it is always a change.
    for (const [from, theme] of [['light', 'dark'], ['dark', 'light'], ['dark', 'auto']]) {
      test(`${NAMES[theme]} synchronizes the other switches`, async ({ page }) => {
        await choose(page, from);
        await choose(page, theme);
        await expect(choice(page, 'theme-two', theme)).toBeChecked();
        await expect(choice(page, 'theme-three', theme)).toBeChecked();
      });

      test(`${NAMES[theme]} is announced out of sight`, async ({ page }) => {
        await choose(page, from);
        await choose(page, theme);
        await expect(page.locator('#theme-one [role=status]')).toHaveCSS('clip-path', 'inset(50%)');
        await expect(page.locator('#theme-one [role=status]')).toHaveText(`Theme: ${NAMES[theme]}`);
      });
    }

    test('Dark changes the appearance', async ({ page }) => {
      const light = await appearance(panel(page));
      await choose(page, 'dark');
      await expect.poll(() => appearance(panel(page))).not.toEqual(light);
    });

    test('Light restores the light appearance', async ({ page }) => {
      const light = await appearance(panel(page));
      await choose(page, 'dark');
      await expect.poll(() => appearance(panel(page))).not.toEqual(light);
      await choose(page, 'light');
      await expect.poll(() => appearance(panel(page))).toEqual(light);
    });

    test('System follows the colour scheme of the device', async ({ page }) => {
      const light = await appearance(panel(page));
      await choose(page, 'dark');
      await expect.poll(() => appearance(panel(page))).not.toEqual(light);
      const dark = await appearance(panel(page));
      await choose(page, 'auto');
      await expect(page.locator('html')).not.toHaveAttribute('data-armature-theme');
      await page.emulateMedia({ colorScheme: 'dark' });
      await expect.poll(() => appearance(panel(page))).toEqual(dark);
      await page.emulateMedia({ colorScheme: 'light' });
      await expect.poll(() => appearance(panel(page))).toEqual(light);
    });

    test('System forgets the remembered choice', async ({ page }) => {
      await choose(page, 'dark');
      expect(await page.evaluate(() => localStorage.getItem('armature-theme'))).toBe('dark');
      await choose(page, 'auto');
      await expect(page.locator('html')).not.toHaveAttribute('data-armature-theme');
      expect(await page.evaluate(() => localStorage.getItem('armature-theme'))).toBeNull();
    });
  });
}

test('a choice is announced under the legend of its switch', async ({ page }) => {
  await page.goto('/fixtures');
  await choice(page, 'theme-two', 'dark').check();
  await expect(page.locator('#theme-two [role=status]')).toHaveText('Appearance: Dark');
});

test('reload restores a remembered choice', async ({ page }) => {
  await page.goto('/fixtures');
  await choice(page, 'theme-two', 'dark').check();
  await expect(choice(page, 'theme-one', 'dark')).toBeChecked();
  const dark = await appearance(page.locator('#first-panel'));
  await page.reload();
  await expect(choice(page, 'theme-one', 'dark')).toBeChecked();
  expect(await appearance(page.locator('#first-panel'))).toEqual(dark);
});

test('an explicit server theme wins over a remembered choice', async ({ page }) => {
  await page.goto('/fixtures');
  await choice(page, 'theme-two', 'dark').check();
  await expect(choice(page, 'theme-one', 'dark')).toBeChecked();
  const dark = await appearance(page.locator('#first-panel'));
  await page.goto('/fixtures?theme=light');
  await expect(choice(page, 'theme-one', 'light')).toBeChecked();
  await expect.poll(() => appearance(page.locator('#first-panel'))).not.toEqual(dark);
});

for (const stored of ['auto', 'invalid', '']) {
  test(`invalid stored value ${JSON.stringify(stored)} falls back to system appearance`, async ({ page }) => {
    await page.addInitScript(value => localStorage.setItem('armature-theme', value), stored);
    await page.emulateMedia({ colorScheme: 'dark' });
    await page.goto('/fixtures');
    await expect(choice(page, 'theme-one', 'auto')).toBeChecked();
    await expect(page.locator('html')).not.toHaveAttribute('data-armature-theme');
    expect((await appearance(page.locator('#first-panel'))).scheme).toBe('dark');
  });
}

test('unavailable storage still permits choosing a theme for the page', async ({ page }) => {
  await page.addInitScript(() => {
    Object.defineProperty(window, 'localStorage', { get() { throw new DOMException('Unavailable', 'SecurityError'); } });
  });
  await page.goto('/fixtures');
  await choice(page, 'theme-one', 'dark').check();
  await expect(choice(page, 'theme-two', 'dark')).toBeChecked();
  expect((await appearance(page.locator('#first-panel'))).scheme).toBe('dark');
  await page.reload();
  await expect(choice(page, 'theme-one', 'auto')).toBeChecked();
});

test.describe('catalogue theme', () => {
  const shell = page => page.locator('#armature-catalogue');
  const form = page => page.locator('#catalogue-theme');
  const submitLight = page =>
    choice(page, 'catalogue-theme', 'light').evaluate(el => { el.checked = true; el.form.requestSubmit(); });

  test.beforeEach(async ({ page }) => {
    await visitLive(page, '/ui?node=button');
    await choice(page, 'catalogue-theme', 'dark').check();
    await expect(shell(page)).toHaveAttribute('data-armature-theme', 'dark');
  });

  test('LiveView applies a change', async ({ page }) => {
    await expect(choice(page, 'catalogue-theme', 'dark')).toBeChecked();
    expect((await appearance(shell(page))).scheme).toBe('dark');
  });

  test('LiveView applies a submit', async ({ page }) => {
    await submitLight(page);
    await expect(shell(page)).toHaveAttribute('data-armature-theme', 'light');
  });

  test('the browser script leaves the switch to LiveView', async ({ page }) => {
    await submitLight(page);
    await expect(shell(page)).toHaveAttribute('data-armature-theme', 'light');
    await expect(form(page)).not.toHaveAttribute('data-armature-theme-enhanced');
    await expect(page.locator('html')).not.toHaveAttribute('data-armature-theme');
    expect(await page.evaluate(() => localStorage.getItem('armature-theme'))).toBeNull();
    await expect(form(page).locator('[role=status]')).toHaveCount(0);
  });
});

test.describe('script loaded after DOM readiness', () => {
  test.beforeEach(async ({ page }) => {
    await page.route('**/assets/armature-theme.js', async route => {
      await route.fulfill({ contentType: 'text/javascript', body: '' });
    }, { times: 1 });
    await page.goto('/fixtures');
    await expect(page.locator('#theme-one [role=status]')).toHaveCount(0);
    await page.addScriptTag({ url: '/assets/armature-theme.js' });
  });

  test('synchronizes the switches', async ({ page }) => {
    await choice(page, 'theme-one', 'dark').check();
    await expect(choice(page, 'theme-two', 'dark')).toBeChecked();
  });

  test('announces a choice', async ({ page }) => {
    await choice(page, 'theme-one', 'dark').check();
    await expect(page.locator('#theme-one [role=status]')).toHaveText('Theme: Dark');
  });

  test('enhances a switch once when it loads twice', async ({ page }) => {
    await page.addScriptTag({ url: '/assets/armature-theme.js' });
    await expect(page.locator('#theme-one [role=status]')).toHaveCount(1);
    await choice(page, 'theme-one', 'dark').check();
    await expect(choice(page, 'theme-two', 'dark')).toBeChecked();
    await expect(page.locator('#theme-one [role=status]')).toHaveText('Theme: Dark');
  });
});

test.describe('keys', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/fixtures');
    await page.keyboard.press('Tab');
    await expect(choice(page, 'theme-one', 'auto')).toBeFocused();
  });

  test('the switch is one tab stop', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('Tab');
    await expect(page.getByRole('button', { name: 'Apply theme' })).toBeFocused();
  });

  test('an arrow key moves focus to the next choice', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await expect(choice(page, 'theme-one', 'light')).toBeFocused();
  });

  test('an arrow key chooses the theme it moves to', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await expect(choice(page, 'theme-one', 'light')).toBeChecked();
    await expect(page.locator('html')).toHaveAttribute('data-armature-theme', 'light');
  });

  test('each arrow key choice is announced', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await expect(page.locator('#theme-one [role=status]')).toHaveText('Theme: Light');
    await page.keyboard.press('ArrowRight');
    await expect(page.locator('#theme-one [role=status]')).toHaveText('Theme: Dark');
  });

  test('an arrow key choice synchronizes the other switches', async ({ page }) => {
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('ArrowRight');
    await expect(choice(page, 'theme-two', 'dark')).toBeChecked();
  });
});

test('each segment is named in words inside a group named by its legend', async ({ page }) => {
  await page.goto('/fixtures');
  await expect(page.locator('#theme-one fieldset')).toMatchAriaSnapshot(`
    - group "Theme":
      - radio "System" [checked]
      - radio "Light"
      - radio "Dark"
  `);
  for (const [theme, name] of Object.entries(NAMES)) {
    await expect(choice(page, 'theme-one', theme)).toHaveAccessibleName(name);
    await expect(choice(page, 'theme-one', theme)).toHaveAccessibleDescription('');
  }
});

test('a visible legend sits on the same row as its segments', async ({ page }) => {
  await page.goto('/fixtures');
  const legend = page.locator('#theme-three legend');
  await expect(legend).toBeVisible();
  await expect(legend).toHaveText('Colour scheme');
  await expect(page.locator('#theme-one legend')).toHaveCSS('clip-path', 'inset(50%)');
  const text = await legend.boundingBox();
  const segments = await page.locator('#theme-three .armature-theme-switch-options').boundingBox();
  expect(text.x + text.width).toBeLessThanOrEqual(segments.x);
  expect(text.y + text.height / 2).toBeGreaterThan(segments.y);
  expect(text.y + text.height / 2).toBeLessThan(segments.y + segments.height);
});

const box = (page, selector) => page.locator(selector).boundingBox();
const choiceBox = (page, theme) => box(page, `label:has(> #theme-one-${theme})`);

test('on a fine pointer the track is one compact control tall around target-size pills', async ({ page }) => {
  await page.goto('/fixtures');
  const track = await box(page, '#theme-one .armature-theme-switch-options');
  expect(track.height).toBeCloseTo(32, 0);
  for (const theme of Object.keys(NAMES)) {
    const pill = await choiceBox(page, theme);
    expect(pill.height).toBeCloseTo(24, 0);
    expect(pill.width).toBeGreaterThan(pill.height);
  }
});

test('at a narrow width each choice keeps the 44px target inside the track', async ({ page }) => {
  await page.setViewportSize({ width: 375, height: 800 });
  await page.goto('/fixtures');
  const track = await box(page, '#theme-one .armature-theme-switch-options');
  for (const theme of Object.keys(NAMES)) {
    const pill = await choiceBox(page, theme);
    expect(pill.height).toBeGreaterThanOrEqual(44);
    expect(pill.width).toBeGreaterThan(pill.height);
    expect(track.height).toBeGreaterThan(pill.height);
  }
});

test('the focus ring keeps the standard offset clear of the thumb border', async ({ page }) => {
  await page.goto('/fixtures');
  await page.keyboard.press('Tab');
  await expect(choice(page, 'theme-one', 'auto')).toBeFocused();
  const ring = await page.locator('label:has(> #theme-one-auto)').evaluate(el => {
    const s = getComputedStyle(el);
    return {
      offset: parseFloat(s.outlineOffset),
      token: parseFloat(s.getPropertyValue('--armature-focus-offset')),
      style: s.outlineStyle
    };
  });
  expect(ring.style).toBe('solid');
  expect(ring.offset).toBe(ring.token);
  expect(ring.offset).toBeGreaterThan(0);
});

test('choosing moves the thumb without moving any icon', async ({ page }) => {
  await page.goto('/fixtures');
  const icons = () => page.locator('#theme-one .armature-icon').evaluateAll(els =>
    els.map(el => { const r = el.getBoundingClientRect(); return [r.x, r.y]; }));
  const before = await icons();
  await choice(page, 'theme-one', 'dark').check();
  expect(await icons()).toEqual(before);
});

test('the track is a filled pill with no borders between choices', async ({ page }) => {
  await page.goto('/fixtures?theme=light');
  const style = await page.locator('#theme-one .armature-theme-switch-options').evaluate(el => {
    const s = getComputedStyle(el);
    return { radius: parseFloat(s.borderTopLeftRadius), background: s.backgroundColor };
  });
  const track = await box(page, '#theme-one .armature-theme-switch-options');
  expect(style.radius).toBeGreaterThanOrEqual(track.height / 2);
  expect(style.background).not.toBe('rgba(0, 0, 0, 0)');
  const unchecked = await page.locator('label:has(> #theme-one-dark)').evaluate(el => getComputedStyle(el).borderStyle);
  expect(unchecked).toBe('none');
});

test('forced colours keep a visible track boundary', async ({ page }) => {
  await page.emulateMedia({ forcedColors: 'active' });
  await page.goto('/fixtures');
  const border = await page.locator('#theme-one .armature-theme-switch-options').evaluate(el => {
    const s = getComputedStyle(el);
    return { style: s.borderTopStyle, width: parseFloat(s.borderTopWidth), colour: s.borderTopColor };
  });
  expect(border.style).toBe('solid');
  expect(border.width).toBeGreaterThan(0);
  const canvas = await page.locator('body').evaluate(el => getComputedStyle(el).backgroundColor);
  expect(border.colour).not.toBe(canvas);
});

test('the catalogue renders Barlow when the font stylesheet is loaded', async ({ page }) => {
  await page.goto('/ui?node=list_inspector');
  const weights = await page.evaluate(async () => {
    await document.fonts.ready;
    return [...document.fonts]
      .filter(face => face.family.replace(/"/g, '') === 'Barlow' && face.status === 'loaded')
      .map(face => face.weight)
      .sort();
  });
  expect(weights).toEqual(['400', '600']);
});
