import puppeteer from 'puppeteer-core';
import fs from 'fs';
import path from 'path';

const CHROME_PATH = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const OUT_DIR = 'public/audit-screens';
fs.mkdirSync(OUT_DIR, { recursive: true });

async function runAudit() {
  console.log('Launching Chrome for visual audit...');
  const browser = await puppeteer.launch({
    executablePath: CHROME_PATH,
    headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--enable-webgl']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });

  console.log('Navigating to http://localhost:3000...');
  await page.goto('http://localhost:3000', { waitUntil: 'networkidle0', timeout: 30000 });
  await new Promise(r => setTimeout(r, 2000));

  // 1. Act 1: Initial Hero view
  await page.screenshot({ path: path.join(OUT_DIR, '01_hero_start.jpg'), quality: 85 });
  console.log('Saved 01_hero_start.jpg');

  // 2. Act 1b: Scroll a bit to start opening MacBook (showing keyboard keys and Apple logo)
  await page.evaluate(() => window.scrollTo({ top: 400, behavior: 'instant' }));
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: path.join(OUT_DIR, '02_macbook_opening.jpg'), quality: 85 });
  console.log('Saved 02_macbook_opening.jpg');

  // 3a. Act 2a: Cursor gliding directly into the physical notch cutout
  await page.evaluate(() => window.scrollTo({ top: 1250, behavior: 'instant' }));
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: path.join(OUT_DIR, '03_act2_cursor_at_notch.jpg'), quality: 85 });
  console.log('Saved 03_act2_cursor_at_notch.jpg');

  // 3b. Act 2b: Laptop open, Spidey-Notch expanded under notch
  await page.evaluate(() => window.scrollTo({ top: 1600, behavior: 'instant' }));
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: path.join(OUT_DIR, '03b_act2_expanded.jpg'), quality: 85 });
  console.log('Saved 03b_act2_expanded.jpg');

  // 4. Act 3: Spidey AI (Module 01)
  await page.evaluate(() => window.scrollTo({ top: 1750, behavior: 'instant' }));
  await new Promise(r => setTimeout(r, 1500));
  await page.screenshot({ path: path.join(OUT_DIR, '04_act3_spidey_ai.jpg'), quality: 85 });
  console.log('Saved 04_act3_spidey_ai.jpg');

  // 5. Act 3b: Multiverse Calendar (Module 07)
  await page.evaluate(() => window.scrollTo({ top: 2900, behavior: 'instant' }));
  await new Promise(r => setTimeout(r, 1500));
  await page.screenshot({ path: path.join(OUT_DIR, '05_act3_multiverse_calendar.jpg'), quality: 85 });
  console.log('Saved 05_act3_multiverse_calendar.jpg');

  // 6. Act 4: Pull back to hero view with download CTA (stage pinned)
  await page.evaluate(() => window.scrollTo({ top: 4400, behavior: 'instant' }));
  await new Promise(r => setTimeout(r, 1500));
  await page.screenshot({ path: path.join(OUT_DIR, '06_act4_hero_pullback.jpg'), quality: 85 });
  console.log('Saved 06_act4_hero_pullback.jpg');

  // 7. Scrolled into Download & Specifications Section
  await page.evaluate(() => window.scrollTo({ top: 5400, behavior: 'instant' }));
  await new Promise(r => setTimeout(r, 1500));
  await page.screenshot({ path: path.join(OUT_DIR, '07_download_section.jpg'), quality: 85 });
  console.log('Saved 07_download_section.jpg');

  await browser.close();
  console.log('Audit complete! All screenshots saved in public/audit-screens/');
}

runAudit().catch(console.error);
