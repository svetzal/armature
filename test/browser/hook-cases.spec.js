const { test, expect } = require('./helpers');

// The browser's side of the rules the hooks share with the server render.
// The /hook-cases page renders every case of Armature.HookCases with its
// expected result; test/components/hook_cases_test.exs holds the server to
// the same cases.
test.beforeEach(async ({ page }) => {
  await page.goto('/hook-cases');
});

test('the timestamp hook writes the words of every shared case', async ({ page }) => {
  const { actual, expected } = await page.evaluate(async () => {
    const { default: Hook } = await import('/assets/armature-timestamp.js');
    const cases = [...document.querySelectorAll('[data-case=relative]')];
    return {
      expected: cases.map(({ dataset }) => ({ name: dataset.name, words: dataset.words })),
      actual: cases.map(element => {
        const el = element.querySelector('time');
        const words = el.querySelector('.armature-timestamp-relative');
        words.textContent = '';
        Object.assign(Object.create(Hook), { el }).render(Date.parse(element.dataset.now));
        return { name: element.dataset.name, words: words.textContent };
      }),
    };
  });

  expect(expected.length).toBeGreaterThan(0);
  expect(actual).toEqual(expected);
});

test('the slider hook shows the value of every shared case', async ({ page }) => {
  const { actual, expected } = await page.evaluate(async () => {
    const { default: Hook } = await import('/assets/armature-slider.js');
    const cases = [...document.querySelectorAll('[data-case=slider]')];
    return {
      expected: cases.map(({ dataset }) => ({
        name: dataset.name,
        value: dataset.value,
        words: `${dataset.value}%`,
        valueText: `${dataset.value}%`,
        fill: `armature-slider armature-slider-at-${dataset.share}`,
      })),
      actual: cases.map(element => {
        const el = element.querySelector('.armature-slider');
        const input = el.querySelector('input');
        const words = element.querySelector('.armature-slider-value');
        // Start from what the case gives, not from what the server settled.
        el.className = 'armature-slider';
        input.removeAttribute('aria-valuetext');
        words.textContent = '';
        input.value = element.dataset.given ?? '';
        Object.assign(Object.create(Hook), { el }).mounted();
        return {
          name: element.dataset.name,
          value: input.value,
          words: words.textContent,
          valueText: input.getAttribute('aria-valuetext'),
          fill: el.className,
        };
      }),
    };
  });

  expect(expected.length).toBeGreaterThan(0);
  expect(actual).toEqual(expected);
});

test.describe('slider keys', () => {
  // Mounts the hook on a case's slider, focuses it and counts its changes.
  async function mountSlider(page, name) {
    const input = page.locator(`[data-case=slider][data-name="${name}"] input`);
    await input.evaluate(async element => {
      const { default: Hook } = await import('/assets/armature-slider.js');
      Object.assign(Object.create(Hook), { el: element.closest('.armature-slider') }).mounted();
      element.dataset.changes = '0';
      element.addEventListener('change', () => {
        element.dataset.changes = String(Number(element.dataset.changes) + 1);
      });
    });
    await input.focus();
    return input;
  }

  test('End on the last step short of the maximum sends no change', async ({ page }) => {
    const input = await mountSlider(page, 'on the last step short of the maximum');
    await page.keyboard.press('End');
    await expect(input).toHaveValue('80');
    await expect(input).toHaveAttribute('data-changes', '0');
  });

  test('Right moves from the current value when any step is allowed', async ({ page }) => {
    const input = await mountSlider(page, 'any step');
    await page.keyboard.press('ArrowRight');
    await expect(input).toHaveValue('34.3');
    await expect(input).toHaveAttribute('data-changes', '1');
  });
});
