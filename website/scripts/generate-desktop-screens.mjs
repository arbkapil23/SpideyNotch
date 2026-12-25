import fs from 'fs';
import path from 'path';
import sharp from 'sharp';

const DESKTOP_SRC = 'public/assets/real-desktop.jpg';
const OUT_DIR = 'public/desktop-screens';
fs.mkdirSync(OUT_DIR, { recursive: true });

// Target retina resolution: 2048 x 1324 (matching real-desktop aspect ratio 1.5468)
const TARGET_WIDTH = 2048;
const TARGET_HEIGHT = 1324;

// The HUD window bounds in 2048x1324 coordinate space:
// real-desktop.jpg was 1024x662.
// Window was left: 246, top: 0, width: 532, height: 278.
// In 2048x1324 space (2x):
const PANEL_LEFT = 492;
const PANEL_TOP = 0;
const PANEL_WIDTH = 1064;
const PANEL_HEIGHT = 556;

const MODULES = [
  { id: 'multiverse-calendar', file: 'multiverse-calendar.png' },
  { id: 'web-controls', file: 'web-controls.png' },
  { id: 'venom-notes', file: 'venom-notes.png' },
  { id: 'spider-beats', file: 'spider-beats.png' },
  { id: 'focus-timer', file: 'focus-timer.png' },
  { id: 'suit-audio', file: 'suit-audio.png' },
  { id: 'web-shelf', file: 'web-shelf.png' },
  { id: 'clipboard', file: 'clipboard.png' },
  { id: 'daily-bugle', file: 'daily-bugle.png' },
  { id: 'mask-glance', file: 'mask-glance.png' },
];

async function generateScreens() {
  console.log('Generating high-res desktop composites for all 10 modules...');

  // 1. Prepare high-res base desktop from real-desktop.jpg
  const baseDesktopBuffer = await sharp(DESKTOP_SRC)
    .resize(TARGET_WIDTH, TARGET_HEIGHT, { kernel: 'lanczos3' })
    .png()
    .toBuffer();

  // 2. Generate clean standby desktop (with app closed / minimized into notch)
  // For the clean desktop, sample the sky/water from y=560-600 and blend it into the window area,
  // while keeping the authentic top menu bar (y: 0-48) and the hardware notch (center width ~320, height ~48).
  console.log('Generating clean-standby desktop...');
  
  // Create a clean background patch by cloning the ocean/sky gradient
  const wallpaperSample = await sharp(baseDesktopBuffer)
    .extract({ left: PANEL_LEFT, top: PANEL_HEIGHT + 10, width: PANEL_WIDTH, height: 400 })
    .resize(PANEL_WIDTH, PANEL_HEIGHT - 48, { fit: 'fill' })
    .blur(8)
    .toBuffer();

  // Hardware notch geometry overlay at top center
  const notchWidth = 320;
  const notchHeight = 44;
  const notchLeft = Math.round((TARGET_WIDTH - notchWidth) / 2);
  const notchSvg = Buffer.from(`
    <svg width="${TARGET_WIDTH}" height="${TARGET_HEIGHT}" xmlns="http://www.w3.org/2000/svg">
      <rect x="${notchLeft}" y="0" width="${notchWidth}" height="${notchHeight}" rx="14" fill="#000000"/>
      <!-- Notch camera lens and sensor -->
      <circle cx="${TARGET_WIDTH / 2}" cy="18" r="8" fill="#0a0a0f"/>
      <circle cx="${TARGET_WIDTH / 2}" cy="18" r="4" fill="#141824"/>
      <circle cx="${TARGET_WIDTH / 2 + 36}" cy="18" r="3" fill="#052535"/>
    </svg>
  `);

  await sharp(baseDesktopBuffer)
    .composite([
      {
        input: wallpaperSample,
        left: PANEL_LEFT,
        top: 48,
        blend: 'over'
      },
      {
        input: notchSvg,
        left: 0,
        top: 0,
        blend: 'over'
      }
    ])
    .webp({ quality: 95 })
    .toFile(path.join(OUT_DIR, 'clean-standby.webp'));

  await sharp(path.join(OUT_DIR, 'clean-standby.webp'))
    .png()
    .toFile(path.join(OUT_DIR, 'clean-standby.png'));

  // 3. Composite each of the 10 modules
  for (const mod of MODULES) {
    const srcPath = path.join('public/app-screens', mod.file);
    if (!fs.existsSync(srcPath)) {
      console.warn(`File not found: ${srcPath}`);
      continue;
    }

    console.log(`Compositing ${mod.id}...`);

    // For multiverse-calendar, real-desktop.jpg ALREADY has the authentic native pixels!
    // But let's also ensure a crisp overlay if needed.
    if (mod.id === 'multiverse-calendar') {
      // Use the high-res base desktop directly
      await sharp(baseDesktopBuffer)
        .webp({ quality: 95 })
        .toFile(path.join(OUT_DIR, `${mod.id}.webp`));

      await sharp(baseDesktopBuffer)
        .png()
        .toFile(path.join(OUT_DIR, `${mod.id}.png`));
      continue;
    }

    // For other 9 modules: resize the module screenshot to PANEL_WIDTH x PANEL_HEIGHT
    // and composite it right into the upper middle notch position!
    const panelBuffer = await sharp(srcPath)
      .resize(PANEL_WIDTH, PANEL_HEIGHT, { fit: 'fill', kernel: 'lanczos3' })
      .toBuffer();

    const composited = await sharp(baseDesktopBuffer)
      .composite([
        {
          input: panelBuffer,
          left: PANEL_LEFT,
          top: PANEL_TOP,
          blend: 'over'
        }
      ])
      .toBuffer();

    // Save both WebP and PNG
    await sharp(composited)
      .webp({ quality: 95 })
      .toFile(path.join(OUT_DIR, `${mod.id}.webp`));

    await sharp(composited)
      .png()
      .toFile(path.join(OUT_DIR, `${mod.id}.png`));
  }

  console.log('All desktop composites generated successfully in public/desktop-screens/!');
}

generateScreens().catch(console.error);
