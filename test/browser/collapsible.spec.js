const { test, expect } = require('./helpers');

// The collapsible example: Shipping starts open with a link inside; Returns
// and Care start closed. Redraw renders the example again.
const button = (page, name) => page.getByRole('button', { name, exact: true });
const content = (page, id) => page.locator(`#example-${id}-content`);

test.beforeEach(async ({ page }) => {
  await page.goto('/ui?node=collapsible');
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
});

test('each section is a button that says whether it is expanded and controls its content', async ({ page }) => {
  await expect(button(page, 'Shipping')).toHaveAttribute('aria-expanded', 'true');
  await expect(button(page, 'Shipping')).toHaveAttribute('aria-controls', 'example-shipping-content');
  await expect(content(page, 'shipping')).toBeVisible();
  await expect(button(page, 'Returns')).toHaveAttribute('aria-expanded', 'false');
  await expect(content(page, 'returns')).toHaveCount(0);
});

test('Enter shows and hides the content, and focus stays on the button', async ({ page }) => {
  await button(page, 'Returns').focus();
  await page.keyboard.press('Enter');
  await expect(button(page, 'Returns')).toHaveAttribute('aria-expanded', 'true');
  await expect(content(page, 'returns')).toBeVisible();
  await expect(button(page, 'Returns')).toBeFocused();
  await page.keyboard.press('Enter');
  await expect(button(page, 'Returns')).toHaveAttribute('aria-expanded', 'false');
  await expect(content(page, 'returns')).toHaveCount(0);
  await expect(button(page, 'Returns')).toBeFocused();
});

test('Space shows and hides the content too', async ({ page }) => {
  await button(page, 'Care').focus();
  await page.keyboard.press('Space');
  await expect(content(page, 'care')).toBeVisible();
  await expect(button(page, 'Care')).toBeFocused();
  await page.keyboard.press('Space');
  await expect(content(page, 'care')).toHaveCount(0);
});

test('Tab moves from an open section into its content, and past a closed one', async ({ page }) => {
  await button(page, 'Shipping').focus();
  await page.keyboard.press('Tab');
  await expect(page.getByRole('link', { name: 'Read the shipping terms' })).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(button(page, 'Returns')).toBeFocused();
  await page.keyboard.press('Tab');
  await expect(button(page, 'Care')).toBeFocused();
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

test('the chevron points to the inline end when collapsed and down when expanded', async ({ page }) => {
  expect(await chevron(button(page, 'Returns'))).toBe(-45);
  expect(await chevron(button(page, 'Shipping'))).toBe(45);
  await page.locator('html').evaluate(el => el.setAttribute('dir', 'rtl'));
  expect(await chevron(button(page, 'Returns'))).toBe(135);
  expect(await chevron(button(page, 'Shipping'))).toBe(45);
});

test('the button spans the row at the target size, and the content starts under its words', async ({ page }) => {
  const measured = await page.locator('#example-shipping').evaluate(section => {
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
  expect(measured.buttonWidth).toBeCloseTo(measured.sectionWidth, 0);
  expect(measured.height).toBeGreaterThanOrEqual(measured.target);
  expect(measured.contentStart).toBeCloseTo(measured.wordsStart, 0);
  expect(measured.weight).toBe('600');
  expect(measured.transition).toBe('0s');
});

test('hover shows the hover surface', async ({ page }) => {
  const colours = await button(page, 'Returns').evaluate(el => {
    const probe = document.createElement('span');
    probe.style.backgroundColor = 'var(--armature-hover)';
    el.parentElement.appendChild(probe);
    const hover = getComputedStyle(probe).backgroundColor;
    probe.remove();
    return hover;
  });
  await button(page, 'Returns').hover();
  await expect(button(page, 'Returns')).toHaveCSS('background-color', colours);
});

test.describe('disclosure atom', () => {
  test('Enter and Space expand and collapse it, keeping focus', async ({ page }) => {
    await page.goto('/ui?node=disclosure');
    await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
    const more = button(page, 'More options');
    await more.focus();
    await page.keyboard.press('Enter');
    await expect(more).toHaveAttribute('aria-expanded', 'true');
    await expect(page.locator('#example-disclosure-content')).toBeVisible();
    await page.keyboard.press('Space');
    await expect(more).toHaveAttribute('aria-expanded', 'false');
    await expect(page.locator('#example-disclosure-content')).toHaveCount(0);
    await expect(more).toBeFocused();
  });
});
