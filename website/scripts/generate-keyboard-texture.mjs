import fs from 'fs';
import sharp from 'sharp';

function escapeXml(unsafe) {
  if (!unsafe) return '';
  return String(unsafe).replace(/[<>&'"]/g, (c) => {
    switch (c) {
      case '<': return '&lt;';
      case '>': return '&gt;';
      case '&': return '&amp;';
      case '\'': return '&apos;';
      case '"': return '&quot;';
      default: return c;
    }
  });
}

function generateKeyboardSVG() {
  const width = 2048;
  const height = 960;

  const row1 = [
    { label: 'esc', w: 1.5 },
    { label: '☼', sub: 'F1', w: 1 },
    { label: '☀', sub: 'F2', w: 1 },
    { label: '⚏', sub: 'F3', w: 1 },
    { label: '⌕', sub: 'F4', w: 1 },
    { label: '🎤', sub: 'F5', w: 1 },
    { label: '☾', sub: 'F6', w: 1 },
    { label: '◁◁', sub: 'F7', w: 1 },
    { label: '▷‖', sub: 'F8', w: 1 },
    { label: '▷▷', sub: 'F9', w: 1 },
    { label: '🔇', sub: 'F10', w: 1 },
    { label: '🔉', sub: 'F11', w: 1 },
    { label: '🔊', sub: 'F12', w: 1 },
    { label: '⏻', sub: 'Touch ID', w: 1.5, isTouchId: true }
  ];

  const row2 = [
    { label: '~', sub: '`', w: 1 },
    { label: '!', sub: '1', w: 1 },
    { label: '@', sub: '2', w: 1 },
    { label: '#', sub: '3', w: 1 },
    { label: '$', sub: '4', w: 1 },
    { label: '%', sub: '5', w: 1 },
    { label: '^', sub: '6', w: 1 },
    { label: '&', sub: '7', w: 1 },
    { label: '*', sub: '8', w: 1 },
    { label: '(', sub: '9', w: 1 },
    { label: ')', sub: '0', w: 1 },
    { label: '_', sub: '-', w: 1 },
    { label: '+', sub: '=', w: 1 },
    { label: 'delete', w: 1.5 }
  ];

  const row3 = [
    { label: 'tab', w: 1.5 },
    { label: 'Q', w: 1 },
    { label: 'W', w: 1 },
    { label: 'E', w: 1 },
    { label: 'R', w: 1 },
    { label: 'T', w: 1 },
    { label: 'Y', w: 1 },
    { label: 'U', w: 1 },
    { label: 'I', w: 1 },
    { label: 'O', w: 1 },
    { label: 'P', w: 1 },
    { label: '{', sub: '[', w: 1 },
    { label: '}', sub: ']', w: 1 },
    { label: '|', sub: '\\', w: 1 }
  ];

  const row4 = [
    { label: 'caps lock', w: 1.8 },
    { label: 'A', w: 1 },
    { label: 'S', w: 1 },
    { label: 'D', w: 1 },
    { label: 'F', w: 1 },
    { label: 'G', w: 1 },
    { label: 'H', w: 1 },
    { label: 'J', w: 1 },
    { label: 'K', w: 1 },
    { label: 'L', w: 1 },
    { label: ':', sub: ';', w: 1 },
    { label: '"', sub: '\'', w: 1 },
    { label: 'return', w: 1.7 }
  ];

  const row5 = [
    { label: 'shift', w: 2.3 },
    { label: 'Z', w: 1 },
    { label: 'X', w: 1 },
    { label: 'C', w: 1 },
    { label: 'V', w: 1 },
    { label: 'B', w: 1 },
    { label: 'N', w: 1 },
    { label: 'M', w: 1 },
    { label: '<', sub: ',', w: 1 },
    { label: '>', sub: '.', w: 1 },
    { label: '?', sub: '/', w: 1 },
    { label: 'shift', w: 2.2 }
  ];

  const row6 = [
    { label: 'fn', w: 1 },
    { label: 'control', sub: '⌃', w: 1.2 },
    { label: 'option', sub: '⌥', w: 1.2 },
    { label: 'command', sub: '⌘', w: 1.5 },
    { label: '', w: 5.4, isSpace: true },
    { label: 'command', sub: '⌘', w: 1.5 },
    { label: 'option', sub: '⌥', w: 1.2 },
    { label: '◀', w: 0.9 },
    { label: '▲', sub: '▼', w: 0.9, isArrows: true },
    { label: '▶', w: 0.9 }
  ];

  const rows = [row1, row2, row3, row4, row5, row6];

  let svgKeys = '';
  const paddingX = 40;
  const paddingY = 30;
  const usableWidth = width - paddingX * 2;
  const rowHeight = (height - paddingY * 2) / 6;
  const gap = 8;

  rows.forEach((row, rIdx) => {
    const totalUnits = row.reduce((acc, k) => acc + k.w, 0);
    const totalGaps = (row.length - 1) * gap;
    const unitWidth = (usableWidth - totalGaps) / totalUnits;

    let currentX = paddingX;
    const currentY = paddingY + rIdx * rowHeight;
    const keyH = rowHeight - gap;

    row.forEach((k) => {
      const keyW = k.w * unitWidth;

      if (k.isArrows) {
        const halfH = (keyH - 4) / 2;
        svgKeys += `
          <g>
            <rect x="${currentX}" y="${currentY}" width="${keyW}" height="${halfH}" rx="4" fill="#141519" stroke="#08090C" stroke-width="1.5"/>
            <text x="${currentX + keyW/2}" y="${currentY + halfH/2 + 4}" fill="#C8CBD5" font-family="-apple-system, BlinkMacSystemFont, 'SF Pro Display', sans-serif" font-size="14" font-weight="500" text-anchor="middle">▲</text>
          </g>
          <g>
            <rect x="${currentX}" y="${currentY + halfH + 4}" width="${keyW}" height="${halfH}" rx="4" fill="#141519" stroke="#08090C" stroke-width="1.5"/>
            <text x="${currentX + keyW/2}" y="${currentY + halfH + 4 + halfH/2 + 4}" fill="#C8CBD5" font-family="-apple-system, BlinkMacSystemFont, 'SF Pro Display', sans-serif" font-size="14" font-weight="500" text-anchor="middle">▼</text>
          </g>
        `;
      } else {
        const fill = k.isTouchId ? '#0D0E11' : '#141519';
        const stroke = k.isTouchId ? '#2A2C34' : '#08090C';
        const strokeWidth = k.isTouchId ? '2.5' : '1.5';

        svgKeys += `
          <g>
            <rect x="${currentX}" y="${currentY}" width="${keyW}" height="${keyH}" rx="6" fill="${fill}" stroke="${stroke}" stroke-width="${strokeWidth}"/>
            <rect x="${currentX + 2}" y="${currentY + 2}" width="${keyW - 4}" height="${keyH - 4}" rx="4" fill="none" stroke="rgba(255,255,255,0.04)" stroke-width="1"/>
        `;

        if (k.label) {
          const fontSize = k.label.length > 2 ? (rIdx === 0 ? 15 : 18) : 24;
          const labelY = k.sub ? currentY + keyH * 0.42 : currentY + keyH * 0.58;
          svgKeys += `
            <text x="${currentX + keyW/2}" y="${labelY}" fill="#D2D5E0" font-family="-apple-system, BlinkMacSystemFont, 'SF Pro Display', sans-serif" font-size="${fontSize}" font-weight="500" text-anchor="middle">${escapeXml(k.label)}</text>
          `;
        }

        if (k.sub) {
          svgKeys += `
            <text x="${currentX + keyW/2}" y="${currentY + keyH * 0.78}" fill="#888D9C" font-family="-apple-system, BlinkMacSystemFont, 'SF Pro Display', sans-serif" font-size="14" font-weight="500" text-anchor="middle">${escapeXml(k.sub)}</text>
          `;
        }

        svgKeys += `</g>`;
      }

      currentX += keyW + gap;
    });
  });

  return `
    <svg width="${width}" height="${height}" viewBox="0 0 ${width} ${height}" xmlns="http://www.w3.org/2000/svg">
      <rect width="${width}" height="${height}" rx="14" fill="#0A0B0E"/>
      <rect x="2" y="2" width="${width - 4}" height="${height - 4}" rx="12" fill="none" stroke="#16181F" stroke-width="2"/>
      ${svgKeys}
    </svg>
  `;
}

function generateAppleLogoSVG() {
  const size = 512;
  return `
    <svg width="${size}" height="${size}" viewBox="0 0 170 170" xmlns="http://www.w3.org/2000/svg">
      <path fill="#E0E3EC" d="M150.37 130.25c-2.45 5.66-5.35 10.87-8.71 15.66-4.58 6.53-8.33 11.05-11.22 13.56-4.48 4.12-9.28 6.23-14.42 6.35-3.69 0-8.14-1.05-13.32-3.18-5.19-2.12-9.97-3.17-14.34-3.17-4.58 0-9.49 1.05-14.75 3.17-5.26 2.13-9.5 3.24-12.74 3.35-4.35.13-9.16-1.9-14.42-6.08-3.7-3.04-7.6-7.85-11.71-14.42-5.74-9.16-10.22-19.46-13.43-30.89-3.21-11.43-4.82-22.14-4.82-32.14 0-14.59 3.65-26.69 10.96-36.3 7.3-9.61 16.59-14.52 27.87-14.75 4.35 0 9.4 1.16 15.15 3.48 5.75 2.32 9.69 3.54 11.83 3.65 1.74 0 5.86-1.33 12.37-3.99 6.51-2.66 12.01-3.82 16.51-3.48 12.2.87 21.84 5.3 28.92 13.29-10.68 6.47-15.89 15.34-15.64 26.61.25 8.94 3.69 16.59 10.32 22.95 6.63 6.36 14.59 10.02 23.88 10.98-2.17 6.74-4.78 13.55-7.83 20.44zm-30.5-103.88c0 4.13-1.09 8.23-3.28 12.31-2.19 4.08-5.24 7.42-9.16 10.02-3.27 2.18-6.9 3.65-10.9 4.41-.65-1.52-.98-3.04-.98-4.57 0-4.13 1.25-8.38 3.75-12.75 2.5-4.37 5.75-7.77 9.75-10.2 3.92-2.39 7.54-3.79 10.82-4.21z"/>
    </svg>
  `;
}

async function main() {
  console.log('Generating photorealistic Apple keyboard and Apple logo textures...');
  
  const kbSvg = generateKeyboardSVG();
  await sharp(Buffer.from(kbSvg))
    .png()
    .toFile('public/assets/macbook-keyboard.png');
  console.log('Saved public/assets/macbook-keyboard.png');

  const logoSvg = generateAppleLogoSVG();
  await sharp(Buffer.from(logoSvg))
    .png()
    .toFile('public/assets/apple-logo.png');
  console.log('Saved public/assets/apple-logo.png');
}

main().catch(console.error);
