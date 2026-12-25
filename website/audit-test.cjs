const puppeteer = require('puppeteer-core');

async function audit() {
  const browser = await puppeteer.launch({
    executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    headless: 'new',
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-gpu']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 1440, height: 900, deviceScaleFactor: 2 });
  await page.goto('http://localhost:3000', { waitUntil: 'networkidle2' });

  // 1. Initial State (MacBook Closed)
  await page.screenshot({ path: '/tmp/audit_01_closed.png' });

  // 2. Scroll 600px (Lid Opening)
  await page.evaluate(() => window.scrollTo(0, 600));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_02_opening.png' });

  // 3. Scroll 1400px (Lid Fully Open, Cursor at Notch)
  await page.evaluate(() => window.scrollTo(0, 1400));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_03_cursor_notch.png' });

  // 4. Scroll 2200px (Notch Expanded into Spidey-Notch HUD)
  await page.evaluate(() => window.scrollTo(0, 2200));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_04_notch_expanded.png' });

  // 5. Scroll to Horizontal Showcase
  await page.evaluate(() => {
    const el = document.getElementById('showcase');
    if (el) el.scrollIntoView();
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_05_showcase_start.png' });

  // 6. Scroll through Horizontal Showcase
  await page.evaluate(() => window.scrollBy(0, 1800));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_06_showcase_middle.png' });

  // 7. Scroll to Specifications
  await page.evaluate(() => {
    const el = document.getElementById('specifications');
    if (el) el.scrollIntoView();
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_07_specifications.png' });

  // 8. Scroll to Download & Footer
  await page.evaluate(() => {
    const el = document.getElementById('download');
    if (el) el.scrollIntoView();
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_08_download.png' });

  // 9. Mobile Viewport (iPhone 390x844)
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 2, isMobile: true });
  await page.evaluate(() => window.scrollTo(0, 0));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/audit_09_mobile_hero.png' });

  await browser.close();
  console.log('Audit screenshots saved successfully.');
}

audit();
