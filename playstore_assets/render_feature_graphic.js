const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const CHROME_PATH = '"C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe"';
const ASSETS_DIR = path.resolve(__dirname);
const ROOT_DIR = path.resolve(__dirname, '..');

// Load real logo as base64
const iconPath = path.join(ROOT_DIR, 'App', 'assets', 'images', 'icon.png');
const iconWhiteBgPath = path.join(ROOT_DIR, 'App', 'assets', 'images', 'icon_white_bg.png');
const logoFile = fs.existsSync(iconPath) ? iconPath : iconWhiteBgPath;

let logoBase64 = '';
if (fs.existsSync(logoFile)) {
  logoBase64 = `data:image/png;base64,${fs.readFileSync(logoFile).toString('base64')}`;
  console.log('✓ Loaded real Green Africa Farm logo from:', logoFile);
} else {
  console.warn('Warning: Logo file not found');
}

const outputPath = path.join(ASSETS_DIR, 'feature_graphic_1024x500.png');
if (fs.existsSync(outputPath)) {
  fs.unlinkSync(outputPath);
  console.log('✓ Deleted old feature_graphic_1024x500.png');
}

const htmlContent = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 1024px;
    height: 500px;
    overflow: hidden;
    background: #04160C;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
    color: #FFFFFF;
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 44px;
  }

  /* Highland ambient glow background */
  .bg-canvas {
    position: absolute;
    inset: 0;
    background: radial-gradient(circle at 18% 25%, #0B4226 0%, #062315 45%, #03140B 100%);
    z-index: 1;
  }
  .sun-aura {
    position: absolute;
    left: -40px;
    top: -60px;
    width: 480px;
    height: 480px;
    background: radial-gradient(circle, rgba(34, 197, 94, 0.28) 0%, rgba(16, 185, 129, 0.08) 50%, transparent 75%);
    filter: blur(50px);
    z-index: 1;
  }
  .accent-aura-right {
    position: absolute;
    right: 40px;
    bottom: -60px;
    width: 420px;
    height: 420px;
    background: radial-gradient(circle, rgba(16, 185, 129, 0.18) 0%, transparent 70%);
    filter: blur(60px);
    z-index: 1;
  }
  .subtle-grid {
    position: absolute;
    inset: 0;
    opacity: 0.04;
    background-image: radial-gradient(#22C55E 1.5px, transparent 1.5px);
    background-size: 24px 24px;
    z-index: 1;
  }

  /* Left Side: Brand & Value Proposition */
  .left-container {
    position: relative;
    z-index: 2;
    flex: 1;
    max-width: 550px;
    display: flex;
    flex-direction: column;
    justify-content: center;
  }
  .brand-bar {
    display: flex;
    align-items: center;
    gap: 16px;
    margin-bottom: 14px;
  }
  .brand-logo {
    width: 82px;
    height: 82px;
    border-radius: 20px;
    object-fit: cover;
    box-shadow: 0 10px 30px rgba(0,0,0,0.6), 0 0 0 2px rgba(34, 197, 94, 0.35);
    background: #0A321D;
  }
  .brand-meta {
    display: flex;
    flex-direction: column;
  }
  .brand-name {
    font-size: 32px;
    font-weight: 900;
    letter-spacing: -0.5px;
    color: #FFFFFF;
    line-height: 1.1;
  }
  .brand-name span {
    color: #22C55E;
  }
  .tagline-pill {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    margin-top: 5px;
    font-size: 11px;
    font-weight: 800;
    color: #4ADE80;
    letter-spacing: 1.5px;
    text-transform: uppercase;
  }

  .headline {
    font-size: 34px;
    font-weight: 900;
    line-height: 1.18;
    letter-spacing: -0.8px;
    margin-bottom: 10px;
    color: #FFFFFF;
  }
  .headline .highlight {
    color: #4ADE80;
  }

  .body-copy {
    font-size: 14.5px;
    line-height: 1.48;
    color: rgba(255, 255, 255, 0.86);
    margin-bottom: 18px;
  }

  .pill-row {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    margin-bottom: 18px;
  }
  .feature-pill {
    display: flex;
    align-items: center;
    gap: 6px;
    background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(74, 222, 128, 0.35);
    border-radius: 10px;
    padding: 6px 14px;
    font-size: 12px;
    font-weight: 700;
    color: #DCFCE7;
    backdrop-filter: blur(10px);
  }

  .footer-meta {
    display: flex;
    align-items: center;
    gap: 12px;
    font-size: 12px;
    color: rgba(255, 255, 255, 0.65);
    border-top: 1px solid rgba(255, 255, 255, 0.12);
    padding-top: 12px;
  }
  .footer-meta strong {
    color: #4ADE80;
    font-weight: 700;
  }
  .footer-dot {
    opacity: 0.4;
  }

  /* Right Side: Smartphone App UI Preview */
  .right-container {
    position: relative;
    z-index: 2;
    width: 380px;
    display: flex;
    justify-content: center;
    align-items: center;
  }
  .phone-frame {
    width: 295px;
    background: #061F12;
    border-radius: 34px;
    border: 4.5px solid #165330;
    box-shadow: 0 25px 60px rgba(0, 0, 0, 0.75), 0 0 40px rgba(34, 197, 94, 0.15);
    padding: 16px;
    display: flex;
    flex-direction: column;
    gap: 10px;
    transform: rotate(2.5deg);
  }
  .phone-status-bar {
    display: flex;
    justify-content: space-between;
    font-size: 10px;
    color: rgba(255, 255, 255, 0.6);
    font-weight: 600;
    padding: 0 4px;
  }
  .phone-search {
    background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.12);
    border-radius: 12px;
    padding: 8px 12px;
    font-size: 11px;
    color: rgba(255, 255, 255, 0.7);
    display: flex;
    align-items: center;
    gap: 8px;
  }
  .phone-hero {
    background: linear-gradient(135deg, #15803D 0%, #22C55E 100%);
    border-radius: 14px;
    padding: 12px 14px;
    color: white;
  }
  .phone-hero-sub {
    font-size: 9.5px;
    text-transform: uppercase;
    letter-spacing: 1px;
    color: rgba(255, 255, 255, 0.85);
    font-weight: 700;
  }
  .phone-hero-title {
    font-size: 14px;
    font-weight: 900;
    margin-top: 2px;
  }
  .phone-hero-desc {
    font-size: 10px;
    color: rgba(255, 255, 255, 0.9);
    margin-top: 2px;
  }

  .phone-item {
    background: rgba(255, 255, 255, 0.06);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 12px;
    padding: 8px 12px;
    display: flex;
    align-items: center;
    gap: 10px;
  }
  .item-emoji {
    font-size: 24px;
  }
  .item-title {
    font-size: 11.5px;
    font-weight: 800;
    color: #FFFFFF;
  }
  .item-sub {
    font-size: 10px;
    color: #4ADE80;
    font-weight: 700;
  }

  .phone-chat-bubble {
    background: #15803D;
    border-radius: 12px 12px 2px 12px;
    padding: 7px 10px;
    font-size: 10px;
    color: #FFFFFF;
    font-weight: 600;
    align-self: flex-end;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
  }

  /* Floating trust badge */
  .floating-trust-badge {
    position: absolute;
    bottom: -15px;
    left: -20px;
    background: rgba(9, 38, 22, 0.92);
    border: 1.5px solid #22C55E;
    border-radius: 14px;
    padding: 8px 14px;
    display: flex;
    align-items: center;
    gap: 10px;
    box-shadow: 0 12px 28px rgba(0, 0, 0, 0.55);
    backdrop-filter: blur(12px);
  }
  .trust-star {
    font-size: 18px;
    color: #FBBF24;
  }
  .trust-title {
    font-size: 11px;
    font-weight: 800;
    color: #FFFFFF;
  }
  .trust-sub {
    font-size: 9.5px;
    color: #4ADE80;
    font-weight: 700;
  }
</style>
</head>
<body>
  <div class="bg-canvas"></div>
  <div class="sun-aura"></div>
  <div class="accent-aura-right"></div>
  <div class="subtle-grid"></div>

  <!-- Left Content: Exact copy from greenafricafarm.com -->
  <div class="left-container">
    <div class="brand-bar">
      <img src="${logoBase64}" class="brand-logo" alt="Green Africa Farm Logo" />
      <div class="brand-meta">
        <div class="brand-name">Green Africa <span>Farm</span></div>
        <div class="tagline-pill">🌱 100% Organic & Natural • Ethiopian Highlands</div>
      </div>
    </div>

    <h1 class="headline">
      Premium Organic Produce<br/>
      <span class="highlight">From Fertile Volcanic Soil</span>
    </h1>

    <p class="body-copy">
      Fresh, chemical-free bounty grown in the fertile volcanic soils of Ethiopia. Directly from our local partner farms to your kitchen in 24 hours.
    </p>

    <div class="pill-row">
      <div class="feature-pill">🌿 100% Organic Certified</div>
      <div class="feature-pill">🚚 24h Farm to Table</div>
      <div class="feature-pill">🌋 Volcanic Soils</div>
      <div class="feature-pill">💬 Direct Merchant Chat</div>
      <div class="feature-pill">🌾 Seed to Soul</div>
    </div>

    <div class="footer-meta">
      <span>Official Portal: <strong>greenafricafarm.com</strong></span>
      <span class="footer-dot">•</span>
      <span>10+ Years Heritage</span>
      <span class="footer-dot">•</span>
      <span>RiseTech ET</span>
    </div>
  </div>

  <!-- Right Content: Clean Phone App Mockup -->
  <div class="right-container">
    <div class="phone-frame">
      <div class="phone-status-bar">
        <span>09:41</span>
        <span>ETH 4G • 100%</span>
      </div>
      <div class="phone-search">
        <span>🔍</span> Search organic harvest, teff, compost...
      </div>
      <div class="phone-hero">
        <div class="phone-hero-sub">Ethiopian Philosophy</div>
        <div class="phone-hero-title">Seed to Soul Harvest</div>
        <div class="phone-hero-desc">100% chemical-free highland bounty</div>
      </div>
      <div class="phone-item">
        <span class="item-emoji">🥬</span>
        <div>
          <div class="item-title">Fresh Highland Spinach (1kg)</div>
          <div class="item-sub">120 ETB • Harvested at dawn</div>
        </div>
      </div>
      <div class="phone-item">
        <span class="item-emoji">🌱</span>
        <div>
          <div class="item-title">Bio-Humus Vermicompost (50kg)</div>
          <div class="item-sub">950 ETB • Soil Regeneration</div>
        </div>
      </div>
      <div class="phone-chat-bubble">
        ✓ Merchant: "Fresh batch dispatched in 24h!"
      </div>
    </div>

    <!-- Floating Trust Badge -->
    <div class="floating-trust-badge">
      <span class="trust-star">★</span>
      <div>
        <div class="trust-title">4,000+ Happy Customers</div>
        <div class="trust-sub">45+ Partner Farms • MoA Verified</div>
      </div>
    </div>
  </div>
</body>
</html>`;

const tempHtml = path.join(ASSETS_DIR, `temp_feature_${Date.now()}.html`);
fs.writeFileSync(tempHtml, htmlContent, 'utf8');

const fileUrl = `file:///${tempHtml.replace(/\\/g, '/')}`;
const cmd = `${CHROME_PATH} --headless --disable-gpu --force-device-scale-factor=1 --hide-scrollbars --screenshot="${outputPath}" --window-size=1024,500 "${fileUrl}"`;

try {
  execSync(cmd, { stdio: 'pipe' });
  const stat = fs.statSync(outputPath);
  console.log(`✓ SUCCESS: Generated feature_graphic_1024x500.png (${stat.size} bytes)`);
} catch (err) {
  console.error('Error generating feature graphic:', err.message);
} finally {
  if (fs.existsSync(tempHtml)) {
    fs.unlinkSync(tempHtml);
  }
}
