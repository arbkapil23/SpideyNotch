const puppeteer = require('puppeteer-core');

async function testPrototype() {
  const browser = await puppeteer.launch({
    executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    headless: 'new',
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--enable-webgl', '--use-gl=angle']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 1440, height: 900, deviceScaleFactor: 2 });
  await page.goto('http://localhost:3000', { waitUntil: 'networkidle2' });

  // Wait for WebGL canvas and textures to render
  await new Promise(r => setTimeout(r, 1200));

  // 1. Initial State: Open (105°) with Web Controls
  await page.screenshot({ path: '/tmp/proto_01_open_controls.png' });

  // 2. Click "Close (0°)" button
  await page.evaluate(() => {
    const buttons = Array.from(document.querySelectorAll('button'));
    const closeBtn = buttons.find(b => b.textContent.includes('Close (0°)'));
    if (closeBtn) closeBtn.click();
  });
  await new Promise(r => setTimeout(r, 1000));
  await page.screenshot({ path: '/tmp/proto_02_closed_lid.png' });

  // 3. Click "Open (105°)" button
  await page.evaluate(() => {
    const buttons = Array.from(document.querySelectorAll('button'));
    const openBtn = buttons.find(b => b.textContent.includes('Open (105°)'));
    if (openBtn) openBtn.click();
  });
  await new Promise(r => setTimeout(r, 1000));

  // 4. Click "Multiverse Calendar" screenshot toggle
  await page.evaluate(() => {
    const buttons = Array.from(document.querySelectorAll('button'));
    const calBtn = buttons.find(b => b.textContent.includes('Multiverse Calendar'));
    if (calBtn) calBtn.click();
  });
  await new Promise(r => setTimeout(r, 1000));
  await page.screenshot({ path: '/tmp/proto_03_calendar_texture.png' });

  // 5. Click "Spider-Beats" screenshot toggle
  await page.evaluate(() => {
    const buttons = Array.from(document.querySelectorAll('button'));
    const beatsBtn = buttons.find(b => b.textContent.includes('Spider-Beats'));
    if (beatsBtn) beatsBtn.click();
  });
  await new Promise(r => setTimeout(r, 1000));
  await page.screenshot({ path: '/tmp/proto_04_beats_texture.png' });

  // 6. Mobile Viewport (iPhone 390x844)
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 2, isMobile: true });
  await page.reload({ waitUntil: 'networkidle2' });
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: '/tmp/proto_05_mobile_prototype.png' });

  await browser.close();
  console.log('Prototype testing complete. Screenshots saved.');
}

testPrototype();
