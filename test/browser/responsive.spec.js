const { test, expect, resize, visitLive } = require('./helpers');

async function box(page, selector) { return page.locator(selector).boundingBox(); }

for (const theme of ['light', 'dark']) {
  for (const [width, railWidth] of [[801, 210], [799, 155], [521, 155], [519, 519]]) {
    test.describe(`shell in a ${width}px container (${theme})`, () => {
      test.beforeEach(async ({ page }) => {
        await page.goto(`/fixtures?theme=${theme}`);
        await resize(page, '#shell-host', width);
        await expect.poll(async () => (await box(page, '#shell-rail')).width).toBeCloseTo(railWidth, 0);
      });

      test(`sizes the rail to ${railWidth}px whatever the viewport`, async ({ page }) => {
        expect((await box(page, '#shell-rail')).width).toBeCloseTo(railWidth, 0);
        expect(page.viewportSize().width).toBe(1280);
      });

      test(`puts the main area ${width < 520 ? 'below' : 'beside'} the rail`, async ({ page }) => {
        const rail = await box(page, '#shell-rail');
        const main = await box(page, '#shell .armature-app-shell-main');
        if (width < 520) expect(main.y).toBeGreaterThanOrEqual(rail.y + rail.height);
        else expect(main.x).toBeGreaterThanOrEqual(rail.x + rail.width);
      });

      test('keeps the main navigation visible', async ({ page }) => {
        await expect(page.getByRole('navigation', { name: 'Main' }).getByRole('link', { name: 'Overview' })).toBeVisible();
      });

      test('has one main landmark', async ({ page }) => {
        await expect(page.getByRole('main')).toHaveCount(1);
      });
    });
  }

  test(`navigation switches to a usable native picker at 760 (${theme})`, async ({ page }) => {
    await page.goto(`/fixtures?theme=${theme}`);
    await resize(page, '#nav-host', 761);
    await expect(page.locator('#navigation nav')).toBeVisible();
    await expect(page.locator('#navigation-choice')).toBeHidden();
    await resize(page, '#nav-host', 759);
    await expect(page.locator('#navigation nav')).toBeHidden();
    const picker = page.locator('#navigation-choice');
    await expect(picker).toBeVisible();
    await expect(picker).toHaveAccessibleName('Examples');
    await picker.selectOption('/fixtures?destination=second');
    // A controller owns navigation here; native submit carries the selected destination.
    await page.locator('#navigation-go').click();
    await expect(page).toHaveURL(/destination=%2Ffixtures%3Fdestination%3Dsecond/);
  });

  test(`grid has two columns above 520 (${theme})`, async ({ page }) => {
    await page.goto(`/fixtures?theme=${theme}`);
    await resize(page, '#grid-host', 521);
    const first = await box(page, '#first-panel');
    const second = await box(page, '#second-panel');
    expect(second.y).toBeCloseTo(first.y, 0);
    expect(second.x).toBeGreaterThan(first.x + first.width);
  });

  test(`grid has one column below 520 (${theme})`, async ({ page }) => {
    await page.goto(`/fixtures?theme=${theme}`);
    await resize(page, '#grid-host', 519);
    const first = await box(page, '#first-panel');
    const second = await box(page, '#second-panel');
    expect(second.x).toBeCloseTo(first.x, 0);
    expect(second.y).toBeGreaterThan(first.y + first.height);
  });

  for (const width of [521, 519]) {
    test(`grid panels stay inside a ${width}px container (${theme})`, async ({ page }) => {
      await page.goto(`/fixtures?theme=${theme}`);
      await resize(page, '#grid-host', width);
      const first = await box(page, '#first-panel');
      const second = await box(page, '#second-panel');
      expect(second.x + second.width).toBeLessThanOrEqual(first.x + width + 1);
    });
  }

  test(`320px reflow has no unintended page overflow (${theme})`, async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 800 });
    await page.goto(`/fixtures?theme=${theme}`);
    await expect(page.locator('#navigation-choice')).toBeVisible();
    await expect.poll(() => page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true);
    await visitLive(page, '/ui?node=button');
    await page.locator(`#catalogue-theme-${theme}`).check();
    await expect(page.locator('#catalogue-components-choice')).toBeVisible();
    await page.locator('#catalogue-components-choice').selectOption('/ui?node=link');
    await page.locator('#catalogue-components-go').click();
    await expect(page).toHaveURL(/node=link/);
    await expect(page.locator('#armature-catalogue-heading-link')).toBeVisible();
    await expect.poll(() => page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true);
    await page.screenshot({ path: `test-results/catalogue-${theme}-narrow.png`, fullPage: true });
  });
}

for (const theme of ['light', 'dark']) {
  test.describe(`catalogue table inspector (${theme})`, () => {
    const template = page => page.locator('#example-records');

    test.beforeEach(async ({ page }) => {
      await visitLive(page, '/ui?node=table_inspector');
      await page.locator(`#catalogue-theme-${theme}`).check();
      await template(page).locator('tbody .armature-button').first().click();
      await expect(template(page).locator('tbody tr').first()).toHaveAttribute('aria-selected', 'true');
    });

    test('says which record is selected', async ({ page }) => {
      await expect(page.locator('#example-records-selection')).not.toHaveText('No record selected.');
    });

    for (const width of [1280, 320]) {
      test(`puts the inspector ${width === 1280 ? 'beside' : 'below'} the table in a ${width}px viewport`, async ({ page }) => {
        await page.setViewportSize({ width, height: 900 });
        const left = await template(page).locator('.armature-split > div').first().boundingBox();
        const right = await page.locator('#example-records-inspector').boundingBox();
        if (width === 1280) expect(right.x).toBeGreaterThanOrEqual(left.x + left.width);
        else expect(right.y).toBeGreaterThanOrEqual(left.y + left.height);
      });

      test(`does not overflow a ${width}px viewport`, async ({ page }) => {
        await page.setViewportSize({ width, height: 900 });
        await expect.poll(() => page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true);
        await page.screenshot({ path: `test-results/catalogue-table-${theme}-${width}.png`, fullPage: true });
      });
    }
  });
}

for (const theme of ['light', 'dark']) {
  test.describe(`brand (${theme})`, () => {
    const brand = page => page.locator('#shell-rail .armature-side-nav-brand > a');
    const mark = page => brand(page).locator('.armature-side-nav-mark > svg');
    const subtitle = page => page.locator('#shell-rail .armature-side-nav-brand small');
    const titleBox = page => brand(page).evaluate(element => {
      const node = [...element.childNodes].find(child => child.nodeType === Node.TEXT_NODE && child.textContent.trim());
      const range = document.createRange();
      range.selectNodeContents(node);
      const { x, y, height } = range.getBoundingClientRect();
      return { x, middle: y + height / 2 };
    });

    test.beforeEach(async ({ page }) => {
      await page.goto(`/fixtures?theme=${theme}`);
    });

    for (const width of [801, 519]) {
      test(`mark has its token height in a ${width}px shell`, async ({ page }) => {
        const size = await page.evaluate(() =>
          parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--armature-brand-mark-size')));
        expect(size).toBeGreaterThan(0);
        await resize(page, '#shell-host', width);
        const markBox = await mark(page).boundingBox();
        expect(markBox.height).toBeCloseTo(size, 0);
        expect(markBox.width).toBeCloseTo(size * 2 / 5, 0);
      });

      test(`mark starts the title row in a ${width}px shell`, async ({ page }) => {
        await resize(page, '#shell-host', width);
        const markBox = await mark(page).boundingBox();
        const linkBox = await brand(page).boundingBox();
        const title = await titleBox(page);
        expect(markBox.x).toBeCloseTo(linkBox.x, 0);
        expect(title.x).toBeGreaterThan(markBox.x + markBox.width);
        expect(Math.abs(title.middle - (markBox.y + markBox.height / 2))).toBeLessThan(2);
      });
    }

    test('subtitle lines up with the title in a shell above 520', async ({ page }) => {
      await resize(page, '#shell-host', 801);
      const title = await titleBox(page);
      expect(Math.abs((await subtitle(page).boundingBox()).x - title.x)).toBeLessThanOrEqual(1);
    });

    test('subtitle is hidden in a shell below 520', async ({ page }) => {
      await resize(page, '#shell-host', 519);
      await expect(subtitle(page)).toBeHidden();
    });

    test('link is named by its title', async ({ page }) => {
      await expect(brand(page)).toHaveAccessibleName('Library home');
    });
  });

  test(`the catalogue brand wraps only between words in the narrow rail (${theme})`, async ({ page }) => {
    await page.emulateMedia({ colorScheme: theme });
    for (const width of [1024, 799, 700, 600, 521, 400, 320]) {
      await page.setViewportSize({ width, height: 800 });
      await page.goto('/ui?node=sheet');
      const lines = await page.locator('.armature-side-nav-brand > :is(a, span)').evaluate(element => {
        const node = [...element.childNodes].find(child => child.nodeType === Node.TEXT_NODE && child.textContent.trim());
        const range = document.createRange();
        range.selectNodeContents(node);
        const fits = element.scrollWidth <= element.clientWidth + 1;
        return { lines: new Set([...range.getClientRects()].map(rect => Math.round(rect.top))).size, fits, text: node.textContent.trim() };
      });
      expect(lines.text).toBe('Armature');
      expect(lines.lines, `one line at ${width}px`).toBe(1);
      expect(lines.fits, `no overflow at ${width}px`).toBe(true);
    }
  });

  test(`a brand without a mark keeps its subtitle at the brand's content edge (${theme})`, async ({ page }) => {
    await page.goto(`/fixtures?theme=${theme}`);
    const brand = page.locator('#plain-brand .armature-side-nav-brand');
    const contentLeft = await brand.evaluate(element => {
      const style = getComputedStyle(element);
      return element.getBoundingClientRect().left + parseFloat(style.borderLeftWidth) + parseFloat(style.paddingLeft);
    });
    const subtitle = await brand.locator('small').boundingBox();
    const title = await brand.locator('> span').boundingBox();
    expect(Math.abs(subtitle.x - contentLeft)).toBeLessThanOrEqual(1);
    expect(Math.abs(title.x - contentLeft)).toBeLessThanOrEqual(1);
  });
}
