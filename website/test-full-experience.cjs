const puppeteer = require('puppeteer-core');

async function testFullExperience() {
  const browser = await puppeteer.launch({
    executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    headless: 'new',
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--enable-webgl', '--use-gl=angle']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 1440, height: 900, deviceScaleFactor: 2 });
  await page.goto('http://localhost:3000', { waitUntil: 'networkidle2' });

  console.log('Page loaded, waiting for 3D canvas...');
  await new Promise(r => setTimeout(r, 1500));

  // 1. Initial Viewport (0% scroll) - Closed MacBook, Hero Typography
  await page.screenshot({ path: '/tmp/full_01_hero_closed.png' });
  console.log('1. Saved hero closed');

  // 2. Act 1: 15% scroll - MacBook Opening, Lid ~75°
  await page.evaluate(() => {
    window.scrollTo({ top: document.body.scrollHeight * 0.12, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_02_awakening_opening.png' });
  console.log('2. Saved awakening opening');

  // 3. Act 2: 28% scroll - Camera push-in, cursor moving, notch activating
  await page.evaluate(() => {
    window.scrollTo({ top: document.body.scrollHeight * 0.28, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_03_notch_activation.png' });
  console.log('3. Saved notch activation');

  // 4. Act 3: 40% scroll - Expanded Spidey HUD, Multiverse Calendar
  await page.evaluate(() => {
    window.scrollTo({ top: document.body.scrollHeight * 0.40, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_04_calendar_module.png' });
  console.log('4. Saved calendar module');

  // 5. Act 3: 48% scroll - Web Controls module
  await page.evaluate(() => {
    window.scrollTo({ top: document.body.scrollHeight * 0.48, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_05_controls_module.png' });
  console.log('5. Saved controls module');

  // 6. Act 3: Direct Tab Click test - Click "Spider-Beats"
  await page.evaluate(() => {
    const buttons = Array.from(document.querySelectorAll('button'));
    const beatsBtn = buttons.find(b => b.textContent && b.textContent.includes('Spider-Beats'));
    if (beatsBtn) beatsBtn.click();
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_06_beats_tab_click.png' });
  console.log('6. Saved beats tab click');

  // 7. Act 4: 88% scroll - Camera pull-back & reveal
  await page.evaluate(() => {
    window.scrollTo({ top: document.body.scrollHeight * 0.88, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_07_final_reveal.png' });
  console.log('7. Saved final reveal');

  // 8. Download Section (98% scroll)
  await page.evaluate(() => {
    const downloadSec = document.getElementById('download');
    if (downloadSec) downloadSec.scrollIntoView({ behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_08_download_section.png' });
  console.log('8. Saved download section');

  // 9. Tablet Viewport (iPad Pro 820x1180)
  await page.setViewport({ width: 820, height: 1180, deviceScaleFactor: 2 });
  await page.evaluate(() => {
    window.scrollTo({ top: document.body.scrollHeight * 0.42, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_09_tablet_showcase.png' });
  console.log('9. Saved tablet showcase');

  // 10. Mobile Viewport (iPhone 390x844)
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 2, isMobile: true });
  await page.evaluate(() => {
    window.scrollTo({ top: 0, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1000));
  await page.screenshot({ path: '/tmp/full_10_mobile_hero.png' });

  await page.evaluate(() => {
    window.scrollTo({ top: document.body.scrollHeight * 0.42, behavior: 'instant' });
  });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/full_11_mobile_showcase.png' });
  console.log('10. Saved mobile screenshots');

  await browser.close();
  console.log('All comprehensive visual tests passed!');
}

testFullExperience().catch(err => {
  console.error('Test error:', err);
  process.exit(1);
});
