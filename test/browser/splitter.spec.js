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
  const named = page => page.getByRole('separator', { name: 'Resize the list' });

  test('the separator is named by its label', async ({ page }) => {
    await expect(named(page)).toBeVisible();
  });

  test('the separator is vertical', async ({ page }) => {
    await expect(named(page)).toHaveAttribute('aria-orientation', 'vertical');
  });

  test('the separator gives its value', async ({ page }) => {
    await expect(named(page)).toHaveAttribute('aria-valuenow', '40');
  });

  test('the separator gives its range', async ({ page }) => {
    await expect(named(page)).toHaveAttribute('aria-valuemin', '20');
    await expect(named(page)).toHaveAttribute('aria-valuemax', '80');
  });

  test('the separator controls the list', async ({ page }) => {
    await expect(named(page)).toHaveAttribute('aria-controls', 'example-split-primary');
  });

  test('the list takes the share of the width that the separator gives', async ({ page }) => {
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

  test('Right widens the list by one step', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'ArrowRight');
    await expect(separator(page)).toHaveAttribute('aria-valuenow', '45');
    expect(await share(page)).toBeCloseTo(45, 0);
  });

  test('Left narrows the list by one step', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'ArrowLeft');
    await expect(separator(page)).toHaveAttribute('aria-valuenow', '35');
    expect(await share(page)).toBeCloseTo(35, 0);
  });

  test('each step reports its position', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'ArrowRight');
    await expect(position(page)).toHaveText(reported(45, 1));
    await press(page, 'ArrowLeft', 'ArrowLeft');
    await expect(position(page)).toHaveText(reported(35, 3));
  });

  test('the server keeps the width the steps give the list', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'ArrowRight', 'ArrowLeft', 'ArrowLeft');
    await expect(position(page)).toHaveText(reported(35, 3));
    expect(await share(page)).toBeCloseTo(35, 0);
  });

  test('a step keeps focus on the separator', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'ArrowRight');
    await expect(position(page)).toHaveText(reported(45, 1));
    expect(await focused(page)).toBe('example-split-separator');
  });

  test('End goes to the maximum', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'End');
    await expect(position(page)).toHaveText(reported(80, 1));
  });

  test('Home goes to the minimum', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'Home');
    await expect(position(page)).toHaveText(reported(20, 1));
  });

  test('a key held with Ctrl is left to the browser', async ({ page }) => {
    const prevented = await separator(page).evaluate(element => {
      const event = new KeyboardEvent('keydown', { key: 'ArrowRight', ctrlKey: true, bubbles: true, cancelable: true });
      return !element.dispatchEvent(event);
    });
    expect(prevented).toBe(false);
  });

  // The key that stops reports nothing, and the next key starts from the end.
  test('Right stops at the maximum', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'End', 'ArrowRight', 'ArrowLeft');
    await expect(position(page)).toHaveText(reported(75, 2));
    expect(await share(page)).toBeCloseTo(75, 0);
  });

  test('Left stops at the minimum', async ({ page }) => {
    await separator(page).focus();
    await press(page, 'Home', 'ArrowLeft', 'ArrowRight');
    await expect(position(page)).toHaveText(reported(25, 2));
    expect(await share(page)).toBeCloseTo(25, 0);
  });

  for (const [name, key] of [['Up', 'ArrowUp'], ['Down', 'ArrowDown'], ['Page Up', 'PageUp'], ['Page Down', 'PageDown'], ['Enter', 'Enter']]) {
    test(`${name} does nothing`, async ({ page }) => {
      await separator(page).focus();
      await press(page, key, 'ArrowRight');
      await expect(position(page)).toHaveText(reported(45, 1));
    });
  }

  test.describe('in a right-to-left page', () => {
    test.beforeEach(async ({ page }) => {
      // On the root, outside the LiveView, so a patch keeps it.
      await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    });

    test('the list is on the right', async ({ page }) => {
      const primary = await page.locator('#example-split-primary').boundingBox();
      const handle = await separator(page).boundingBox();
      expect(primary.x).toBeGreaterThan(handle.x);
    });

    test('Right makes the list smaller', async ({ page }) => {
      await separator(page).focus();
      await press(page, 'ArrowRight');
      await expect(position(page)).toHaveText(reported(35, 1));
    });

    test('Left makes the list larger', async ({ page }) => {
      await separator(page).focus();
      await press(page, 'ArrowLeft');
      await expect(position(page)).toHaveText(reported(45, 1));
    });
  });
});

test.describe('pointer', () => {
  test.describe('a drag', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-split-first').focus();
      await dragTo(page, 61.4);
      await expect(separator(page)).toHaveAttribute('aria-valuenow', '61');
    });

    test('moves the separator with the pointer', async ({ page }) => {
      expect(await share(page)).toBeCloseTo(61, 0);
    });

    test('reports nothing before release', async ({ page }) => {
      await expect(position(page)).toHaveText(reported(40, 0));
    });

    test('reports once on release', async ({ page }) => {
      await page.mouse.up();
      await expect(position(page)).toHaveText(reported(61, 1));
    });

    test('leaves focus where it is', async ({ page }) => {
      await page.mouse.up();
      await expect(position(page)).toHaveText(reported(61, 1));
      expect(await focused(page)).toBe('example-split-first');
    });
  });

  test.describe('a drag between whole percentages', () => {
    const list = page => page.locator('#example-split-primary');

    test('moves the list with the pointer', async ({ page }) => {
      const width = (await split(page).boundingBox()).width;
      await dragTo(page, 50.2);
      const before = (await list(page).boundingBox()).width;
      const handle = await separator(page).boundingBox();
      const y = handle.y + handle.height / 2;
      const box = await split(page).boundingBox();
      await page.mouse.move(box.x + (box.width * 50.6) / 100, y);
      const after = (await list(page).boundingBox()).width;
      expect(after - before).toBeCloseTo((width * 0.4) / 100, 0);
    });

    test('gives the nearest whole percentage as the value', async ({ page }) => {
      await dragTo(page, 50.6);
      await expect(separator(page)).toHaveAttribute('aria-valuenow', '51');
    });

    test('settles the list on the whole percentage on release', async ({ page }) => {
      await dragTo(page, 50.6);
      await page.mouse.up();
      await expect(position(page)).toHaveText(reported(51, 1));
      expect(await list(page).evaluate(el => el.style.flexBasis)).toBe('');
      expect(await share(page)).toBeCloseTo(51, 0);
    });
  });

  test('a drag is held at the minimum', async ({ page }) => {
    await dragTo(page, 3);
    await page.mouse.up();
    await expect(position(page)).toHaveText(reported(20, 1));
  });

  test('a drag is held at the maximum', async ({ page }) => {
    await dragTo(page, 97);
    await page.mouse.up();
    await expect(position(page)).toHaveText(reported(80, 1));
  });
});

test.describe('narrow', () => {
  // The width from which the panes sit side by side: two minimum widths with
  // a gap between them.
  const threshold = page => split(page).evaluate(el => {
    const probe = document.createElement('span');
    probe.style.width = 'calc(var(--armature-layout-min-width) * 2 + var(--armature-space-4))';
    probe.style.display = 'block';
    el.parentElement.appendChild(probe);
    const width = probe.getBoundingClientRect().width;
    probe.remove();
    return width;
  });
  const sizeTo = (page, width) => split(page).evaluate((el, width) => { el.style.width = `${width}px`; }, width);

  test('the separator hides just below two minimum widths with a gap', async ({ page }) => {
    await sizeTo(page, (await threshold(page)) - 1);
    await expect(separator(page)).toBeHidden();
  });

  test('the panes sit side by side from two minimum widths with a gap', async ({ page }) => {
    await sizeTo(page, await threshold(page));
    await expect(separator(page)).toBeVisible();
    const first = await page.locator('#example-split-primary').boundingBox();
    const handle = await separator(page).boundingBox();
    expect(handle.y).toBeCloseTo(first.y, 0);
  });

  test.describe('a split too narrow for two panes', () => {
    test.beforeEach(async ({ page }) => {
      await page.setViewportSize({ width: 375, height: 900 });
    });

    test('hides the separator', async ({ page }) => {
      await expect(separator(page)).toBeHidden();
    });

    test('stacks the panes', async ({ page }) => {
      await expect(separator(page)).toBeHidden();
      const first = await page.locator('#example-split-primary').boundingBox();
      const second = await page.locator('#example-split-second').boundingBox();
      expect(second.y).toBeGreaterThan(first.y + first.height);
    });

    test('has Tab move from the first pane to the second', async ({ page }) => {
      await expect(separator(page)).toBeHidden();
      await page.locator('#example-split-first').focus();
      await press(page, 'Tab');
      expect(await focused(page)).toBe('example-split-second');
    });
  });
});

test.describe('appearance', () => {
  test('the separator fills the gap between the panes', async ({ page }) => {
    const box = await separator(page).boundingBox();
    const primary = await page.locator('#example-split-primary').boundingBox();
    expect(box.width).toBeCloseTo(await px(split(page), '--armature-space-4'), 0);
    expect(box.x).toBeCloseTo(primary.x + primary.width, 0);
    expect(box.height).toBeCloseTo((await split(page).boundingBox()).height, 0);
  });

  test('the separator draws a line-coloured border-width line', async ({ page }) => {
    const handle = separator(page);
    expect(parseFloat(await pseudo(handle, '::after', 'borderInlineStartWidth'))).toBeCloseTo(await px(handle, '--armature-border-width'), 0);
    expect(await pseudo(handle, '::after', 'borderInlineStartColor')).toBe(await tokenValue(handle, 'color', '--armature-line'));
  });

  test('the hit area of the separator is target-size wide', async ({ page }) => {
    expect(parseFloat(await pseudo(separator(page), '::before', 'width'))).toBeCloseTo(await px(split(page), '--armature-target-size'), 0);
  });

  test('the separator shows the resize cursor', async ({ page }) => {
    expect(await separator(page).evaluate(el => getComputedStyle(el).cursor)).toBe('col-resize');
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
