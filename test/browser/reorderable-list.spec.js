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
  test('the list is named by its label', async ({ page }) => {
    await expect(list(page)).toBeVisible();
  });

  test('the list is described by the hint', async ({ page }) => {
    await expect(list(page)).toHaveAccessibleDescription(/^To move an item, press Space or Enter/);
  });

  test('the list holds each queue as an item', async ({ page }) => {
    await expect(list(page).getByRole('listitem')).toHaveCount(7);
  });

  test('the hint is visible', async ({ page }) => {
    await expect(page.locator('#example-queues-hint')).toBeVisible();
  });

  test('a move button is named Move followed by its label', async ({ page }) => {
    await expect(row(page, 'Invoices').getByRole('button')).toHaveAccessibleName('Move Invoices');
  });

  test('a move button is a toggle', async ({ page }) => {
    await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
  });

  test('a move button is described by the hint', async ({ page }) => {
    await expect(move(page, 'Invoices')).toHaveAccessibleDescription(/^To move an item/);
  });

  test('the icon of a move button is hidden from assistive technology', async ({ page }) => {
    await expect(move(page, 'Invoices').locator('.armature-icon')).toHaveAttribute('aria-hidden', 'true');
  });

  test('the status is polite', async ({ page }) => {
    await expect(status(page)).toHaveAttribute('role', 'status');
    await expect(status(page)).toHaveAttribute('aria-live', 'polite');
  });

  test('the status is empty at first', async ({ page }) => {
    await expect(status(page)).toHaveText('');
  });

  test('the status is hidden visually', async ({ page }) => {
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

  test.describe('Space on a move button', () => {
    test.beforeEach(async ({ page }) => {
      await pickUp(page, 'Invoices');
    });

    test('announces the item it picks up', async ({ page }) => {
      await expect(status(page)).toHaveText('Picked up Invoices. Position 2 of 7.');
    });

    test('marks the row as picked', async ({ page }) => {
      await expect(row(page, 'Invoices')).toHaveAttribute('data-armature-picked', '');
    });
  });

  test.describe('Down with an item picked up', () => {
    test.beforeEach(async ({ page }) => {
      await pickUp(page, 'Invoices');
      await page.keyboard.press('ArrowDown');
    });

    test('moves the item one place at a time', async ({ page }) => {
      await expect(status(page)).toHaveText('Moved Invoices to position 3 of 7.');
      await page.keyboard.press('ArrowDown');
      await expect(status(page)).toHaveText('Moved Invoices to position 4 of 7.');
    });

    test('keeps focus on the move button', async ({ page }) => {
      await expect(status(page)).toHaveText('Moved Invoices to position 3 of 7.');
      await expect(move(page, 'Invoices')).toBeFocused();
    });
  });

  test.describe('Space with a moved item picked up', () => {
    test.beforeEach(async ({ page }) => {
      await pickUp(page, 'Invoices');
      await page.keyboard.press('ArrowDown');
      await page.keyboard.press('ArrowDown');
      await page.keyboard.press('Space');
      // The server has answered the drop.
      await expect(note(page)).toHaveText('Moved Invoices to position 4.');
    });

    test('announces the place of the drop', async ({ page }) => {
      await expect(status(page)).toHaveText('Dropped Invoices at position 4 of 7.');
    });

    test('releases the move button', async ({ page }) => {
      await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'false');
    });

    test('takes the picked mark off the row', async ({ page }) => {
      await expect(row(page, 'Invoices')).not.toHaveAttribute('data-armature-picked', /.*/);
    });

    test('keeps focus on the move button', async ({ page }) => {
      await expect(move(page, 'Invoices')).toBeFocused();
    });

    test('leaves the item in its new place', async ({ page }) => {
      expect(await order(page)).toEqual(['Inbox', 'Receipts', 'Contracts', 'Invoices', 'Reports', 'Drafts', 'Archive']);
    });

    test('has the server keep the new position', async ({ page }) => {
      await expect(row(page, 'Invoices')).toHaveAttribute('data-armature-position', '4');
    });
  });

  test('Enter picks up the item', async ({ page }) => {
    await move(page, 'Reports').focus();
    await page.keyboard.press('Enter');
    await expect(move(page, 'Reports')).toHaveAttribute('aria-pressed', 'true');
  });

  test('Enter drops the picked item', async ({ page }) => {
    await pickUp(page, 'Reports');
    await page.keyboard.press('ArrowUp');
    await page.keyboard.press('Enter');
    await expect(note(page)).toHaveText('Moved Reports to position 4.');
  });

  test('Home moves the picked item to the top', async ({ page }) => {
    await pickUp(page, 'Receipts');
    await page.keyboard.press('Home');
    await expect(status(page)).toHaveText('Moved Receipts to position 1 of 7.');
    expect((await order(page))[0]).toBe('Receipts');
  });

  test('End moves the picked item to the bottom', async ({ page }) => {
    await pickUp(page, 'Receipts');
    await page.keyboard.press('End');
    await expect(status(page)).toHaveText('Moved Receipts to position 7 of 7.');
    expect((await order(page))[6]).toBe('Receipts');
  });

  for (const [place, label, key, position] of [['top', 'Inbox', 'ArrowUp', 1], ['bottom', 'Archive', 'ArrowDown', 7]]) {
    test(`at the ${place} an item stays where it is`, async ({ page }) => {
      await pickUp(page, label);
      await page.keyboard.press(key);
      await expect(status(page)).toHaveText(`Picked up ${label}. Position ${position} of 7.`);
      expect(await order(page)).toEqual(QUEUES);
    });
  }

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
  test.describe('while an item is picked up', () => {
    test.beforeEach(async ({ page }) => {
      await pickUp(page, 'Invoices');
      await page.keyboard.press('ArrowDown');
      // A redraw from the server, as when someone else changes the list.
      await page.locator('#example-add-queue').evaluate(button => button.click());
      await expect(note(page)).toHaveText('Added Queue 1.');
      await expect(list(page).getByRole('listitem')).toHaveCount(8);
    });

    test('keeps the item picked up', async ({ page }) => {
      await expect(move(page, 'Invoices')).toHaveAttribute('aria-pressed', 'true');
    });

    test('keeps focus on the move button', async ({ page }) => {
      await expect(move(page, 'Invoices')).toBeFocused();
    });

    test('puts the item at the place the redraw gives it', async ({ page }) => {
      expect((await order(page))[1]).toBe('Invoices');
    });

    test('lets Down move the item from the place the redraw gives it', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await expect(status(page)).toHaveText('Moved Invoices to position 3 of 8.');
    });

    test('has Escape put the item back at the place the redraw gives it', async ({ page }) => {
      await page.keyboard.press('ArrowDown');
      await page.keyboard.press('Escape');
      await expect(status(page)).toHaveText('Cancelled. Invoices is back at position 2 of 8.');
    });
  });

  test.describe('after a drop the server accepts', () => {
    test.beforeEach(async ({ page }) => {
      await page.locator('#example-add-queue').click();
      await pickUp(page, 'Queue 1');
      await page.keyboard.press('Home');
      await page.keyboard.press('Space');
      await expect(note(page)).toHaveText('Moved Queue 1 to position 1.');
    });

    test('keeps the order of the list', async ({ page }) => {
      expect((await order(page))[0]).toBe('Queue 1');
    });

    test('keeps focus on the move button', async ({ page }) => {
      await expect(move(page, 'Queue 1')).toBeFocused();
    });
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

  test('a click with no drag picks up the item', async ({ page }) => {
    await move(page, 'Contracts').click();
    await expect(move(page, 'Contracts')).toHaveAttribute('aria-pressed', 'true');
  });

  test('a second click drops the item', async ({ page }) => {
    await move(page, 'Contracts').click();
    await page.keyboard.press('ArrowUp');
    await move(page, 'Contracts').click();
    await expect(note(page)).toHaveText('Moved Contracts to position 3.');
  });
});

test.describe('appearance', () => {
  test('a row is paper', async ({ page }) => {
    const paper = await tokenValue(row(page, 'Inbox'), 'background-color', '--armature-paper');
    await expect(row(page, 'Inbox')).toHaveCSS('background-color', paper);
  });

  test('a row has a line border', async ({ page }) => {
    const line = await tokenValue(row(page, 'Inbox'), 'border-top-color', '--armature-line');
    await expect(row(page, 'Inbox')).toHaveCSS('border-top-color', line);
  });

  test('the picked row is selected', async ({ page }) => {
    const selected = await tokenValue(row(page, 'Inbox'), 'background-color', '--armature-selected');
    await pickUp(page, 'Inbox');
    await expect(row(page, 'Inbox')).toHaveCSS('background-color', selected);
  });

  test('the picked row has a selected-cue border', async ({ page }) => {
    const cue = await tokenValue(row(page, 'Inbox'), 'border-top-color', '--armature-selected-cue');
    await pickUp(page, 'Inbox');
    await expect(row(page, 'Inbox')).toHaveCSS('border-top-color', cue);
  });

  test('the move button shows it can be grabbed', async ({ page }) => {
    await expect(move(page, 'Inbox')).toHaveCSS('cursor', 'grab');
  });

  test('the move button does not scroll on touch', async ({ page }) => {
    await expect(move(page, 'Inbox')).toHaveCSS('touch-action', 'none');
  });

  test('each row stands below the one before it', async ({ page }) => {
    const first = await row(page, 'Inbox').boundingBox();
    const second = await row(page, 'Invoices').boundingBox();
    expect(second.y).toBeGreaterThan(first.y + first.height);
  });

  test('the move button stands at the inline start of its row', async ({ page }) => {
    const button = await move(page, 'Inbox').boundingBox();
    const words = await row(page, 'Inbox').locator('.armature-reorderable-content').boundingBox();
    expect(button.x).toBeLessThan(words.x);
  });

  test('the move button is at least 24 pixels high', async ({ page }) => {
    const button = await move(page, 'Inbox').boundingBox();
    expect(button.height).toBeGreaterThanOrEqual(24);
  });
});
