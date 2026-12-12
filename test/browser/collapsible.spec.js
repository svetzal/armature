const { test, expect, visitLive, tokenValue } = require('./helpers');

// The collapsible example: Shipping starts open with a link inside; Returns
// and Care start closed. Redraw renders the example again.
const button = (page, name) => page.getByRole('button', { name, exact: true });
const content = (page, id) => page.locator(`#example-${id}-content`);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=collapsible');
});

test('an open section says it is expanded', async ({ page }) => {
  await expect(button(page, 'Shipping')).toHaveAttribute('aria-expanded', 'true');
});

test('the button of a section controls its content', async ({ page }) => {
  await expect(button(page, 'Shipping')).toHaveAttribute('aria-controls', 'example-shipping-content');
});

test('an open section shows its content', async ({ page }) => {
  await expect(content(page, 'shipping')).toBeVisible();
});

test('a closed section says it is collapsed', async ({ page }) => {
  await expect(button(page, 'Returns')).toHaveAttribute('aria-expanded', 'false');
});

test('a closed section leaves its content out of the page', async ({ page }) => {
  await expect(content(page, 'returns')).toHaveCount(0);
});

for (const [key, name, id] of [['Enter', 'Returns', 'returns'], ['Space', 'Care', 'care']]) {
  test.describe(`${key} on a closed section`, () => {
    test.beforeEach(async ({ page }) => {
      await button(page, name).focus();
      await page.keyboard.press(key);
      await expect(button(page, name)).toHaveAttribute('aria-expanded', 'true');
    });

    test('shows the content', async ({ page }) => {
      await expect(content(page, id)).toBeVisible();
    });

    test('keeps focus on the button', async ({ page }) => {
      await expect(button(page, name)).toBeFocused();
    });
  });

  test.describe(`${key} on an open section`, () => {
    test.beforeEach(async ({ page }) => {
      await button(page, name).focus();
      await page.keyboard.press(key);
      await expect(button(page, name)).toHaveAttribute('aria-expanded', 'true');
      await page.keyboard.press(key);
      await expect(button(page, name)).toHaveAttribute('aria-expanded', 'false');
    });

    test('hides the content', async ({ page }) => {
      await expect(content(page, id)).toHaveCount(0);
    });

    test('keeps focus on the button', async ({ page }) => {
      await expect(button(page, name)).toBeFocused();
    });
  });
}

test('Tab moves from an open section into its content', async ({ page }) => {
  await button(page, 'Shipping').focus();
  await page.keyboard.press('Tab');
  await expect(page.getByRole('link', { name: 'Read the shipping terms' })).toBeFocused();
});

test('Tab moves from the content to the next section', async ({ page }) => {
  await page.getByRole('link', { name: 'Read the shipping terms' }).focus();
  await page.keyboard.press('Tab');
  await expect(button(page, 'Returns')).toBeFocused();
});

test('Tab moves past a closed section', async ({ page }) => {
  await button(page, 'Returns').focus();
  await page.keyboard.press('Tab');
  await expect(button(page, 'Care')).toBeFocused();
});

test('Shift+Tab moves back past a closed section', async ({ page }) => {
  await button(page, 'Care').focus();
  await page.keyboard.press('Shift+Tab');
  await expect(button(page, 'Returns')).toBeFocused();
});

test('arrow keys do not move between the sections of an accordion', async ({ page }) => {
  await button(page, 'Returns').focus();
  await page.keyboard.press('ArrowDown');
  await expect(button(page, 'Returns')).toBeFocused();
  await page.keyboard.press('ArrowUp');
  await expect(button(page, 'Returns')).toBeFocused();
});

test('a redraw leaves open sections open', async ({ page }) => {
  await button(page, 'Care').click();
  await page.getByRole('button', { name: 'Redraw' }).click();
  await expect(page.getByText('Redrawn 1 times.')).toBeVisible();
  await expect(content(page, 'shipping')).toBeVisible();
  await expect(content(page, 'care')).toBeVisible();
  await expect(button(page, 'Care')).toHaveAttribute('aria-expanded', 'true');
});

async function chevron(locator) {
  return locator.evaluate(el => {
    const style = getComputedStyle(el, '::before');
    const [a, b] = new DOMMatrix(style.transform).toString().match(/-?[\d.e-]+/g).map(Number);
    return Math.round(Math.atan2(b, a) * 180 / Math.PI);
  });
}

test('a collapsed chevron points to the inline end', async ({ page }) => {
  expect(await chevron(button(page, 'Returns'))).toBe(-45);
  await page.locator('html').evaluate(el => el.setAttribute('dir', 'rtl'));
  expect(await chevron(button(page, 'Returns'))).toBe(135);
});

test('an expanded chevron points down', async ({ page }) => {
  expect(await chevron(button(page, 'Shipping'))).toBe(45);
  await page.locator('html').evaluate(el => el.setAttribute('dir', 'rtl'));
  expect(await chevron(button(page, 'Shipping'))).toBe(45);
});

const measure = page => page.locator('#example-shipping').evaluate(section => {
  const button = section.querySelector('button');
  const words = button.querySelector('span').getBoundingClientRect();
  const text = section.querySelector('#example-shipping-content p').getBoundingClientRect();
  const probe = document.createElement('div');
  probe.style.blockSize = 'var(--armature-target-size)';
  section.appendChild(probe);
  const target = probe.getBoundingClientRect().height;
  probe.remove();
  const style = getComputedStyle(button);
  return {
    buttonWidth: button.getBoundingClientRect().width,
    sectionWidth: section.getBoundingClientRect().width,
    height: button.getBoundingClientRect().height,
    target,
    wordsStart: words.left,
    contentStart: text.left,
    weight: style.fontWeight,
    transition: style.transitionDuration
  };
});

test('the button spans the row', async ({ page }) => {
  const measured = await measure(page);
  expect(measured.buttonWidth).toBeCloseTo(measured.sectionWidth, 0);
});

test('the button meets the target size', async ({ page }) => {
  const measured = await measure(page);
  expect(measured.height).toBeGreaterThanOrEqual(measured.target);
});

test('the content starts under the words of the button', async ({ page }) => {
  const measured = await measure(page);
  expect(measured.contentStart).toBeCloseTo(measured.wordsStart, 0);
});

test('the button is semibold', async ({ page }) => {
  expect((await measure(page)).weight).toBe('600');
});

test('the button changes without a transition', async ({ page }) => {
  expect((await measure(page)).transition).toBe('0s');
});

test('hover shows the hover surface', async ({ page }) => {
  const hover = await tokenValue(button(page, 'Returns').locator('..'), 'background-color', '--armature-hover');
  await button(page, 'Returns').hover();
  await expect(button(page, 'Returns')).toHaveCSS('background-color', hover);
});

test.describe('disclosure atom', () => {
  const more = page => button(page, 'More options');
  const details = page => page.locator('#example-disclosure-content');

  test.beforeEach(async ({ page }) => {
    await visitLive(page, '/ui?node=disclosure');
    await more(page).focus();
    await page.keyboard.press('Enter');
    await expect(more(page)).toHaveAttribute('aria-expanded', 'true');
  });

  test('Enter expands it', async ({ page }) => {
    await expect(details(page)).toBeVisible();
  });

  test('Space collapses it', async ({ page }) => {
    await page.keyboard.press('Space');
    await expect(more(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(details(page)).toHaveCount(0);
  });

  test('a key press keeps focus on the button', async ({ page }) => {
    await page.keyboard.press('Space');
    await expect(more(page)).toHaveAttribute('aria-expanded', 'false');
    await expect(more(page)).toBeFocused();
  });
});
