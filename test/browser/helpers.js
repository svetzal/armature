const { test: base, expect } = require('@playwright/test');

// Fail every browser scenario on uncaught JS errors, failed assets or CSP errors.
const test = base.extend({
  page: async ({ page }, use) => {
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    page.on('console', message => {
      if (message.type() === 'error') errors.push(message.text());
    });
    page.on('response', response => {
      if (response.status() >= 400) errors.push(`${response.status()} ${response.url()}`);
    });
    await use(page);
    expect(errors).toEqual([]);
  },
});

// The LiveView is connected once its root carries phx-connected.
async function connected(page) {
  await expect(page.locator('[data-phx-main]')).toHaveClass(/phx-connected/);
}

async function visitLive(page, path) {
  await page.goto(path);
  await connected(page);
}

// The computed value of a token for a CSS property, as resolved inside scope.
// The probe stays inside scope because themes re-declare tokens there.
async function tokenValue(scope, property, token) {
  return scope.evaluate((element, [name, value]) => {
    const probe = document.createElement('span');
    probe.style.setProperty(name, `var(${value})`);
    element.appendChild(probe);
    const resolved = getComputedStyle(probe).getPropertyValue(name);
    probe.remove();
    return resolved;
  }, [property, token]);
}

// The overlay shadow a popup casts, from the contract's tokens, resolved in
// scope: no offset across, --armature-space-1 down, a --armature-space-3
// blur, in --armature-shadow.
async function overlayShadow(scope) {
  return scope.evaluate(element => {
    const probe = document.createElement('span');
    probe.style.boxShadow = 'var(--armature-space-zero) var(--armature-space-1) var(--armature-space-3) var(--armature-shadow)';
    element.appendChild(probe);
    const resolved = getComputedStyle(probe).boxShadow;
    probe.remove();
    return resolved;
  });
}

async function appearance(locator) {
  return locator.evaluate(element => {
    const style = getComputedStyle(element);
    return { background: style.backgroundColor, color: style.color, scheme: style.colorScheme };
  });
}

async function resize(page, selector, width) {
  await page.locator(selector).evaluate((element, value) => {
    element.style.width = `${value}px`;
  }, width);
  await expect.poll(() => page.locator(selector).evaluate(el => el.getBoundingClientRect().width))
    .toBeCloseTo(width, 0);
}

module.exports = { test, expect, appearance, overlayShadow, resize, connected, visitLive, tokenValue };
