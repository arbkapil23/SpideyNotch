import fs from 'fs';
import path from 'path';
import sharp from 'sharp';

const SOURCE_DIR = path.resolve('../app-screenshot');
const TARGET_DIR = path.resolve('public/app-screens');

if (!fs.existsSync(TARGET_DIR)) {
  fs.mkdirSync(TARGET_DIR, { recursive: true });
}

const MODULES = [
  {
    id: 'calendar',
    title: 'Multiverse Calendar',
    subtitle: 'Temporal Matrix & Event Telemetry',
    source: 'calender.png',
    filename: 'multiverse-calendar',
    accentColor: '#35C8F2', // Suit Cyan
    category: 'Productivity',
    badge: 'Chronos Engine',
    description: 'Bi-directional Apple Calendar sync with holographic event density radar and instant meeting jump links.',
    features: ['Timeline Radar View', 'Zero-click Meeting Join', 'Multi-timezone Warp', 'Event Density Heatmap']
  },
  {
    id: 'controls',
    title: 'Web Controls',
    subtitle: 'Hardware Telemetry & Quick Action Matrix',
    source: 'web-controls.png',
    filename: 'web-controls',
    accentColor: '#E83345', // Spider Red
    category: 'System Control',
    badge: 'Hardware Matrix',
    description: 'Instant tactile control over audio routing, AirPlay outputs, display profiles, system sleep, and screen capture.',
    features: ['AirPlay Device Matrix', 'Sleep & Lock Trigger', 'Screen Capture HUD', 'Turbo Battery Monitor']
  },
  {
    id: 'notes',
    title: 'Venom Notes',
    subtitle: 'Neural Scratchpad & Apple Notes Sync',
    source: 'Notes.png',
    filename: 'venom-notes',
    accentColor: '#F5A623', // Amber Gold
    category: 'Thought Capture',
    badge: 'Neural Buffer',
    description: 'Low-latency scratchpad with instant local persistence and zero-friction Apple Notes synchronization.',
    features: ['Quick Scratchpad', 'Apple Notes Cloud Link', 'Markdown Telemetry', 'Instant Copy & Paste']
  },
  {
    id: 'beats',
    title: 'Spider-Beats',
    subtitle: 'Sonic Radar & Media Control Deck',
    source: 'Beats.png',
    filename: 'spider-beats',
    accentColor: '#FF2A85', // Neon Pink
    category: 'Media Deck',
    badge: 'Audio Radar',
    description: 'High-frequency equalizer visualizer, universal Spotify & Apple Music controls, and dynamic soundscape generator.',
    features: ['Universal Player Controls', 'Spider Equalizer Wave', 'Spatial Audio Toggle', 'Track Scrubber']
  },
  {
    id: 'timer',
    title: 'Focus Timer',
    subtitle: 'Quantum Pomodoro & Hyper-Focus Clock',
    source: 'Timer.png',
    filename: 'focus-timer',
    accentColor: '#27E1A2', // Emerald Glow
    category: 'Focus Engine',
    badge: 'Quantum Clock',
    description: 'High-intensity Pomodoro intervals with notch status-ring visualization and ambient white noise shielding.',
    features: ['Precision Interval Clock', 'Status Pill Countdown', 'Binaural Ambiance', 'Break Interceptor']
  },
  {
    id: 'audio',
    title: 'Suit Audio',
    subtitle: 'Binaural Ambiance & Atmospheric Synthesizer',
    source: 'Audio.png',
    filename: 'suit-audio',
    accentColor: '#35C8F2', // Suit Cyan
    category: 'Ambiance',
    badge: 'Acoustic Suit',
    description: 'Cinematic audioscapes designed to filter external distraction: Cyber Rain, Quantum Core, and Forest Winds.',
    features: ['Atmospheric Noise Engine', 'AirPlay Multi-zone Mix', 'Volume Attenuator', 'Dynamic Frequency Equalizer']
  },
  {
    id: 'shelf',
    title: 'Web-Shelf',
    subtitle: 'Orbital File Stash & Drag-and-Drop Dock',
    source: 'Shelf.png',
    filename: 'web-shelf',
    accentColor: '#FF8833', // Spider Orange
    category: 'File Stash',
    badge: 'Orbital Dock',
    description: 'Drop files directly on the notch from anywhere in macOS to stash, preview, quick-share, or batch process.',
    features: ['Drag-to-Notch Target', 'Quick-look Preview', 'Batch File Export', 'Clipboard Ingestion']
  },
  {
    id: 'clipboard',
    title: 'Clipboard History',
    subtitle: 'Encrypted Memory Buffer & Snippet Cache',
    source: 'Clipboard.png',
    filename: 'clipboard',
    accentColor: '#8C52FF', // Electric Violet
    category: 'System Memory',
    badge: 'Memory Buffer',
    description: 'Searchable multi-entry clipboard memory buffer with previewing, pinned staples, and zero cloud footprint.',
    features: ['Continuous History Stack', 'One-click Snippet Recall', 'Rich Format Preview', 'Local Cryptographic Vault']
  },
  {
    id: 'weather',
    title: 'Daily Bugle',
    subtitle: 'Atmospheric Radar & Weather Telemetry',
    source: 'Daily-buggle.png',
    filename: 'daily-bugle',
    accentColor: '#FF9E1B', // Warm Flare
    category: 'Atmospheric',
    badge: 'Weather Feed',
    description: 'Hyper-local meteorological telemetry, barometric conditions, UV index, and hourly storm radar tracking.',
    features: ['Hyper-local Forecast', 'Atmospheric Barometer', 'Precipitation Radar', 'Air Quality Telemetry']
  },
  {
    id: 'mirror',
    title: 'Mask Glance',
    subtitle: 'Optical Camera HUD & Neural Glance',
    source: 'Mask-glance.png',
    filename: 'mask-glance',
    accentColor: '#00E5FF', // Electric Teal
    category: 'Optical HUD',
    badge: 'Vision Sensor',
    description: 'Subtle one-tap camera preview without opening Photo Booth or FaceTime: check lighting and framing instantly.',
    features: ['Instant Mirror Glance', 'Zero-latency Frame', 'Framing Grid Overlay', 'Exposure & Lighting Check']
  }
];

async function processAll() {
  console.log('Beginning screenshot refinement...');
  const manifest = [];

  for (const mod of MODULES) {
    const srcPath = path.join(SOURCE_DIR, mod.source);
    if (!fs.existsSync(srcPath)) {
      console.warn(`Source file not found: ${srcPath}`);
      continue;
    }

    const pngTarget = path.join(TARGET_DIR, `${mod.filename}.png`);
    const webpTarget = path.join(TARGET_DIR, `${mod.filename}.webp`);

    // Get input metadata
    const meta = await sharp(srcPath).metadata();

    // Standardize to high-fidelity 1600 x 860 crisp canvas preserving ratio
    // If transparent / has border, clean edges and composite
    await sharp(srcPath)
      .resize({
        width: 1600,
        height: 860,
        fit: 'contain',
        background: { r: 0, g: 0, b: 0, alpha: 0 }
      })
      .png({ quality: 95, compressionLevel: 8 })
      .toFile(pngTarget);

    await sharp(srcPath)
      .resize({
        width: 1600,
        height: 860,
        fit: 'contain',
        background: { r: 0, g: 0, b: 0, alpha: 0 }
      })
      .webp({ quality: 90, effort: 5 })
      .toFile(webpTarget);

    manifest.push({
      ...mod,
      paths: {
        png: `/app-screens/${mod.filename}.png`,
        webp: `/app-screens/${mod.filename}.webp`
      },
      originalSize: `${meta.width}x${meta.height}`,
      refinedSize: '1600x860'
    });

    console.log(`Processed ${mod.title} -> ${mod.filename}.png & .webp`);
  }

  fs.writeFileSync(
    path.join(TARGET_DIR, 'manifest.json'),
    JSON.stringify(manifest, null, 2),
    'utf-8'
  );

  console.log(`Successfully refined ${manifest.length} application screenshots into ${TARGET_DIR}`);
}

processAll().catch(err => {
  console.error('Processing error:', err);
  process.exit(1);
});
