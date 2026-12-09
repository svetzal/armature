const { test, expect, visitLive, tokenValue } = require('./helpers');

// The UX contract's Reorderable list, on the reorderable_list example:
// seven queues the server keeps in order, refusing any move that takes
// Archive off the last place.
const QUEUES = ['Inbox', 'Invoices', 'Receipts', 'Contracts', 'Reports', 'Drafts', 'Archive'];
const list = page => page.getByRole('list', { name: 'Queue order' });
const move = (page, label) => page.getByRole('button', { name: `Move ${label}` });
const row = (page, label) => page.locator(`#example-queue-${label.toLowerCase()}`);
const status = page => page.locator('#example-queues-status');
const note = page => page.locator('#example-queue-note');
const order = page => list(page).locator('li').evaluateAll(items => items.map(item => item.dataset.label));

const pickUp = async (page, label) => {
  await move(page, label).focus();
  await page.keyboard.press('Space');
  await expect(move(page, label)).toHaveAttribute('aria-pressed', 'true');
};

test.beforeEach(async ({ page }) => {
  await visitLive(page, '/ui?node=reorderable_list');
});

test.describe('semantics', () => {
  test('a list named by its label and described by the hint', async ({ page }) => {
    await expect(list(page)).toHaveAccessibleDescription(/^To move an item, press Space or Enter/);
    await expect(list(page).getByRole('listitem')).toHaveCount(7);
    await expect(page.locator('#example-queues-hint')).toBeVisible();
  });

  test('each move button is a toggle named Move and its label, described by the hint', async ({ page }) => {
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
    await expect(move(page, 'Invoices')).toHaveAccessibleDescription(/^To move an item/);
    await expect(move(page, 'Invoices').locator('.armature-icon')).toHaveAttribute('aria-hidden', 'true');
  });

  test('the status is polite, hidden visually and empty at first', async ({ page }) => {
    await expect(status(page)).toHaveAttribute('role', 'status');
    await expect(status(page)).toHaveAttribute('aria-live', 'polite');
    await expect(status(page)).toHaveText('');
    await expect(status(page)).toHaveClass(/armature-sr-only/);
  });
});

test.describe('keys', () => {
  test('each move button is a Tab stop in the list order', async ({ page }) => {
    await move(page, 'Inbox').focus();
    await page.keyboard.press('Tab');
    await expect(move(page, 'Invoices')).toBeFocused();
    await page.keyboard.press('Tab');
    await expect(move(page, 'Receipts')).toBeFocused();
  });

  test('Space picks up, Down moves, Space drops, and the server keeps the order', async ({ page }) => {
    await pickUp(page, 'Invoices');
    await expect(status(page)).toHaveText('Picked up Invoices. Position 2 of 7.');
    await expect(row(page, 'Invoices')).toHaveAttribute('data-armature-picked', '');
    await page.keyboard.press('ArrowDown');
    await expect(status(page)).toHaveText('Moved Invoices to position 3 of 7.');
    await expect(move(page, 'Invoices')).toBeFocused();
    await page.keyboard.press('ArrowDown');
    await expect(status(page)).toHaveText('Moved Invoices to position 4 of 7.');
    await page.keyboard.press('Space');
    await expect(status(page)).toHaveText('Dropped Invoices at position 4 of 7.');
    await expect(note(page)).toHaveText('Moved Invoices to position 4.');
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
    await expect(row(page, 'Invoices')).not.toHaveAttribute('data-armature-picked', /.*/);
    await expect(move(page, 'Invoices')).toBeFocused();
    expect(await order(page)).toEqual(['Inbox', 'Receipts', 'Contracts', 'Invoices', 'Reports', 'Drafts', 'Archive']);
    await expect(row(page, 'Invoices')).toHaveAttribute('data-armature-position', '4');
  });

  test('Enter picks up and drops as Space does', async ({ page }) => {
    await move(page, 'Reports').focus();
    await page.keyboard.press('Enter');
    await expect(move(page, 'Reports')).toHaveAttribute('aria-pressed', 'true');
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('Enter');
    await expect(note(page)).toHaveText('Moved Reports to position 4.');
  });

  test('Home and End move to the top and the bottom', async ({ page }) => {
    await pickUp(page, 'Receipts');
    await page.keyboard.press('Home');
    await expect(status(page)).toHaveText('Moved Receipts to position 1 of 7.');
    expect((await order(page))[0]).toBe('Receipts');
    await page.keyboard.press('End');
    await expect(status(page)).toHaveText('Moved Receipts to position 7 of 7.');
    expect((await order(page))[6]).toBe('Receipts');
  });

  test('at the top or the bottom an item stays where it is', async ({ page }) => {
    await pickUp(page, 'Inbox');
    await page.keyboard.press('ArrowUp');
    await expect(status(page)).toHaveText('Picked up Inbox. Position 1 of 7.');
    expect(await order(page)).toEqual(QUEUES);
  });

  test('Escape puts the item back where it was picked up', async ({ page }) => {
    await pickUp(page, 'Invoices');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Escape');
    await expect(status(page)).toHaveText('Cancelled. Invoices is back at position 2 of 7.');
    expect(await order(page)).toEqual(QUEUES);
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
    await expect(move(page, 'Invoices')).toBeFocused();
    await expect(note(page)).toHaveText('Archive stays last.');
  });

  test('focus leaving the move button cancels the move', async ({ page }) => {
    await pickUp(page, 'Invoices');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Tab');
    await expect(status(page)).toHaveText('Cancelled. Invoices is back at position 2 of 7.');
    expect(await order(page)).toEqual(QUEUES);
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
  });

  test('a drop where the item started sends nothing', async ({ page }) => {
    await pickUp(page, 'Drafts');
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('ArrowDown');
    await page.keyboard.press('Space');
    await expect(status(page)).toHaveText('Dropped Drafts at position 6 of 7.');
    await expect(note(page)).toHaveText('Archive stays last.');
  });

  test('a move the server refuses goes back', async ({ page }) => {
    await pickUp(page, 'Archive');
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('Space');
    await expect(note(page)).toHaveText('Archive stays last, so that move was refused.');
    await expect.poll(() => order(page)).toEqual(QUEUES);
    await expect(move(page, 'Archive')).toBeFocused();
  });
});

test.describe('a redraw', () => {
  test('keeps the picked item picked up, at the place the redraw gives it', async ({ page }) => {
    await pickUp(page, 'Invoices');
    await page.keyboard.press('ArrowDown');
    // A redraw from the server, as when someone else changes the list.
    await page.locator('#example-add-queue').evaluate(button => button.click());
    await expect(note(page)).toHaveText('Added Queue 1.');
    await expect(list(page).getByRole('listitem')).toHaveCount(8);
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'true');
    await expect(move(page, 'Invoices')).toBeFocused();
    expect((await order(page))[1]).toBe('Invoices');
    await page.keyboard.press('ArrowDown');
    await expect(status(page)).toHaveText('Moved Invoices to position 3 of 8.');
    await page.keyboard.press('Escape');
    await expect(status(page)).toHaveText('Cancelled. Invoices is back at position 2 of 8.');
  });

  test('after a drop the server accepts, the list keeps its order and the item keeps focus', async ({ page }) => {
    await page.locator('#example-add-queue').click();
    await pickUp(page, 'Queue 1');
    await page.keyboard.press('Home');
    await page.keyboard.press('Space');
    await expect(note(page)).toHaveText('Moved Queue 1 to position 1.');
    expect((await order(page))[0]).toBe('Queue 1');
    await expect(move(page, 'Queue 1')).toBeFocused();
  });
});

test.describe('pointer', () => {
  const centre = async locator => {
    const box = await locator.boundingBox();
    return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
  };

  test('a drag from a move button moves the item to the place under the pointer', async ({ page }) => {
    const from = await centre(move(page, 'Invoices'));
    const to = await centre(row(page, 'Reports'));
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(from.x, from.y + 10, { steps: 2 });
    await expect(status(page)).toContainText('Invoices');
    await expect(page.locator('#example-queues')).toHaveAttribute('data-armature-dragging', '');
    await page.mouse.move(from.x, to.y + 4, { steps: 8 });
    await page.mouse.up();
    await expect(status(page)).toHaveText('Dropped Invoices at position 5 of 7.');
    await expect(note(page)).toHaveText('Moved Invoices to position 5.');
    expect(await order(page)).toEqual(['Inbox', 'Receipts', 'Contracts', 'Reports', 'Invoices', 'Drafts', 'Archive']);
    await expect(page.locator('#example-queues')).not.toHaveAttribute('data-armature-dragging', /.*/);
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
  });

  test('a drag that does not start on a move button moves nothing', async ({ page }) => {
    const from = await centre(row(page, 'Invoices').locator('.armature-reorderable-content'));
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(from.x, from.y + 120, { steps: 6 });
    await page.mouse.up();
    expect(await order(page)).toEqual(QUEUES);
    await expect(status(page)).toHaveText('');
  });

  test('Escape during a drag puts the item back', async ({ page }) => {
    const from = await centre(move(page, 'Invoices'));
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(from.x, from.y + 130, { steps: 6 });
    await page.keyboard.press('Escape');
    await expect(status(page)).toHaveText('Cancelled. Invoices is back at position 2 of 7.');
    await page.mouse.up();
    expect(await order(page)).toEqual(QUEUES);
    await expect(note(page)).toHaveText('Archive stays last.');
  });

  test('a press anywhere but the move button puts a picked item back', async ({ page }) => {
    await pickUp(page, 'Invoices');
    await page.keyboard.press('ArrowDown');
    await note(page).click();
    await expect(status(page)).toHaveText('Cancelled. Invoices is back at position 2 of 7.');
    expect(await order(page)).toEqual(QUEUES);
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
  });

  test('a click with no drag picks up, and a second click drops', async ({ page }) => {
    await move(page, 'Contracts').click();
    await expect(move(page, 'Contracts')).toHaveAttribute('aria-pressed', 'true');
    await page.keyboard.press('ArrowUp');
    await move(page, 'Contracts').click();
    await expect(note(page)).toHaveText('Moved Contracts to position 3.');
  });
});

test.describe('appearance', () => {
  test('rows are paper with a line border, and the picked row is selected in a selected-cue border', async ({ page }) => {
    const paper = await tokenValue(row(page, 'Inbox'), 'background-color', '--armature-paper');
    const line = await tokenValue(row(page, 'Inbox'), 'border-top-color', '--armature-line');
    const selected = await tokenValue(row(page, 'Inbox'), 'background-color', '--armature-selected');
    const cue = await tokenValue(row(page, 'Inbox'), 'border-top-color', '--armature-selected-cue');
    await expect(row(page, 'Inbox')).toHaveCSS('background-color', paper);
    await expect(row(page, 'Inbox')).toHaveCSS('border-top-color', line);
    await pickUp(page, 'Inbox');
    await expect(row(page, 'Inbox')).toHaveCSS('background-color', selected);
    await expect(row(page, 'Inbox')).toHaveCSS('border-top-color', cue);
  });

  test('the move button shows it can be grabbed and does not scroll on touch', async ({ page }) => {
    await expect(move(page, 'Inbox')).toHaveCSS('cursor', 'grab');
    await expect(move(page, 'Inbox')).toHaveCSS('touch-action', 'none');
  });

  test('rows stand one per row, the move button at the inline start', async ({ page }) => {
    const first = await row(page, 'Inbox').boundingBox();
    const second = await row(page, 'Invoices').boundingBox();
    const button = await move(page, 'Inbox').boundingBox();
    const words = await row(page, 'Inbox').locator('.armature-reorderable-content').boundingBox();
    expect(second.y).toBeGreaterThan(first.y + first.height);
    expect(button.x).toBeLessThan(words.x);
    expect(button.height).toBeGreaterThanOrEqual(24);
  });
});
