const { test, expect, visitLive, tokenValue } = require('./helpers');

// The empty_state example: a titled empty state in a panel, a titled one in
// an inspector, and an untitled one, a single message, in a second panel.
const titled = page => page.locator('#example-empty-state');
const untitled = page => page.locator('#example-empty-state-untitled');
const colour = locator => locator.evaluate(el => getComputedStyle(el).color);

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=empty_state');
});

test('an untitled empty state shows its one message', async ({ page }) => {
  await expect(untitled(page)).toHaveText('Enquiries appear here as they arrive.');
});

test('an untitled empty state reads in ink', async ({ page }) => {
  const words = untitled(page).locator('.armature-empty-state-description');
  expect(await colour(words)).toBe(await tokenValue(untitled(page), 'color', '--armature-ink'));
});

test('a titled empty state keeps its explanation muted', async ({ page }) => {
  const words = titled(page).locator('.armature-empty-state-description');
  expect(await colour(words)).toBe(await tokenValue(titled(page), 'color', '--armature-muted'));
});

test('the page heading outline is the same with or without a title', async ({ page }) => {
  const headings = locator => locator.locator('h1, h2, h3, h4, h5, h6, [role=heading]');
  await expect(headings(untitled(page))).toHaveCount(0);
  await expect(headings(titled(page))).toHaveCount(0);
});
