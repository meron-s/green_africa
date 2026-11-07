const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const CHROME_PATH = '"C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe"';
const ASSETS_DIR = path.resolve(__dirname);
const ROOT_DIR = path.resolve(__dirname, '..');

// Load the real new logo as base64
const iconPath = path.join(ROOT_DIR, 'App', 'assets', 'images', 'icon.png');
const iconWhiteBgPath = path.join(ROOT_DIR, 'App', 'assets', 'images', 'icon_white_bg.png');
const logoFile = fs.existsSync(iconPath) ? iconPath : iconWhiteBgPath;

let logoBase64 = '';
if (fs.existsSync(logoFile)) {
  logoBase64 = `data:image/png;base64,${fs.readFileSync(logoFile).toString('base64')}`;
  console.log('✓ Loaded real new Green Africa Farm logo from:', logoFile);
} else {
  console.warn('Warning: logo not found at expected path.');
}

function renderHtmlToPng(htmlContent, outputPath, width, height) {
  const tempHtml = path.join(ASSETS_DIR, `temp_${Date.now()}_${path.basename(outputPath, '.png')}.html`);
  fs.writeFileSync(tempHtml, htmlContent, 'utf8');

  const fileUrl = `file:///${tempHtml.replace(/\\/g, '/')}`;
  const cmd = `${CHROME_PATH} --headless --disable-gpu --force-device-scale-factor=1 --hide-scrollbars --screenshot="${outputPath}" --window-size=${width},${height} "${fileUrl}"`;
  
  try {
    execSync(cmd, { stdio: 'pipe' });
    console.log(`✓ Generated: ${path.basename(outputPath)} (${width}x${height}px) - ${fs.statSync(outputPath).size} bytes`);
  } catch (err) {
    console.error(`Error generating ${outputPath}:`, err.message);
  } finally {
    if (fs.existsSync(tempHtml)) {
      fs.unlinkSync(tempHtml);
    }
  }
}

// ─────────────────────────────────────────────────────────────
// 1. APP ICON (512 x 512 PNG)
// Focus on the logo - bold, prominent, beautiful, no tiny icon in empty space!
// ─────────────────────────────────────────────────────────────
const iconHtml = `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 512px;
    height: 512px;
    overflow: hidden;
    background: #0B3A23;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .icon-wrapper {
    width: 512px;
    height: 512px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: linear-gradient(145deg, #0D472B 0%, #062616 100%);
    position: relative;
  }
  .logo-img {
    width: 440px;
    height: 440px;
    object-fit: contain;
    border-radius: 90px;
    box-shadow: 0 16px 40px rgba(0,0,0,0.45);
  }
</style>
</head>
<body>
  <div class="icon-wrapper">
    <img src="${logoBase64}" class="logo-img" alt="Green Africa Farm" />
  </div>
</body>
</html>`;

renderHtmlToPng(iconHtml, path.join(ASSETS_DIR, 'app_icon_512x512.png'), 512, 512);

// ─────────────────────────────────────────────────────────────
// 2. FEATURE GRAPHIC (1024 x 500 PNG)
// Built directly from official greenafricafarm.com website copy & branding!
// ─────────────────────────────────────────────────────────────
const featureHtml = `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 1024px;
    height: 500px;
    overflow: hidden;
    background: linear-gradient(135deg, #04180E 0%, #0B3F27 50%, #03140B 100%);
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    color: white;
    position: relative;
    display: flex;
    align-items: center;
    padding: 0 48px;
  }
  .pattern-grid {
    position: absolute;
    inset: 0;
    opacity: 0.04;
    background-image: radial-gradient(#2ECC71 2px, transparent 2px);
    background-size: 28px 28px;
  }
  .sun-aura {
    position: absolute;
    left: -80px;
    top: -80px;
    width: 500px;
    height: 500px;
    background: radial-gradient(circle, rgba(46,204,113,0.22) 0%, transparent 70%);
    filter: blur(60px);
  }
  .left-side {
    position: relative;
    z-index: 2;
    flex: 1;
    max-width: 540px;
  }
  .brand-header {
    display: flex;
    align-items: center;
    gap: 16px;
    margin-bottom: 16px;
  }
  .main-logo {
    width: 84px;
    height: 84px;
    border-radius: 20px;
    box-shadow: 0 12px 28px rgba(0,0,0,0.5);
    border: 2.5px solid rgba(255,255,255,0.25);
  }
  .brand-title {
    font-size: 34px;
    font-weight: 900;
    letter-spacing: -0.5px;
    line-height: 1.1;
  }
  .brand-title span { color: #2ECC71; }
  .brand-sub {
    font-size: 13px;
    font-weight: 700;
    color: #2ECC71;
    text-transform: uppercase;
    letter-spacing: 2px;
    margin-top: 4px;
  }
  .headline {
    font-size: 38px;
    font-weight: 900;
    line-height: 1.15;
    letter-spacing: -1px;
    margin-bottom: 12px;
    color: #FFFFFF;
  }
  .headline span { color: #2ECC71; }
  .desc {
    font-size: 16px;
    color: rgba(255,255,255,0.85);
    line-height: 1.5;
    margin-bottom: 22px;
  }
  .pills {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
    margin-bottom: 18px;
  }
  .pill {
    background: rgba(255,255,255,0.08);
    border: 1.5px solid rgba(46,204,113,0.4);
    padding: 7px 16px;
    border-radius: 12px;
    font-size: 13px;
    font-weight: 800;
    color: #E2F5EA;
  }
  .web-tag {
    font-size: 13px;
    color: rgba(255,255,255,0.6);
    font-weight: 600;
    display: flex;
    align-items: center;
    gap: 8px;
  }
  .web-tag strong { color: #2ECC71; }

  .right-side {
    position: relative;
    z-index: 2;
    width: 390px;
    display: flex;
    justify-content: center;
    align-items: center;
  }
  .phone-card {
    width: 300px;
    background: #092C1A;
    border-radius: 36px;
    border: 5px solid #1C5A37;
    box-shadow: 0 30px 80px rgba(0,0,0,0.65);
    padding: 18px;
    display: flex;
    flex-direction: column;
    gap: 12px;
    transform: rotate(2deg);
  }
  .top-search {
    background: rgba(255,255,255,0.08);
    border-radius: 14px;
    padding: 10px 14px;
    font-size: 12px;
    color: rgba(255,255,255,0.7);
    display: flex;
    align-items: center;
    gap: 8px;
  }
  .promo-box {
    background: linear-gradient(135deg, #1B7A4A, #2ECC71);
    border-radius: 16px;
    padding: 14px;
  }
  .promo-box h4 { font-size: 14px; font-weight: 900; color: white; }
  .promo-box p { font-size: 11px; color: rgba(255,255,255,0.92); margin-top: 3px; }
  .prod-item {
    background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.1);
    border-radius: 14px;
    padding: 10px 12px;
    display: flex;
    gap: 12px;
    align-items: center;
  }
  .prod-item .icon { font-size: 28px; }
  .prod-item h5 { font-size: 12px; font-weight: 800; color: white; }
  .prod-item p { font-size: 11px; color: #2ECC71; font-weight: 800; }
  .chat-snip {
    background: #1B7A4A;
    border-radius: 12px;
    padding: 8px 12px;
    font-size: 11px;
    color: white;
    align-self: flex-end;
  }
</style>
</head>
<body>
  <div class="pattern-grid"></div>
  <div class="sun-aura"></div>
  
  <div class="left-side">
    <div class="brand-header">
      <img src="${logoBase64}" class="main-logo" alt="Green Africa Farm Logo" />
      <div>
        <div class="brand-title">Green Africa <span>Farm</span></div>
        <div class="brand-sub">100% Organic & Natural • Ethiopian Highlands</div>
      </div>
    </div>
    <h1 class="headline">From Volcanic Soil to <span>Your Table in 24h</span></h1>
    <p class="desc">Fresh chemical-free highland bounty, certified seed varieties, bio-fertilizers, and direct in-app farmer & merchant negotiation.</p>
    <div class="pills">
      <div class="pill">🌿 100% Organic Certified</div>
      <div class="pill">🌋 Volcanic Soils</div>
      <div class="pill">🚚 24h Farm to Table</div>
      <div class="pill">💬 1-on-1 Dealer Chat</div>
      <div class="pill">🌾 45+ Partner Farms</div>
    </div>
    <div class="web-tag">
      <span>Official Portal:</span>
      <strong>greenafricafarm.com</strong>
      <span>• Partnered with RiseTech ET</span>
    </div>
  </div>

  <div class="right-side">
    <div class="phone-card">
      <div class="top-search">
        <span>🔍</span> Search organic harvest, seed, fertilizer...
      </div>
      <div class="promo-box">
        <h4>🌱 Seed to Soul Heritage</h4>
        <p>Pure Ethiopian highland harvest • Delivered fast</p>
      </div>
      <div class="prod-item">
        <div class="icon">🌱</div>
        <div>
          <h5>Bio-Humus Vermicompost (50kg)</h5>
          <p>950 ETB • 100% Natural Soil Nutrient</p>
        </div>
      </div>
      <div class="prod-item">
        <div class="icon">🌾</div>
        <div>
          <h5>Granular Urea 46% Crop Nutrient (50kg)</h5>
          <p>3,200 ETB • Verified Merchant Stock</p>
        </div>
      </div>
      <div class="chat-snip">
        ✓ Merchant: "Fresh batch dispatched in 24h!"
      </div>
    </div>
  </div>
</body>
</html>`;

renderHtmlToPng(featureHtml, path.join(ASSETS_DIR, 'feature_graphic_1024x500.png'), 1024, 500);

// ─────────────────────────────────────────────────────────────
// BASE TEMPLATE FOR PHONE SCREENSHOTS (1080 x 1920)
// High-converting poster design:
// Top: Big bold marketing title & subtitle
// Bottom: Pixel-perfect replica of the actual app UI from screenshots!
// ─────────────────────────────────────────────────────────────

function createPlayStorePoster(opts) {
  return `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 1080px;
    height: 1920px;
    overflow: hidden;
    background: linear-gradient(180deg, #051C11 0%, #0B3923 38%, #03140C 100%);
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    color: white;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 80px 40px 0;
    position: relative;
  }
  .top-banner {
    width: 1000px;
    text-align: center;
    margin-bottom: 36px;
    z-index: 2;
  }
  .tag-badge {
    display: inline-block;
    background: rgba(46, 204, 113, 0.16);
    border: 2px solid rgba(46, 204, 113, 0.45);
    padding: 10px 28px;
    border-radius: 30px;
    font-size: 22px;
    font-weight: 800;
    color: #2ECC71;
    text-transform: uppercase;
    letter-spacing: 2px;
    margin-bottom: 18px;
  }
  .title-text {
    font-size: 62px;
    font-weight: 900;
    line-height: 1.15;
    letter-spacing: -1px;
    margin-bottom: 12px;
    color: #FFFFFF;
  }
  .title-text span { color: #2ECC71; }
  .subtitle-text {
    font-size: 28px;
    color: rgba(255,255,255,0.75);
    line-height: 1.35;
    max-width: 900px;
    margin: 0 auto;
  }

  /* REALISTIC PHONE CONTAINER */
  .device-mockup {
    width: 860px;
    height: 1460px;
    background: #FFFFFF;
    border-radius: 54px 54px 0 0;
    border: 12px solid #1A4D32;
    border-bottom: none;
    box-shadow: 0 40px 100px rgba(0,0,0,0.85);
    overflow: hidden;
    display: flex;
    flex-direction: column;
    color: #111827;
    position: relative;
    z-index: 2;
  }
  .status-bar {
    height: 40px;
    background: #FFFFFF;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0 30px;
    font-size: 16px;
    font-weight: 700;
    color: #111827;
  }
  .phone-screen {
    flex: 1;
    background: #FAFCFA;
    display: flex;
    flex-direction: column;
    overflow: hidden;
  }

  /* BOTTOM NAVIGATION BAR (Exact replica of app) */
  .nav-bar {
    height: 90px;
    background: #FFFFFF;
    border-top: 1px solid #E5E7EB;
    display: flex;
    justify-content: space-around;
    align-items: center;
    padding: 0 20px;
  }
  .nav-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 4px;
    font-size: 15px;
    font-weight: 600;
    color: #6B7280;
  }
  .nav-item.active {
    color: #0B4A2D;
    font-weight: 800;
  }
  .nav-item.active .pill-icon {
    background: #E2F5EA;
    color: #0B4A2D;
    padding: 4px 22px;
    border-radius: 20px;
  }

  ${opts.customCss || ''}
</style>
</head>
<body>
  <div class="top-banner">
    <div class="tag-badge">${opts.badge}</div>
    <h1 class="title-text">${opts.headline}</h1>
    <p class="subtitle-text">${opts.subheadline}</p>
  </div>

  <div class="device-mockup">
    <div class="status-bar">
      <span>9:41</span>
      <span>●●● 5G 100%</span>
    </div>
    <div class="phone-screen">
      ${opts.screenHtml}
    </div>
    <div class="nav-bar">
      <div class="nav-item ${opts.activeTab === 'home' ? 'active' : ''}">
        <span class="${opts.activeTab === 'home' ? 'pill-icon' : ''}">🏠</span>
        <span>Home</span>
      </div>
      <div class="nav-item ${opts.activeTab === 'categories' ? 'active' : ''}">
        <span class="${opts.activeTab === 'categories' ? 'pill-icon' : ''}">㗊</span>
        <span>Categories</span>
      </div>
      <div class="nav-item ${opts.activeTab === 'saved' ? 'active' : ''}">
        <span>♡</span>
        <span>Saved</span>
      </div>
      <div class="nav-item ${opts.activeTab === 'messages' ? 'active' : ''}">
        <span class="${opts.activeTab === 'messages' ? 'pill-icon' : ''}">💬</span>
        <span>Messages</span>
      </div>
      <div class="nav-item ${opts.activeTab === 'profile' ? 'active' : ''}">
        <span class="${opts.activeTab === 'profile' ? 'pill-icon' : ''}">👤</span>
        <span>Profile</span>
      </div>
    </div>
  </div>
</body>
</html>`;
}

// ─────────────────────────────────────────────────────────────
// SCREENSHOT 1: Real Home Screen UI
// ─────────────────────────────────────────────────────────────
const screen1Html = createPlayStorePoster({
  badge: 'Direct Agro-Marketplace',
  headline: 'Direct Agricultural <span>Inputs & Harvest</span>',
  subheadline: 'Certified seed varieties, bio-fertilizers, and farm equipment with live dealer pricing.',
  activeTab: 'home',
  customCss: `
    .app-header {
      padding: 16px 24px;
      display: flex;
      align-items: center;
      gap: 14px;
      background: #FFFFFF;
    }
    .header-logo {
      width: 52px;
      height: 52px;
      border-radius: 14px;
      border: 2px solid #0B4A2D;
    }
    .search-input {
      flex: 1;
      height: 48px;
      background: #F3F4F6;
      border-radius: 24px;
      display: flex;
      align-items: center;
      padding: 0 18px;
      font-size: 16px;
      color: #9CA3AF;
      gap: 10px;
    }
    .lang-pill {
      background: #E2F5EA;
      color: #0B4A2D;
      padding: 8px 14px;
      border-radius: 18px;
      font-size: 15px;
      font-weight: 700;
    }
    .sub-tabs {
      display: flex;
      gap: 28px;
      padding: 14px 26px 8px;
      border-bottom: 1px solid #F3F4F6;
      background: #FFFFFF;
    }
    .s-tab {
      font-size: 18px;
      font-weight: 700;
      color: #6B7280;
      padding-bottom: 10px;
    }
    .s-tab.active {
      color: #0B4A2D;
      border-bottom: 4px solid #0B4A2D;
    }
    
    /* CAROUSEL CARDS */
    .hero-carousel {
      display: flex;
      gap: 16px;
      padding: 20px 24px;
    }
    .hero-card-main {
      flex: 2;
      height: 240px;
      background: linear-gradient(180deg, rgba(0,0,0,0.1) 0%, rgba(0,0,0,0.85) 100%), #1B7A4A;
      border-radius: 28px;
      padding: 20px;
      display: flex;
      flex-direction: column;
      justify-content: flex-end;
      color: white;
    }
    .hero-card-side {
      flex: 1;
      display: flex;
      flex-direction: column;
      gap: 12px;
    }
    .hero-mini {
      height: 114px;
      background: #0B3A23;
      border-radius: 20px;
      padding: 14px;
      display: flex;
      flex-direction: column;
      justify-content: flex-end;
      color: white;
    }

    /* HARVEST CATEGORIES SECTION */
    .section-head {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 10px 26px;
    }
    .section-head h3 { font-size: 24px; font-weight: 900; color: #0B4A2D; }
    .section-head span { font-size: 17px; font-weight: 800; color: #0B4A2D; }
    
    .cat-tiles {
      display: flex;
      gap: 16px;
      padding: 0 24px 16px;
    }
    .tile {
      background: #FFFFFF;
      border: 1px solid #E5E7EB;
      border-radius: 20px;
      padding: 14px;
      display: flex;
      align-items: center;
      gap: 12px;
      font-size: 15px;
      font-weight: 700;
      color: #1F2937;
    }

    /* PRODUCT CARDS */
    .prod-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 18px;
      padding: 10px 24px 20px;
    }
    .prod-card {
      background: #FFFFFF;
      border: 1px solid #E5E7EB;
      border-radius: 24px;
      overflow: hidden;
      display: flex;
      flex-direction: column;
    }
    .prod-img {
      height: 160px;
      background: #E5E7EB;
      position: relative;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 60px;
    }
    .badge-disc {
      position: absolute;
      top: 12px;
      left: 12px;
      background: #0B4A2D;
      color: white;
      font-size: 13px;
      font-weight: 800;
      padding: 4px 10px;
      border-radius: 12px;
    }
    .heart-btn {
      position: absolute;
      top: 12px;
      right: 12px;
      width: 34px;
      height: 34px;
      background: white;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 18px;
      color: #9CA3AF;
    }
    .prod-body { padding: 16px; }
    .prod-body h4 { font-size: 16px; font-weight: 800; line-height: 1.3; color: #111827; margin-bottom: 6px; }
    .prod-body .price { font-size: 18px; font-weight: 900; color: #0B4A2D; }
    .prod-body .old-price { font-size: 13px; color: #9CA3AF; text-decoration: line-through; margin-left: 6px; }
  `,
  screenHtml: `
    <div class="app-header">
      <img src="${logoBase64}" class="header-logo" alt="Green Africa Farm" />
      <div class="search-input">🔍 Search fresh produce, inputs...</div>
      <div class="lang-pill">文 EN ▾</div>
    </div>
    <div class="sub-tabs">
      <div class="s-tab active">All</div>
      <div class="s-tab">Bio-Fertilizers & Soil Regeneration</div>
    </div>
    
    <div class="hero-carousel">
      <div class="hero-card-main">
        <h4 style="font-size:22px;font-weight:800;">Chelated Multi-Micronutrients</h4>
        <p style="font-size:18px;color:#2ECC71;font-weight:900;">880 ETB</p>
      </div>
      <div class="hero-card-side">
        <div class="hero-mini">
          <p style="font-size:14px;font-weight:700;">Agricultural NPK</p>
          <span style="font-size:15px;color:#2ECC71;font-weight:900;">780 ETB</span>
        </div>
        <div class="hero-mini">
          <p style="font-size:14px;font-weight:700;">Broad-Spectrum Spray</p>
          <span style="font-size:15px;color:#2ECC71;font-weight:900;">940 ETB</span>
        </div>
      </div>
    </div>

    <div class="section-head">
      <h3>Harvest Categories</h3>
      <span>See All</span>
    </div>
    <div class="cat-tiles">
      <div class="tile">🌱 Bio-Fertilizers & Regeneration</div>
      <div class="tile">🛡️ Biological Defense</div>
    </div>

    <div class="prod-grid">
      <div class="prod-card">
        <div class="prod-img">
          <div class="badge-disc">-12%</div>
          <div class="heart-btn">♡</div>
          🌾
        </div>
        <div class="prod-body">
          <h4>Granular Urea 46% High-Nitrogen Crop Fertilizer (50kg)</h4>
          <div><span class="price">3,200 ETB</span><span class="old-price">3,650</span></div>
        </div>
      </div>
      <div class="prod-card">
        <div class="prod-img">
          <div class="badge-disc">-21%</div>
          <div class="heart-btn">♡</div>
          🚜
        </div>
        <div class="prod-body">
          <h4>Premium Bio-Humus Vermicompost & Organic Fertilizer (50kg)</h4>
          <div><span class="price">950 ETB</span><span class="old-price">1,200</span></div>
        </div>
      </div>
    </div>
  `
});

renderHtmlToPng(screen1Html, path.join(ASSETS_DIR, 'screenshot_1_home_feed.png'), 1080, 1920);

// ─────────────────────────────────────────────────────────────
// SCREENSHOT 2: Real Categories Screen UI
// ─────────────────────────────────────────────────────────────
const screen2Html = createPlayStorePoster({
  badge: 'Complete Catalog',
  headline: 'Six Specialized <span>Harvest Categories</span>',
  subheadline: 'Seeds, bio-nutrients, crop protection, mechanization, livestock, and field tools.',
  activeTab: 'categories',
  customCss: `
    .app-header {
      padding: 16px 24px;
      display: flex;
      align-items: center;
      gap: 14px;
      background: #FFFFFF;
    }
    .header-logo {
      width: 52px;
      height: 52px;
      border-radius: 14px;
      border: 2px solid #0B4A2D;
    }
    .search-input {
      flex: 1;
      height: 48px;
      background: #F3F4F6;
      border-radius: 24px;
      display: flex;
      align-items: center;
      padding: 0 18px;
      font-size: 16px;
      color: #9CA3AF;
      gap: 10px;
    }
    .lang-pill {
      background: #E2F5EA;
      color: #0B4A2D;
      padding: 8px 14px;
      border-radius: 18px;
      font-size: 15px;
      font-weight: 700;
    }

    /* 6 CATEGORY GRID */
    .cat-grid-6 {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 14px;
      padding: 20px 24px 14px;
    }
    .cat-cell {
      background: #FFFFFF;
      border: 1px solid #E5E7EB;
      border-radius: 24px;
      padding: 20px 12px;
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
      box-shadow: 0 4px 12px rgba(0,0,0,0.02);
    }
    .icon-badge {
      width: 54px;
      height: 54px;
      background: #0B4A2D;
      color: white;
      border-radius: 16px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 26px;
      margin-bottom: 12px;
    }
    .cat-cell h5 {
      font-size: 14px;
      font-weight: 800;
      line-height: 1.3;
      color: #0B4A2D;
    }

    /* FILTER PILLS */
    .chips-row {
      display: flex;
      gap: 10px;
      padding: 10px 24px 16px;
    }
    .chip {
      padding: 8px 20px;
      border-radius: 20px;
      font-size: 15px;
      font-weight: 700;
      border: 1.5px solid #E5E7EB;
      background: #FFFFFF;
      color: #374151;
    }
    .chip.active {
      background: #0B4A2D;
      color: white;
      border-color: #0B4A2D;
    }

    /* ITEMS LIST */
    .list-banner {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 12px 24px;
      background: #E2F5EA;
      border-radius: 20px;
      margin: 0 24px 16px;
    }
    .list-banner strong { font-size: 16px; color: #0B4A2D; }
    .badge-pop {
      background: #FFFFFF;
      color: #0B4A2D;
      font-size: 14px;
      font-weight: 800;
      padding: 6px 14px;
      border-radius: 14px;
    }

    .prod-row {
      background: #FFFFFF;
      border: 1px solid #E5E7EB;
      border-radius: 22px;
      margin: 0 24px 14px;
      padding: 16px;
      display: flex;
      align-items: center;
      gap: 18px;
    }
    .prod-row .thumb {
      width: 80px;
      height: 80px;
      background: #F3F4F6;
      border-radius: 18px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 38px;
    }
    .prod-row-info { flex: 1; }
    .prod-row-info .tag { font-size: 12px; font-weight: 800; color: #0B4A2D; text-transform: uppercase; }
    .prod-row-info h4 { font-size: 16px; font-weight: 800; color: #111827; margin: 2px 0 6px; }
    .prod-row-info .price { font-size: 18px; font-weight: 900; color: #0B4A2D; }
  `,
  screenHtml: `
    <div class="app-header">
      <img src="${logoBase64}" class="header-logo" alt="Green Africa Farm" />
      <div class="search-input">🔍 Search fresh produce, inputs...</div>
      <div class="lang-pill">文 EN ▾</div>
    </div>

    <div class="cat-grid-6">
      <div class="cat-cell"><div class="icon-badge">🧪</div><h5>Bio-Fertilizers & Soil Regene...</h5></div>
      <div class="cat-cell"><div class="icon-badge">🛡️</div><h5>Biological & Crop Defense...</h5></div>
      <div class="cat-cell"><div class="icon-badge">🌾</div><h5>Certified Seeds & High-Yield...</h5></div>
      <div class="cat-cell"><div class="icon-badge">🚜</div><h5>Mechanization & Solar Irrigat...</h5></div>
      <div class="cat-cell"><div class="icon-badge">🐄</div><h5>Livestock Nutrition & Ve...</h5></div>
      <div class="cat-cell"><div class="icon-badge">🔧</div><h5>Precision Field Hardware & P...</h5></div>
    </div>

    <div class="chips-row">
      <div class="chip active">All</div>
      <div class="chip">Foliar Nutrition & Chelated Micronutrients</div>
    </div>

    <div class="list-banner">
      <strong>🛍️ 4 items • Bio-Fertilizers & Soil Regeneration</strong>
      <span class="badge-pop">Popular</span>
    </div>

    <div class="prod-row">
      <div class="thumb">🧪</div>
      <div class="prod-row-info">
        <div class="tag">Bio-Fertilizers & Soil Regeneration</div>
        <h4>Granular Urea 46% High-Nitrogen Crop Fertilizer (50kg)</h4>
        <div class="price">3,200 ETB</div>
      </div>
      <div style="font-size:22px;color:#9CA3AF;">♡</div>
    </div>

    <div class="prod-row">
      <div class="thumb">🌱</div>
      <div class="prod-row-info">
        <div class="tag">Bio-Fertilizers & Soil Regeneration</div>
        <h4>Premium Bio-Humus Vermicompost & Organic Fertilizer (50kg)</h4>
        <div class="price">950 ETB</div>
      </div>
      <div style="font-size:22px;color:#9CA3AF;">♡</div>
    </div>
  `
});

renderHtmlToPng(screen2Html, path.join(ASSETS_DIR, 'screenshot_2_categories_catalog.png'), 1080, 1920);

// ─────────────────────────────────────────────────────────────
// SCREENSHOT 3: Real Messages / In-App Chat Screen UI
// ─────────────────────────────────────────────────────────────
const screen3Html = createPlayStorePoster({
  badge: 'Direct Negotiation',
  headline: 'Instant Peer-to-Peer <span>Dealer Chat</span>',
  subheadline: 'Chat directly with certified merchants, request bulk discounts, and agree on delivery.',
  activeTab: 'messages',
  customCss: `
    .chat-app-bar {
      padding: 18px 24px;
      background: #FFFFFF;
      border-bottom: 1px solid #E5E7EB;
      display: flex;
      align-items: center;
      gap: 16px;
    }
    .back-arrow { font-size: 26px; color: #111827; }
    .chat-title h4 { font-size: 22px; font-weight: 800; color: #111827; }
    .chat-title .badge-moa {
      display: inline-block;
      background: #E2F5EA;
      color: #0B4A2D;
      font-size: 13px;
      font-weight: 800;
      padding: 2px 10px;
      border-radius: 10px;
      margin-top: 4px;
    }

    .chat-stream {
      flex: 1;
      padding: 24px;
      display: flex;
      flex-direction: column;
      gap: 20px;
    }
    .bubble {
      max-width: 78%;
      padding: 18px 22px;
      border-radius: 24px;
      font-size: 20px;
      line-height: 1.4;
      display: flex;
      flex-direction: column;
      gap: 6px;
    }
    .bubble.user {
      align-self: flex-end;
      background: #0B4A2D;
      color: #FFFFFF;
      border-bottom-right-radius: 4px;
    }
    .bubble.user .time {
      font-size: 14px;
      color: #E2F5EA;
      align-self: flex-end;
    }
    .bubble.merchant {
      align-self: flex-start;
      background: #FFFFFF;
      border: 1px solid #E5E7EB;
      color: #111827;
      border-bottom-left-radius: 4px;
    }
    .bubble.merchant .time {
      font-size: 14px;
      color: #9CA3AF;
      align-self: flex-start;
    }

    .chat-bottom {
      padding: 16px 24px;
      background: #FFFFFF;
      border-top: 1px solid #E5E7EB;
      display: flex;
      align-items: center;
      gap: 14px;
    }
    .msg-field {
      flex: 1;
      height: 54px;
      background: #F9FAFB;
      border: 1.5px solid #E5E7EB;
      border-radius: 28px;
      padding: 0 22px;
      font-size: 18px;
      color: #9CA3AF;
      display: flex;
      align-items: center;
    }
    .send-circle {
      width: 54px;
      height: 54px;
      background: #0B4A2D;
      color: white;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 22px;
    }
  `,
  screenHtml: `
    <div class="chat-app-bar">
      <div class="back-arrow">←</div>
      <div class="chat-title">
        <h4>Green Africa Merchant</h4>
        <span class="badge-moa">MoA Verified</span>
        <span style="font-size:14px;color:#6B7280;margin-left:6px;">Premium Bio-Humus Vermicompost</span>
      </div>
    </div>

    <div class="chat-stream">
      <div class="bubble user">
        <span>hey merchant, do you have 20 bags of certified seed in stock?</span>
        <div class="time">7:34 PM ✓</div>
      </div>
      <div class="bubble merchant">
        <span>hello buyer, yes we have freshly inspected batches ready for Adama dispatch!</span>
        <div class="time">7:34 PM</div>
      </div>
      <div class="bubble user">
        <span>Can we agree on wholesale pricing for the 20 bags?</span>
        <div class="time">7:35 PM ✓</div>
      </div>
      <div class="bubble merchant">
        <span>Special bulk discount applied! Scheduled for delivery this Friday.</span>
        <div class="time">7:36 PM</div>
      </div>
    </div>

    <div class="chat-bottom">
      <div class="msg-field">Type a message...</div>
      <div class="send-circle">➤</div>
    </div>
  `
});

renderHtmlToPng(screen3Html, path.join(ASSETS_DIR, 'screenshot_3_merchant_chat.png'), 1080, 1920);

// ─────────────────────────────────────────────────────────────
// SCREENSHOT 4: Real Harvest Profile Screen UI
// ─────────────────────────────────────────────────────────────
const screen4Html = createPlayStorePoster({
  badge: 'Easy Account Management',
  headline: 'Harvest Profile & <span>Merchant Tools</span>',
  subheadline: 'Manage your verified grower profile, become an agro-dealer, and configure multilingual preferences.',
  activeTab: 'profile',
  customCss: `
    .profile-title {
      text-align: center;
      font-size: 26px;
      font-weight: 900;
      color: #0B4A2D;
      padding: 20px 0 10px;
    }
    
    /* USER CARD */
    .user-card {
      background: #E2F5EA;
      border: 1px solid rgba(11,74,45,0.15);
      border-radius: 28px;
      margin: 10px 24px 20px;
      padding: 24px;
      display: flex;
      align-items: center;
      gap: 20px;
    }
    .avatar-ring {
      width: 74px;
      height: 74px;
      border-radius: 50%;
      border: 3px solid #0B4A2D;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 34px;
      background: white;
    }
    .user-details { flex: 1; }
    .user-details h4 { font-size: 24px; font-weight: 900; color: #111827; }
    .user-details p { font-size: 17px; color: #0B4A2D; font-weight: 700; margin-top: 2px; }
    .edit-btn {
      width: 44px;
      height: 44px;
      background: white;
      border-radius: 14px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 20px;
      color: #0B4A2D;
      box-shadow: 0 4px 10px rgba(0,0,0,0.06);
    }

    /* MENU TILES */
    .menu-list {
      display: flex;
      flex-direction: column;
      gap: 12px;
      padding: 0 24px;
    }
    .menu-tile {
      background: #FFFFFF;
      border: 1px solid #E5E7EB;
      border-radius: 20px;
      padding: 18px 20px;
      display: flex;
      align-items: center;
      gap: 16px;
    }
    .tile-icon {
      width: 48px;
      height: 48px;
      background: #E2F5EA;
      color: #0B4A2D;
      border-radius: 14px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 22px;
    }
    .tile-label {
      flex: 1;
      font-size: 18px;
      font-weight: 800;
      color: #111827;
    }
    .tile-badge {
      background: #E2F5EA;
      color: #0B4A2D;
      font-size: 14px;
      font-weight: 800;
      padding: 6px 14px;
      border-radius: 14px;
    }

    /* LOGOUT BUTTON */
    .logout-btn {
      background: #0B4A2D;
      color: white;
      margin: 26px 24px 12px;
      padding: 18px;
      border-radius: 28px;
      font-size: 20px;
      font-weight: 900;
      text-align: center;
      letter-spacing: 1px;
    }
    .version-tag {
      text-align: center;
      font-size: 15px;
      color: #9CA3AF;
      font-weight: 600;
      margin-bottom: 20px;
    }
  `,
  screenHtml: `
    <div class="profile-title">Harvest Profile</div>

    <div class="user-card">
      <div class="avatar-ring">👤</div>
      <div class="user-details">
        <h4>Abebe Kebede</h4>
        <p>customer@gmail.com</p>
      </div>
      <div class="edit-btn">✎</div>
    </div>

    <div class="menu-list">
      <div class="menu-tile">
        <div class="tile-icon">🏪</div>
        <div class="tile-label">Become a Merchant / Seller</div>
        <div class="tile-badge">Explore More &gt;</div>
      </div>
      <div class="menu-tile">
        <div class="tile-icon">👤</div>
        <div class="tile-label">Edit Profile Information</div>
        <div class="tile-badge">Personal &gt;</div>
      </div>
      <div class="menu-tile">
        <div class="tile-icon">🔒</div>
        <div class="tile-label">Change Security PIN / Password</div>
        <div class="tile-badge">Security &gt;</div>
      </div>
      <div class="menu-tile">
        <div class="tile-icon">💬</div>
        <div class="tile-label">Merchant & Customer Chats</div>
        <div class="tile-badge">Direct &gt;</div>
      </div>
      <div class="menu-tile">
        <div class="tile-icon">🌐</div>
        <div class="tile-label">App Language</div>
        <div style="color:#9CA3AF;font-weight:800;">&gt;</div>
      </div>
      <div class="menu-tile">
        <div class="tile-icon">🌱</div>
        <div class="tile-label">About Green Africa Farm</div>
        <div style="color:#9CA3AF;font-weight:800;">&gt;</div>
      </div>
    </div>

    <div class="logout-btn">
      ⏻ LOGOUT
    </div>
    <div class="version-tag">Version 1.0.0 (Stable)</div>
  `
});

renderHtmlToPng(screen4Html, path.join(ASSETS_DIR, 'screenshot_4_harvest_profile.png'), 1080, 1920);

console.log('\nAll custom, professional assets recreated perfectly in playstore_assets/ folder!');
