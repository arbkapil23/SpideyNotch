import fs from 'fs';
import path from 'path';
import sharp from 'sharp';

const OUT_DIR = 'public/desktop-screens';
fs.mkdirSync(OUT_DIR, { recursive: true });

const WIDTH = 2560;
const HEIGHT = 1600;

// Notch & Spidey-Notch Panel Geometry on 2560x1600 Retina Display
const NOTCH_WIDTH = 340;
const NOTCH_HEIGHT = 58;
const NOTCH_LEFT = Math.round((WIDTH - NOTCH_WIDTH) / 2);

// Spidey-Notch panel dimensions
const PANEL_WIDTH = 1360;
const PANEL_LEFT = Math.round((WIDTH - PANEL_WIDTH) / 2);
const PANEL_TOP = 0; // Sits flush at top screen edge

// Clean macOS Menu Bar SVG
function createMenuBarSvg() {
  return Buffer.from(`
    <svg width="${WIDTH}" height="60" xmlns="http://www.w3.org/2000/svg">
      <!-- Translucent Frosted Glass Menu Bar -->
      <rect width="${WIDTH}" height="54" fill="rgba(10, 12, 18, 0.72)" />
      
      <!-- Apple Logo -->
      <path transform="translate(32, 16) scale(0.09)" fill="#FFFFFF" d="M150.37 130.25c-2.45 5.66-5.35 10.87-8.71 15.66-4.58 6.53-8.33 11.05-11.22 13.56-4.48 4.12-9.28 6.23-14.42 6.35-3.69 0-8.14-1.05-13.32-3.18-5.19-2.12-9.97-3.17-14.34-3.17-4.58 0-9.49 1.05-14.75 3.17-5.26 2.13-9.5 3.24-12.74 3.35-4.35.13-9.16-1.9-14.42-6.08-3.7-3.04-7.6-7.85-11.71-14.42-5.74-9.16-10.22-19.46-13.43-30.89-3.21-11.43-4.82-22.14-4.82-32.14 0-14.59 3.65-26.69 10.96-36.3 7.3-9.61 16.59-14.52 27.87-14.75 4.35 0 9.4 1.16 15.15 3.48 5.75 2.32 9.69 3.54 11.83 3.65 1.74 0 5.86-1.33 12.37-3.99 6.51-2.66 12.01-3.82 16.51-3.48 12.2.87 21.84 5.3 28.92 13.29-10.68 6.47-15.89 15.34-15.64 26.61.25 8.94 3.69 16.59 10.32 22.95 6.63 6.36 14.59 10.02 23.88 10.98-2.17 6.74-4.78 13.55-7.83 20.44zm-30.5-103.88c0 4.13-1.09 8.23-3.28 12.31-2.19 4.08-5.24 7.42-9.16 10.02-3.27 2.18-6.9 3.65-10.9 4.41-.65-1.52-.98-3.04-.98-4.57 0-4.13 1.25-8.38 3.75-12.75 2.5-4.37 5.75-7.77 9.75-10.2 3.92-2.39 7.54-3.79 10.82-4.21z"/>

      <!-- Clean Menu Bar Items -->
      <g font-family="-apple-system, BlinkMacSystemFont, 'SF Pro Display', sans-serif" font-size="19" font-weight="500" fill="#E8EAED">
        <text x="76" y="34" font-weight="600">Finder</text>
        <text x="162" y="34">File</text>
        <text x="216" y="34">Edit</text>
        <text x="270" y="34">View</text>
        <text x="332" y="34">Go</text>
        <text x="382" y="34">Window</text>
        <text x="472" y="34">Help</text>
      </g>

      <!-- Trailing System Indicators (Right Side) -->
      <g font-family="-apple-system, BlinkMacSystemFont, 'SF Pro Display', sans-serif" font-size="18" font-weight="500" fill="#E8EAED" text-anchor="end">
        <!-- Battery 100% -->
        <rect x="${WIDTH - 360}" y="20" width="34" height="18" rx="4" fill="none" stroke="#FFFFFF" stroke-width="2"/>
        <rect x="${WIDTH - 357}" y="23" width="28" height="12" rx="2" fill="#34C759"/>
        <path d="M ${WIDTH - 324} 25 L ${WIDTH - 324} 33" stroke="#FFFFFF" stroke-width="2.5" stroke-linecap="round"/>
        <text x="${WIDTH - 370}" y="34" font-size="16">100%</text>

        <!-- Wi-Fi Glyphs -->
        <path d="M ${WIDTH - 290} 33 A 14 14 0 0 1 ${WIDTH - 266} 33 M ${WIDTH - 284} 30 A 8 8 0 0 1 ${WIDTH - 272} 30 M ${WIDTH - 278} 34 A 2 2 0 1 1 ${WIDTH - 278} 34.1" fill="none" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round"/>

        <!-- Spotlight Search -->
        <circle cx="${WIDTH - 230}" cy="28" r="7" fill="none" stroke="#FFFFFF" stroke-width="2"/>
        <line x1="${WIDTH - 225}" y1="33" x2="${WIDTH - 219}" y2="39" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round"/>

        <!-- Control Center -->
        <rect x="${WIDTH - 192}" y="21" width="22" height="10" rx="5" fill="none" stroke="#FFFFFF" stroke-width="1.8"/>
        <circle cx="${WIDTH - 186}" cy="26" r="3.2" fill="#FFFFFF"/>
        <rect x="${WIDTH - 192}" y="32" width="22" height="10" rx="5" fill="none" stroke="#FFFFFF" stroke-width="1.8"/>
        <circle cx="${WIDTH - 176}" cy="37" r="3.2" fill="#FFFFFF"/>

        <!-- Clock -->
        <text x="${WIDTH - 32}" y="34" font-weight="500">10:00 AM</text>
      </g>
    </svg>
  `);
}

// Hardware Camera Notch SVG
function createNotchSvg() {
  return Buffer.from(`
    <svg width="${WIDTH}" height="${HEIGHT}" xmlns="http://www.w3.org/2000/svg">
      <!-- Hardware Notch -->
      <path d="
        M ${NOTCH_LEFT - 14} 0
        Q ${NOTCH_LEFT} 0 ${NOTCH_LEFT} 14
        L ${NOTCH_LEFT} ${NOTCH_HEIGHT - 18}
        Q ${NOTCH_LEFT} ${NOTCH_HEIGHT} ${NOTCH_LEFT + 18} ${NOTCH_HEIGHT}
        L ${NOTCH_LEFT + NOTCH_WIDTH - 18} ${NOTCH_HEIGHT}
        Q ${NOTCH_LEFT + NOTCH_WIDTH} ${NOTCH_HEIGHT} ${NOTCH_LEFT + NOTCH_WIDTH} ${NOTCH_HEIGHT - 18}
        L ${NOTCH_LEFT + NOTCH_WIDTH} 14
        Q ${NOTCH_LEFT + NOTCH_WIDTH} 0 ${NOTCH_LEFT + NOTCH_WIDTH + 14} 0
        Z
      " fill="#000000" />
      
      <!-- Camera Lens and Sensor -->
      <circle cx="${WIDTH / 2}" cy="24" r="7" fill="#0A0B10" stroke="#161824" stroke-width="1.2"/>
      <circle cx="${WIDTH / 2}" cy="24" r="3" fill="#1C2238"/>
      <circle cx="${WIDTH / 2 + 38}" cy="24" r="2.8" fill="#06324A"/>
    </svg>
  `);
}

// Dock Dimensions
const DOCK_WIDTH = 980;
const DOCK_HEIGHT = 84;
const DOCK_LEFT = Math.round((WIDTH - DOCK_WIDTH) / 2);
const DOCK_TOP = HEIGHT - DOCK_HEIGHT - 18;

// Floating Glass Shelf SVG (backdrop for icons)
function createDockShelfSvg(spideyIndex = 8) {
  const iconSize = 56;
  const gap = 16;
  const paddingX = 26;
  const spideyCenterX = DOCK_LEFT + paddingX + spideyIndex * (iconSize + gap) + iconSize / 2;
  const dotY = DOCK_TOP + DOCK_HEIGHT - 6;

  return Buffer.from(`
    <svg width="${WIDTH}" height="${HEIGHT}" xmlns="http://www.w3.org/2000/svg">
      <defs>
        <linearGradient id="dock-glass-grad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="rgba(255, 255, 255, 0.16)" />
          <stop offset="20%" stop-color="rgba(20, 24, 32, 0.58)" />
          <stop offset="100%" stop-color="rgba(10, 12, 18, 0.72)" />
        </linearGradient>
      </defs>
      
      <!-- Dock Glass Shelf -->
      <rect x="${DOCK_LEFT}" y="${DOCK_TOP}" width="${DOCK_WIDTH}" height="${DOCK_HEIGHT}" rx="24"
        fill="url(#dock-glass-grad)"
        stroke="rgba(255, 255, 255, 0.24)"
        stroke-width="1.2"
      />

      <!-- Subtle inner rim light -->
      <rect x="${DOCK_LEFT + 1}" y="${DOCK_TOP + 1}" width="${DOCK_WIDTH - 2}" height="1.5" rx="1" fill="rgba(255, 255, 255, 0.35)" />

      <!-- Running indicator dot for Spidey-Notch app -->
      <circle cx="${spideyCenterX}" cy="${dotY}" r="2.6" fill="#FFFFFF" />
      <circle cx="${spideyCenterX}" cy="${dotY}" r="4.5" fill="none" stroke="rgba(232, 51, 69, 0.6)" stroke-width="1" />
    </svg>
  `);
}

async function prepareDockOverlay() {
  const iconNames = [
    'finder.png',
    'safari.png',
    'messages.png',
    'mail.png',
    'maps.png',
    'photos.png',
    'facetime.png',
    'calendar.png',
    'spidey-notch.png',
    'music.png',
    'notes.png',
    'terminal.png',
    'settings.png'
  ];

  const iconSize = 56;
  const gap = 16;
  const paddingX = 26;
  const iconTop = DOCK_TOP + Math.round((DOCK_HEIGHT - iconSize) / 2) - 3;

  const composites = [
    { input: createDockShelfSvg(8), left: 0, top: 0 }
  ];

  for (let i = 0; i < iconNames.length; i++) {
    const iconPath = path.join('public/assets/dock-icons', iconNames[i]);
    if (fs.existsSync(iconPath)) {
      const resizedIcon = await sharp(iconPath)
        .resize(iconSize, iconSize, { fit: 'contain' })
        .png()
        .toBuffer();
      
      const iconLeft = DOCK_LEFT + paddingX + i * (iconSize + gap);
      composites.push({
        input: resizedIcon,
        left: iconLeft,
        top: iconTop
      });
    }
  }

  // Generate blank transparent 2560x1600 canvas for the full dock
  const fullDock = await sharp({
    create: {
      width: WIDTH,
      height: HEIGHT,
      channels: 4,
      background: { r: 0, g: 0, b: 0, alpha: 0 }
    }
  })
  .composite(composites)
  .png()
  .toBuffer();

  return fullDock;
}

async function buildCleanDesktops() {
  console.log('Building clean demo macOS desktop and surgical module composites...');

  // 1. Prepare 2560x1600 Clean Wallpaper
  const rawWallpaper = 'public/assets/macos-wallpaper.jpg';
  const wallpaperBuffer = await sharp(rawWallpaper)
    .resize(WIDTH, HEIGHT, { fit: 'cover', position: 'center' })
    .toBuffer();

  const menuBarBuffer = createMenuBarSvg();
  const notchBuffer = createNotchSvg();
  const dockOverlayBuffer = await prepareDockOverlay();

  // 2. Base Clean macOS Desktop
  const cleanBaseDesktop = await sharp(wallpaperBuffer)
    .composite([
      { input: menuBarBuffer, left: 0, top: 0 },
      { input: dockOverlayBuffer, left: 0, top: 0 },
      { input: notchBuffer, left: 0, top: 0 }
    ])
    .toBuffer();

  // Save clean standby desktop (app closed)
  await sharp(cleanBaseDesktop)
    .webp({ quality: 95 })
    .toFile(path.join(OUT_DIR, 'clean-standby.webp'));
  await sharp(cleanBaseDesktop)
    .png()
    .toFile(path.join(OUT_DIR, 'clean-standby.png'));
  console.log('Saved clean-standby desktop (with hardware notch, menu bar, and real macOS dock)');

  // Window-only Retina captures preserve the native alpha around the notch.
  // Each frame has the same origin and includes the complete 940-point window.
  const modules = [
    'spidey-ai', 'teleprompter', 'web-shelf', 'web-reminders',
    'apple-notes', 'clipboard', 'multiverse-calendar', 'focus-timer',
    'spider-beats', 'web-controls', 'mask-glance', 'daily-bugle',
  ];
  for (const id of modules) {
    const source = path.join('demo-panels', id + '.webp');
    const metadata = await sharp(source).metadata();
    if (!metadata.hasAlpha || metadata.width !== 1880 || metadata.height !== 936) {
      throw new Error('Expected a 2× transparent native panel at ' + source);
    }
    const pristinePanel = await sharp(source)
      .resize({ width: PANEL_WIDTH })
      .png().toBuffer();

    // Composite panel hanging directly under the notch on the clean base desktop
    const compositeDesktop = await sharp(cleanBaseDesktop)
      .composite([
        {
          input: pristinePanel,
          left: PANEL_LEFT,
          top: PANEL_TOP,
          blend: 'over'
        },
        // Re-overlay the physical camera notch so it seamlessly dips into the panel
        {
          input: notchBuffer,
          left: 0,
          top: 0,
          blend: 'over'
        }
      ])
      .toBuffer();

    await sharp(compositeDesktop)
      .webp({ quality: 95 })
      .toFile(path.join(OUT_DIR, `${id}.webp`));

    await sharp(compositeDesktop)
      .png()
      .toFile(path.join(OUT_DIR, `${id}.png`));

    console.log(`Saved pristine clean composite for ${id}`);
  }

  console.log('All 12 clean demo desktops built successfully!');
}

buildCleanDesktops().catch(error => { console.error(error); process.exitCode = 1; });
