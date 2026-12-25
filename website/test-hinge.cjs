const puppeteer = require('puppeteer-core');
const fs = require('fs');

async function testHinge() {
  const browser = await puppeteer.launch({
    executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    headless: 'new',
    args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-gpu']
  });

  const page = await browser.newPage();
  await page.setViewport({ width: 1440, height: 900 });

  // Test HTML with exact 3D geometry
  const testHtml = `
  <!DOCTYPE html>
  <html>
  <head>
    <style>
      body {
        margin: 0;
        background: #08090B;
        color: white;
        font-family: -apple-system, sans-serif;
        height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
        overflow: hidden;
      }
      .scene {
        perspective: 1200px;
        width: 1000px;
        height: 800px;
        display: flex;
        align-items: center;
        justify-content: center;
      }
      .stage {
        position: relative;
        width: 800px;
        height: 500px;
        transform-style: preserve-3d;
        transform: rotateX(24deg) translateY(60px);
      }
      /* BASE: extends from hinge (y=0) down to y=420px */
      .base {
        position: absolute;
        top: 0;
        left: 0;
        width: 800px;
        height: 440px;
        background: linear-gradient(to bottom, #16181E, #0E0F13);
        border: 1px solid rgba(255,255,255,0.12);
        border-radius: 18px;
        box-shadow: 0 40px 90px rgba(0,0,0,0.95);
        box-sizing: border-box;
        padding: 24px;
        transform-origin: 50% 0%;
        transform: rotateX(55deg);
      }
      /* LID: hinged at y = 0 (top of base in 3D).
         When OPEN: stands upright from y = -460px to y = 0.
         When CLOSED: folded flat on base. */
      .lid {
        position: absolute;
        top: -460px;
        left: 0;
        width: 800px;
        height: 460px;
        transform-style: preserve-3d;
        transform-origin: 50% 100%; /* Bottom edge is at y = 0 (hinge) */
        transition: transform 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        border-radius: 18px;
        box-sizing: border-box;
      }
      .lid-screen {
        position: absolute;
        inset: 0;
        border-radius: 18px;
        background: #050507;
        border: 1px solid rgba(255,255,255,0.18);
        padding: 10px;
        display: flex;
        flex-direction: column;
        box-shadow: 0 20px 60px rgba(0,0,0,0.8);
      }
      .screen-inner {
        flex: 1;
        background: #090A0E;
        border-radius: 12px;
        border: 1px solid black;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
      }
      .lid-shell {
        position: absolute;
        inset: 0;
        border-radius: 18px;
        background: linear-gradient(135deg, #1C1E24, #0D0E12);
        border: 1px solid rgba(255,255,255,0.15);
        display: flex;
        align-items: center;
        justify-content: center;
        box-shadow: 0 25px 60px rgba(0,0,0,0.85);
        pointer-events: none;
      }
    </style>
  </head>
  <body>
    <div class="scene">
      <div class="stage">
        <!-- BASE -->
        <div class="base">
          <div style="background:#090A0D; height:220px; border-radius:10px; border:1px solid #000; display:flex; align-items:center; justify-content:center; color:#666;">
            KEYBOARD WELL & SPEAKERS
          </div>
          <div style="width:260px; height:120px; margin:16px auto 0; background:#0F1014; border:1px solid rgba(255,255,255,0.08); border-radius:10px; display:flex; align-items:center; justify-content:center; color:#555;">
            FORCE TOUCH TRACKPAD
          </div>
        </div>

        <!-- LID (Open angle: -10deg to 0deg; Closed angle: 55deg) -->
        <div class="lid" id="lid" style="transform: rotateX(55deg);">
          <div class="lid-screen">
            <div class="screen-inner">
              <h2 style="color:#25D9FF; margin:0;">SPIDEY-NOTCH PRO DISPLAY</h2>
              <p style="color:#aaa;">Authentic Interface</p>
            </div>
          </div>
          <!-- Outer Shell (visible when closed) -->
          <div class="lid-shell" id="shell">
            <div style="width:50px; height:50px; background:#444; border-radius:50%; display:flex; align-items:center; justify-content:center; color:#fff; font-weight:bold;">
              
            </div>
          </div>
        </div>
      </div>
    </div>
  </body>
  </html>
  `;

  await page.setContent(testHtml);

  // 1. Closed state
  await page.screenshot({ path: '/tmp/test_closed.png' });

  // 2. Open state (rotateX: -5deg)
  await page.evaluate(() => {
    document.getElementById('lid').style.transform = 'rotateX(-5deg)';
    document.getElementById('shell').style.opacity = '0';
  });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/test_open.png' });
  await new Promise(r => setTimeout(r, 600));
  await page.screenshot({ path: '/tmp/test_open.png' });

  await browser.close();
  console.log('Test screenshots saved to /tmp/test_closed.png and /tmp/test_open.png');
}

testHinge();
