const puppeteer = require('puppeteer-core');

async function checkMobile() {
  const browser = await puppeteer.launch({
    executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    headless: 'new',
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-gpu']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 390, height: 844, deviceScaleFactor: 2, isMobile: true });
  await page.goto('http://localhost:3000', { waitUntil: 'networkidle2' });

  // 1. Mobile Hero Closed
  await page.screenshot({ path: '/tmp/mobile_01_closed.png' });

  // 2. Mobile Hero Open
  await page.evaluate(() => window.scrollTo(0, 1000));
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/mobile_02_open.png' });

  // 3. Mobile Showcase
  await page.evaluate(() => {
    const el = document.getElementById('showcase');
    if (el) el.scrollIntoView();
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/mobile_03_showcase.png' });

  // 4. Mobile Download
  await page.evaluate(() => {
    const el = document.getElementById('download');
    if (el) el.scrollIntoView();
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/mobile_04_download.png' });

  await browser.close();
  console.log('Mobile screenshots saved.');
}

checkMobile();
