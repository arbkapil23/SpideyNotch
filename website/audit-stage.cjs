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

  // 1. Initial State: Closed MacBook Pro on studio desk
  await page.screenshot({ path: '/tmp/stage_01_closed.png' });

  // 2. Scroll 600px: Physical Lid Opening backward around rear hinge
  await page.evaluate(() => window.scrollTo(0, 600));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_02_opening.png' });

  // 3. Scroll 1400px: Cursor gliding to hardware notch
  await page.evaluate(() => window.scrollTo(0, 1400));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_03_cursor_notch.png' });

  // 4. Scroll 2000px: Notch expanded into live Spidey-Notch HUD
  await page.evaluate(() => window.scrollTo(0, 2000));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_04_notch_expanded.png' });

  // 5. Scroll 2500px: Module 2 (Web Controls) active inside screen
  await page.evaluate(() => window.scrollTo(0, 2500));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_05_module_controls.png' });

  // 6. Scroll 3200px: Module 4 (Spider-Beats) active inside screen
  await page.evaluate(() => window.scrollTo(0, 3200));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_06_module_beats.png' });

  // 7. Scroll 3900px: Module 7 (Web-Shelf) active inside screen
  await page.evaluate(() => window.scrollTo(0, 3900));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_07_module_shelf.png' });

  // 8. Scroll 4400px: Module 10 (Mask Glance) active inside screen
  await page.evaluate(() => window.scrollTo(0, 4400));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_08_module_mask.png' });

  // 9. Scroll to Specifications
  await page.evaluate(() => {
    const el = document.getElementById('specifications');
    if (el) el.scrollIntoView();
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_09_specifications.png' });

  // 10. Scroll to Download CTA & Footer
  await page.evaluate(() => {
    const el = document.getElementById('download');
    if (el) el.scrollIntoView();
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_10_download.png' });

  // 11. Mobile Viewport (iPhone 390x844)
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 2, isMobile: true });
  await page.evaluate(() => window.scrollTo(0, 0));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_11_mobile_closed.png' });

  await page.evaluate(() => window.scrollTo(0, 2200));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/stage_12_mobile_screen.png' });

  await browser.close();
  console.log('Stage audit complete.');
}

audit();
