const { defineConfig } = require('@playwright/test');

module.exports = defineConfig({
  testDir: './test/browser',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  // Half the cores, so the suite's time falls on a larger machine. A fixed
  // count of 2 took 17 minutes or more on 8 busy cores.
  workers: '50%',
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: 'http://127.0.0.1:4022',
    browserName: 'chromium',
    viewport: { width: 1280, height: 900 },
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
    // Chromium takes a date's part order and a time's clock from its own
    // process locale, not from the context's `locale` option.
    launchOptions: { env: { ...process.env, LANGUAGE: 'en_US' } },
  },
  projects: [
    { name: 'chromium' },
    // Browsers disagree on Left and Right in a right-to-left range input:
    // Chromium moves the thumb the way the arrow points and WebKit does not.
    // ArmatureSlider evens them out, so its right-to-left tests also run in
    // WebKit.
    {
      name: 'webkit-slider-rtl',
      testMatch: /slider\.spec\.js/,
      grep: /right-to-left/,
      use: { browserName: 'webkit' },
    },
  ],
  webServer: {
    command: 'MIX_ENV=test mix run --no-halt test/browser/server.exs',
    env: { MIX_BUILD_PATH: require('node:path').resolve('_build/browser') },
    url: 'http://127.0.0.1:4022/fixtures',
    reuseExistingServer: false,
    stdout: 'pipe',
    timeout: 120000,
  },
});
