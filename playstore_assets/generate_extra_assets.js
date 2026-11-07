const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const CHROME_PATH = '"C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe"';
const ASSETS_DIR = path.resolve(__dirname);
const ROOT_DIR = path.resolve(__dirname, '..');

// Subdirectories
const TABLET_7_DIR = path.join(ASSETS_DIR, 'tablet_7inch');
const TABLET_10_DIR = path.join(ASSETS_DIR, 'tablet_10inch');
const DESKTOP_DIR = path.join(ASSETS_DIR, 'desktop');
const XR_DIR = path.join(ASSETS_DIR, 'android_xr');

[TABLET_7_DIR, TABLET_10_DIR, DESKTOP_DIR, XR_DIR].forEach(dir => {
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
});

// Load real logo as base64
const iconPath = path.join(ROOT_DIR, 'App', 'assets', 'images', 'icon.png');
const iconWhiteBgPath = path.join(ROOT_DIR, 'App', 'assets', 'images', 'icon_white_bg.png');
const logoFile = fs.existsSync(iconPath) ? iconPath : iconWhiteBgPath;

let logoBase64 = '';
if (fs.existsSync(logoFile)) {
  logoBase64 = `data:image/png;base64,${fs.readFileSync(logoFile).toString('base64')}`;
}

function renderHtmlToPng(htmlContent, outputPath, width, height) {
  const tempHtml = path.join(ASSETS_DIR, `temp_${Date.now()}_${Math.random().toString(36).substring(7)}.html`);
  fs.writeFileSync(tempHtml, htmlContent, 'utf8');

  const fileUrl = `file:///${tempHtml.replace(/\\/g, '/')}`;
  const cmd = `${CHROME_PATH} --headless --disable-gpu --force-device-scale-factor=1 --hide-scrollbars --screenshot="${outputPath}" --window-size=${width},${height} "${fileUrl}"`;
  
  try {
    execSync(cmd, { stdio: 'pipe' });
    const stat = fs.statSync(outputPath);
    console.log(`✓ Generated: ${path.relative(ASSETS_DIR, outputPath)} (${width}x${height}px) - ${stat.size} bytes`);
  } catch (err) {
    console.error(`Error generating ${outputPath}:`, err.message);
  } finally {
    if (fs.existsSync(tempHtml)) {
      fs.unlinkSync(tempHtml);
    }
  }
}

// ─────────────────────────────────────────────────────────────
// 1. TABLET SCREENSHOTS (7-inch and 10-inch)
// 1080 x 1920 (9:16 aspect ratio, perfectly meets both 7" and 10" criteria)
// ─────────────────────────────────────────────────────────────
const phoneScreen1 = path.join(ASSETS_DIR, 'screenshot_1_home_feed.png');
const phoneScreen2 = path.join(ASSETS_DIR, 'screenshot_2_categories_catalog.png');
const phoneScreen3 = path.join(ASSETS_DIR, 'screenshot_3_merchant_chat.png');
const phoneScreen4 = path.join(ASSETS_DIR, 'screenshot_4_harvest_profile.png');

// Copy/link to 7-inch and 10-inch folders
const screens = [
  { src: phoneScreen1, name: 'screenshot_1_home_feed.png' },
  { src: phoneScreen2, name: 'screenshot_2_categories_catalog.png' },
  { src: phoneScreen3, name: 'screenshot_3_merchant_chat.png' },
  { src: phoneScreen4, name: 'screenshot_4_harvest_profile.png' }
];

screens.forEach(s => {
  if (fs.existsSync(s.src)) {
    fs.copyFileSync(s.src, path.join(TABLET_7_DIR, s.name));
    fs.copyFileSync(s.src, path.join(TABLET_10_DIR, s.name));
  }
});
console.log('✓ Copied 4 screenshots to tablet_7inch/ and tablet_10inch/ (1080x1920, 9:16 ratio)');

// ─────────────────────────────────────────────────────────────
// 2. DESKTOP SCREENSHOTS (1920 x 1080, 16:9 Landscape)
// ─────────────────────────────────────────────────────────────

function getDesktopTemplate({ badge, title, subtitle, mainContent }) {
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 1920px;
    height: 1080px;
    overflow: hidden;
    background: #04140B;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
    color: #FFFFFF;
    position: relative;
    display: flex;
    flex-direction: column;
    padding: 36px 60px;
  }
  .bg-glow {
    position: absolute;
    inset: 0;
    background: radial-gradient(circle at 50% 20%, #0A3A21 0%, #04160C 60%, #020C06 100%);
    z-index: 1;
  }
  .grid-pattern {
    position: absolute;
    inset: 0;
    opacity: 0.035;
    background-image: radial-gradient(#22C55E 2px, transparent 2px);
    background-size: 32px 32px;
    z-index: 1;
  }

  /* Header banner */
  .top-bar {
    position: relative;
    z-index: 2;
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 24px;
  }
  .brand-group {
    display: flex;
    align-items: center;
    gap: 18px;
  }
  .brand-logo {
    width: 64px;
    height: 64px;
    border-radius: 16px;
    box-shadow: 0 8px 24px rgba(0,0,0,0.5), 0 0 0 2px rgba(34,197,94,0.3);
  }
  .brand-text h1 {
    font-size: 26px;
    font-weight: 900;
    letter-spacing: -0.5px;
  }
  .brand-text h1 span { color: #22C55E; }
  .brand-text p {
    font-size: 12px;
    color: #4ADE80;
    font-weight: 700;
    letter-spacing: 1px;
    text-transform: uppercase;
  }
  .title-area {
    text-align: center;
  }
  .feature-tag {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    background: rgba(34,197,94,0.15);
    border: 1px solid rgba(34,197,94,0.4);
    padding: 6px 16px;
    border-radius: 20px;
    font-size: 13px;
    font-weight: 800;
    color: #4ADE80;
    margin-bottom: 8px;
  }
  .feature-headline {
    font-size: 32px;
    font-weight: 900;
    letter-spacing: -0.5px;
  }
  .feature-sub {
    font-size: 15px;
    color: rgba(255,255,255,0.8);
    margin-top: 4px;
  }
  .meta-pills {
    display: flex;
    gap: 12px;
  }
  .pill {
    background: rgba(255,255,255,0.06);
    border: 1px solid rgba(255,255,255,0.12);
    border-radius: 12px;
    padding: 8px 16px;
    font-size: 13px;
    font-weight: 700;
    color: #E2F5EA;
  }

  /* Desktop App Window Mockup */
  .desktop-window {
    position: relative;
    z-index: 2;
    flex: 1;
    background: #092617;
    border-radius: 20px;
    border: 2px solid #1A5433;
    box-shadow: 0 30px 80px rgba(0,0,0,0.7), 0 0 50px rgba(34,197,94,0.12);
    display: flex;
    flex-direction: column;
    overflow: hidden;
  }
  .window-top {
    height: 48px;
    background: #061A0F;
    border-bottom: 1px solid rgba(255,255,255,0.08);
    display: flex;
    align-items: center;
    padding: 0 20px;
    gap: 16px;
  }
  .window-dots {
    display: flex;
    gap: 8px;
  }
  .dot { width: 12px; height: 12px; border-radius: 50%; }
  .dot-red { background: #EF4444; }
  .dot-yellow { background: #F59E0B; }
  .dot-green { background: #10B981; }
  .address-bar {
    flex: 1;
    max-width: 600px;
    height: 30px;
    background: rgba(255,255,255,0.06);
    border-radius: 8px;
    display: flex;
    align-items: center;
    padding: 0 14px;
    font-size: 12px;
    color: rgba(255,255,255,0.7);
    gap: 8px;
  }
  .window-body {
    flex: 1;
    display: flex;
    overflow: hidden;
  }
  .side-nav {
    width: 240px;
    background: #071F13;
    border-right: 1px solid rgba(255,255,255,0.06);
    padding: 24px 16px;
    display: flex;
    flex-direction: column;
    gap: 8px;
  }
  .nav-item {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 12px 14px;
    border-radius: 10px;
    font-size: 13.5px;
    font-weight: 600;
    color: rgba(255,255,255,0.7);
  }
  .nav-item.active {
    background: #14532D;
    color: #FFFFFF;
    font-weight: 800;
  }
  .content-view {
    flex: 1;
    padding: 28px 36px;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    gap: 20px;
  }
</style>
</head>
<body>
  <div class="bg-glow"></div>
  <div class="grid-pattern"></div>

  <div class="top-bar">
    <div class="brand-group">
      <img src="${logoBase64}" class="brand-logo" alt="Logo" />
      <div class="brand-text">
        <h1>Green Africa <span>Farm</span></h1>
        <p>100% Organic • Ethiopian Highlands</p>
      </div>
    </div>
    <div class="title-area">
      <div class="feature-tag">${badge}</div>
      <div class="feature-headline">${title}</div>
      <div class="feature-sub">${subtitle}</div>
    </div>
    <div class="meta-pills">
      <div class="pill">🌿 100% Certified</div>
      <div class="pill">🚚 24h Delivery</div>
      <div class="pill">⭐ 10+ Years</div>
    </div>
  </div>

  <div class="desktop-window">
    <div class="window-top">
      <div class="window-dots">
        <div class="dot dot-red"></div>
        <div class="dot dot-yellow"></div>
        <div class="dot dot-green"></div>
      </div>
      <div class="address-bar">
        🔒 https://greenafricafarm.com/portal • Official Ethiopian Organic Agri-Hub
      </div>
    </div>
    <div class="window-body">
      <div class="side-nav">
        <div class="nav-item active">🌾 Fresh Harvest</div>
        <div class="nav-item">🌱 Bio-Fertilizers</div>
        <div class="nav-item">🛡️ Plant Defense</div>
        <div class="nav-item">🌰 Heritage Seeds</div>
        <div class="nav-item">💬 Farmer Messages</div>
        <div class="nav-item">📦 My 24h Orders</div>
      </div>
      <div class="content-view">
        ${mainContent}
      </div>
    </div>
  </div>
</body>
</html>`;
}

// Desktop 1: Marketplace & Highland Harvest
const desktop1Content = `
  <div style="background: linear-gradient(135deg, #166534, #22C55E); border-radius: 16px; padding: 24px 32px; display: flex; justify-content: space-between; align-items: center;">
    <div>
      <div style="font-size: 12px; font-weight: 800; text-transform: uppercase; letter-spacing: 1.5px; opacity: 0.9;">Ancestral Wisdom Meets Modern Farming</div>
      <div style="font-size: 26px; font-weight: 900; margin-top: 4px;">Seed to Soul: Highland Organic Bounty</div>
      <div style="font-size: 14px; opacity: 0.9; margin-top: 6px;">Chemical-free produce grown in fertile volcanic soils • Delivered to your doorstep in 24 hours.</div>
    </div>
    <div style="background: #04140B; padding: 12px 24px; border-radius: 12px; font-weight: 800; font-size: 14px; color: #4ADE80; border: 1px solid #22C55E;">
      45+ Partner Farms Active
    </div>
  </div>

  <div style="display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; flex: 1;">
    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 14px; padding: 20px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 38px; margin-bottom: 10px;">🥬</div>
        <div style="font-size: 16px; font-weight: 800;">Highland Spinach (1kg)</div>
        <div style="font-size: 12px; color: #4ADE80; margin-top: 4px;">Harvested at Dawn • Bishoftu</div>
      </div>
      <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 16px; border-top: 1px solid rgba(255,255,255,0.08); padding-top: 12px;">
        <span style="font-size: 18px; font-weight: 900; color: #FFFFFF;">120 ETB</span>
        <span style="background: #14532D; color: #4ADE80; font-size: 11px; font-weight: 800; padding: 4px 10px; border-radius: 6px;">24h Delivery</span>
      </div>
    </div>

    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 14px; padding: 20px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 38px; margin-bottom: 10px;">🌾</div>
        <div style="font-size: 16px; font-weight: 800;">Organic Heirloom Teff (25kg)</div>
        <div style="font-size: 12px; color: #4ADE80; margin-top: 4px;">Highland Volcanic Soil • Debre Zeit</div>
      </div>
      <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 16px; border-top: 1px solid rgba(255,255,255,0.08); padding-top: 12px;">
        <span style="font-size: 18px; font-weight: 900; color: #FFFFFF;">4,800 ETB</span>
        <span style="background: #14532D; color: #4ADE80; font-size: 11px; font-weight: 800; padding: 4px 10px; border-radius: 6px;">Certified Pure</span>
      </div>
    </div>

    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 14px; padding: 20px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 38px; margin-bottom: 10px;">🌱</div>
        <div style="font-size: 16px; font-weight: 800;">Bio-Humus Vermicompost (50kg)</div>
        <div style="font-size: 12px; color: #4ADE80; margin-top: 4px;">Soil Enrichment • MoA Approved</div>
      </div>
      <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 16px; border-top: 1px solid rgba(255,255,255,0.08); padding-top: 12px;">
        <span style="font-size: 18px; font-weight: 900; color: #FFFFFF;">950 ETB</span>
        <span style="background: #14532D; color: #4ADE80; font-size: 11px; font-weight: 800; padding: 4px 10px; border-radius: 6px;">In Stock</span>
      </div>
    </div>

    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 14px; padding: 20px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 38px; margin-bottom: 10px;">🛡️</div>
        <div style="font-size: 16px; font-weight: 800;">Botanical Bio-Defense (5L)</div>
        <div style="font-size: 12px; color: #4ADE80; margin-top: 4px;">Natural Pest Control • Pollinator Safe</div>
      </div>
      <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 16px; border-top: 1px solid rgba(255,255,255,0.08); padding-top: 12px;">
        <span style="font-size: 18px; font-weight: 900; color: #FFFFFF;">1,450 ETB</span>
        <span style="background: #14532D; color: #4ADE80; font-size: 11px; font-weight: 800; padding: 4px 10px; border-radius: 6px;">Eco Friendly</span>
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getDesktopTemplate({
    badge: '🌾 BROWSE HARVEST',
    title: 'Farm-to-Table Marketplace',
    subtitle: '100% organic produce directly from Ethiopian highland farms to your doorstep in 24 hours',
    mainContent: desktop1Content
  }),
  path.join(DESKTOP_DIR, 'desktop_1_marketplace.png'),
  1920,
  1080
);

// Desktop 2: Agricultural Categories
const desktop2Content = `
  <div style="display: flex; justify-content: space-between; align-items: center;">
    <div>
      <div style="font-size: 24px; font-weight: 900;">Curated Agricultural Categories</div>
      <div style="font-size: 14px; color: rgba(255,255,255,0.7); margin-top: 4px;">Everything you need for sustainable highland farming and healthy living</div>
    </div>
    <div style="display: flex; gap: 10px;">
      <span style="background: rgba(255,255,255,0.08); padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 700;">Filter by Region</span>
      <span style="background: #14532D; color: #4ADE80; padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 800;">View All 8 Categories</span>
    </div>
  </div>

  <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; flex: 1;">
    <div style="background: #0D2C1B; border: 1.5px solid #1A5433; border-radius: 16px; padding: 24px; display: flex; gap: 18px;">
      <div style="font-size: 42px;">🥬</div>
      <div>
        <div style="font-size: 18px; font-weight: 800;">Fresh Highland Produce</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 6px;">Daily harvested leafy greens, root vegetables, highland potatoes, carrots, and sweet fruits.</div>
        <div style="font-size: 12px; color: #4ADE80; font-weight: 700; margin-top: 10px;">48 Verified Listings • 24h Dispatch</div>
      </div>
    </div>

    <div style="background: #0D2C1B; border: 1.5px solid #1A5433; border-radius: 16px; padding: 24px; display: flex; gap: 18px;">
      <div style="font-size: 42px;">🌱</div>
      <div>
        <div style="font-size: 18px; font-weight: 800;">Bio-Fertilizers & Nutrients</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 6px;">Vermicompost, organic manure, foliar bio-sprays, and natural volcanic minerals.</div>
        <div style="font-size: 12px; color: #4ADE80; font-weight: 700; margin-top: 10px;">22 Verified Listings • MoA Certified</div>
      </div>
    </div>

    <div style="background: #0D2C1B; border: 1.5px solid #1A5433; border-radius: 16px; padding: 24px; display: flex; gap: 18px;">
      <div style="font-size: 42px;">🛡️</div>
      <div>
        <div style="font-size: 18px; font-weight: 800;">Biological Crop Defense</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 6px;">Neem-based extracts, microbial biocides, and certified non-toxic organic pest repellents.</div>
        <div style="font-size: 12px; color: #4ADE80; font-weight: 700; margin-top: 10px;">16 Verified Listings • Pollinator Safe</div>
      </div>
    </div>

    <div style="background: #0D2C1B; border: 1.5px solid #1A5433; border-radius: 16px; padding: 24px; display: flex; gap: 18px;">
      <div style="font-size: 42px;">🌰</div>
      <div>
        <div style="font-size: 18px; font-weight: 800;">Heritage Seeds & Grains</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 6px;">Indigenous teff, highland barley, organic wheat, and drought-resistant heritage legumes.</div>
        <div style="font-size: 12px; color: #4ADE80; font-weight: 700; margin-top: 10px;">35 Verified Listings • High Germination</div>
      </div>
    </div>

    <div style="background: #0D2C1B; border: 1.5px solid #1A5433; border-radius: 16px; padding: 24px; display: flex; gap: 18px;">
      <div style="font-size: 42px;">💧</div>
      <div>
        <div style="font-size: 18px; font-weight: 800;">Eco Irrigation & Water</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 6px;">Gravity drip irrigation kits, solar water pumps, and water conservation accessories.</div>
        <div style="font-size: 12px; color: #4ADE80; font-weight: 700; margin-top: 10px;">12 Verified Listings • Water Efficient</div>
      </div>
    </div>

    <div style="background: #0D2C1B; border: 1.5px solid #1A5433; border-radius: 16px; padding: 24px; display: flex; gap: 18px;">
      <div style="font-size: 42px;">🚜</div>
      <div>
        <div style="font-size: 18px; font-weight: 800;">Sustainable Tools & Gear</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 6px;">Manual backpack sprayers, ergonomic harvesting tools, and protective farm clothing.</div>
        <div style="font-size: 12px; color: #4ADE80; font-weight: 700; margin-top: 10px;">18 Verified Listings • Heavy Duty</div>
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getDesktopTemplate({
    badge: '📦 FULL CATALOG',
    title: 'Complete Agricultural Ecosystem',
    subtitle: 'From organic table produce to bio-fertilizers and heritage seed propagation',
    mainContent: desktop2Content
  }),
  path.join(DESKTOP_DIR, 'desktop_2_categories.png'),
  1920,
  1080
);

// Desktop 3: Farmer & Merchant Chat
const desktop3Content = `
  <div style="display: flex; gap: 24px; flex: 1; overflow: hidden;">
    <!-- Chat List -->
    <div style="width: 320px; background: rgba(0,0,0,0.25); border: 1px solid rgba(255,255,255,0.08); border-radius: 14px; padding: 14px; display: flex; flex-direction: column; gap: 10px;">
      <div style="font-size: 15px; font-weight: 800; padding: 0 6px;">Direct Farmer Threads</div>
      <div style="background: #14532D; border: 1px solid #22C55E; border-radius: 10px; padding: 12px;">
        <div style="font-weight: 800; font-size: 13px;">Bishoftu Organic Farmers Coop</div>
        <div style="font-size: 11px; color: #4ADE80; margin-top: 2px;">✓ Verified Partner Farm #12</div>
        <div style="font-size: 11.5px; opacity: 0.8; margin-top: 4px;">"Fresh batch harvested at dawn!"</div>
      </div>
      <div style="background: rgba(255,255,255,0.04); border-radius: 10px; padding: 12px;">
        <div style="font-weight: 800; font-size: 13px;">Debre Zeit Heritage Seed Hub</div>
        <div style="font-size: 11px; color: #4ADE80; margin-top: 2px;">✓ Verified Merchant</div>
        <div style="font-size: 11.5px; opacity: 0.8; margin-top: 4px;">"Teff bags inspected and ready for transit."</div>
      </div>
      <div style="background: rgba(255,255,255,0.04); border-radius: 10px; padding: 12px;">
        <div style="font-weight: 800; font-size: 13px;">Wondo Genet Bio-Extracts</div>
        <div style="font-size: 11px; color: #4ADE80; margin-top: 2px;">✓ Verified Merchant</div>
        <div style="font-size: 11.5px; opacity: 0.8; margin-top: 4px;">"Invoice and COA attached for 50L order."</div>
      </div>
    </div>

    <!-- Active Conversation -->
    <div style="flex: 1; background: rgba(0,0,0,0.2); border: 1px solid rgba(255,255,255,0.08); border-radius: 14px; padding: 24px; display: flex; flex-direction: column; justify-content: space-between;">
      <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid rgba(255,255,255,0.1); padding-bottom: 14px;">
        <div>
          <div style="font-size: 18px; font-weight: 900;">Bishoftu Organic Farmers Cooperative</div>
          <div style="font-size: 12px; color: #4ADE80;">Active now • Ethiopian Highland Volcanic Basin</div>
        </div>
        <div style="background: #14532D; color: #4ADE80; font-size: 12px; font-weight: 800; padding: 6px 14px; border-radius: 8px;">
          MoA Certificate #ET-BIO-2026
        </div>
      </div>

      <div style="display: flex; flex-direction: column; gap: 14px; margin: 20px 0;">
        <div style="background: rgba(255,255,255,0.08); border-radius: 12px 12px 12px 2px; padding: 14px 18px; max-width: 550px; font-size: 13.5px; line-height: 1.45;">
          Hello! Can you confirm if the 50kg Bio-Humus Vermicompost batch is cured and ready for delivery to our Addis Ababa distribution depot?
        </div>
        <div style="background: #15803D; border-radius: 12px 12px 2px 12px; padding: 14px 18px; max-width: 550px; align-self: flex-end; font-size: 13.5px; line-height: 1.45;">
          Yes, absolutely! The vermicompost was cured for 90 days with zero chemical stimulants. Tested at 68% organic matter. Our regional delivery van dispatches it in tomorrow morning's 24-hour cycle.
        </div>
        <div style="background: rgba(255,255,255,0.08); border-radius: 12px 12px 12px 2px; padding: 14px 18px; max-width: 550px; font-size: 13.5px; line-height: 1.45;">
          Wonderful! We just placed the order with in-app digital escrow. Please share live dispatch tracking once loaded.
        </div>
      </div>

      <div style="background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.12); border-radius: 12px; padding: 14px 18px; display: flex; align-items: center; justify-content: space-between;">
        <span style="opacity: 0.6; font-size: 13px;">Type a message to Bishoftu Farmers Cooperative...</span>
        <button style="background: #22C55E; color: #04140B; font-weight: 800; border: none; padding: 8px 20px; border-radius: 8px; font-size: 13px; cursor: pointer;">Send Message</button>
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getDesktopTemplate({
    badge: '💬 1-ON-1 COMMUNICATION',
    title: 'Direct Farmer & Merchant Collaboration',
    subtitle: 'Transparent negotiations, batch harvest confirmations, and delivery coordination',
    mainContent: desktop3Content
  }),
  path.join(DESKTOP_DIR, 'desktop_3_farmer_chat.png'),
  1920,
  1080
);

// Desktop 4: Seed to Soul & Traceability
const desktop4Content = `
  <div style="background: #092C1A; border: 1.5px solid #1C5A37; border-radius: 16px; padding: 24px 32px;">
    <div style="font-size: 13px; font-weight: 800; color: #4ADE80; text-transform: uppercase; letter-spacing: 1.5px;">Traceability Architecture</div>
    <div style="font-size: 24px; font-weight: 900; margin-top: 4px;">Seed to Soul: 4-Stage Transparent Harvest Cycle</div>
  </div>

  <div style="display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; flex: 1;">
    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 16px; padding: 24px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">STAGE 01</div>
        <div style="font-size: 20px; font-weight: 900; margin-top: 4px;">Soil Assessment & Mindful Sowing</div>
        <div style="font-size: 13px; opacity: 0.8; margin-top: 10px; line-height: 1.45;">
          Every plot undergoes mineral profiling. Heritage seeds are hand-selected to preserve biodiversity without GMOs.
        </div>
      </div>
      <div style="background: #14532D; padding: 8px 12px; border-radius: 8px; font-size: 11px; font-weight: 700; color: #4ADE80; text-align: center;">
        Volcanic Soil Verified
      </div>
    </div>

    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 16px; padding: 24px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">STAGE 02</div>
        <div style="font-size: 20px; font-weight: 900; margin-top: 4px;">Natural Growth & Bio-Nutrition</div>
        <div style="font-size: 13px; opacity: 0.8; margin-top: 10px; line-height: 1.45;">
          Enriched with vermicompost, mountain rain, and biological defense. Strictly zero synthetic chemicals or pesticides.
        </div>
      </div>
      <div style="background: #14532D; padding: 8px 12px; border-radius: 8px; font-size: 11px; font-weight: 700; color: #4ADE80; text-align: center;">
        100% Chemical-Free
      </div>
    </div>

    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 16px; padding: 24px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">STAGE 03</div>
        <div style="font-size: 20px; font-weight: 900; margin-top: 4px;">Dawn Hand-Harvest</div>
        <div style="font-size: 13px; opacity: 0.8; margin-top: 10px; line-height: 1.45;">
          Hand-picked at peak nutritional vitality every dawn. Graded for premium quality, natural freshness, and flavor.
        </div>
      </div>
      <div style="background: #14532D; padding: 8px 12px; border-radius: 8px; font-size: 11px; font-weight: 700; color: #4ADE80; text-align: center;">
        Peak Freshness Lock
      </div>
    </div>

    <div style="background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 16px; padding: 24px; display: flex; flex-direction: column; justify-content: space-between;">
      <div>
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">STAGE 04</div>
        <div style="font-size: 20px; font-weight: 900; margin-top: 4px;">24h Farm-to-Table Supply</div>
        <div style="font-size: 13px; opacity: 0.8; margin-top: 10px; line-height: 1.45;">
          Direct rapid dispatch through our regional logistics network, reaching kitchens and restaurants in under 24 hours.
        </div>
      </div>
      <div style="background: #14532D; padding: 8px 12px; border-radius: 8px; font-size: 11px; font-weight: 700; color: #4ADE80; text-align: center;">
        24h Delivery Guarantee
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getDesktopTemplate({
    badge: '🌱 SUSTAINABILITY',
    title: 'Seed to Soul Transparency',
    subtitle: 'Track origin, volcanic soil terroir, and harvest dates directly inside the portal',
    mainContent: desktop4Content
  }),
  path.join(DESKTOP_DIR, 'desktop_4_seed_to_soul.png'),
  1920,
  1080
);

// ─────────────────────────────────────────────────────────────
// 3. ANDROID XR SCREENSHOTS (1920 x 1080, 16:9 Landscape)
// Spatial, holographic, futuristic agricultural interface
// ─────────────────────────────────────────────────────────────

function getXrTemplate({ badge, title, subtitle, xrSceneContent }) {
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    width: 1920px;
    height: 1080px;
    overflow: hidden;
    background: #020C06;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
    color: #FFFFFF;
    position: relative;
    display: flex;
    flex-direction: column;
    padding: 40px 60px;
  }
  /* Spatial atmospheric depth */
  .spatial-bg {
    position: absolute;
    inset: 0;
    background: radial-gradient(circle at 50% 40%, #062816 0%, #021208 50%, #000603 100%);
    z-index: 1;
  }
  .grid-floor {
    position: absolute;
    bottom: -150px;
    left: -10%;
    right: -10%;
    height: 600px;
    background-image: 
      linear-gradient(to right, rgba(34,197,94,0.12) 1px, transparent 1px),
      linear-gradient(to top, rgba(34,197,94,0.12) 1px, transparent 1px);
    background-size: 60px 60px;
    transform: perspective(600px) rotateX(65deg);
    opacity: 0.35;
    z-index: 1;
  }
  .orb-glow {
    position: absolute;
    width: 600px;
    height: 600px;
    background: radial-gradient(circle, rgba(34,197,94,0.2) 0%, transparent 70%);
    filter: blur(80px);
    z-index: 1;
  }

  /* HUD Header */
  .hud-header {
    position: relative;
    z-index: 3;
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: rgba(9, 38, 22, 0.65);
    border: 1px solid rgba(74, 222, 128, 0.3);
    border-radius: 20px;
    padding: 16px 28px;
    backdrop-filter: blur(20px);
    box-shadow: 0 10px 40px rgba(0,0,0,0.5);
    margin-bottom: 28px;
  }
  .hud-brand {
    display: flex;
    align-items: center;
    gap: 16px;
  }
  .hud-logo {
    width: 52px;
    height: 52px;
    border-radius: 14px;
    box-shadow: 0 0 20px rgba(34,197,94,0.5);
  }
  .hud-brand-title {
    font-size: 22px;
    font-weight: 900;
  }
  .hud-brand-title span { color: #22C55E; }
  .xr-mode-tag {
    font-size: 11px;
    background: rgba(34,197,94,0.2);
    border: 1px solid #22C55E;
    color: #4ADE80;
    padding: 4px 10px;
    border-radius: 12px;
    font-weight: 800;
    letter-spacing: 1px;
    text-transform: uppercase;
  }
  .hud-center {
    text-align: center;
  }
  .hud-center h2 {
    font-size: 26px;
    font-weight: 900;
    letter-spacing: -0.5px;
  }
  .hud-center p {
    font-size: 13.5px;
    color: #4ADE80;
    font-weight: 600;
  }
  .hud-status {
    display: flex;
    align-items: center;
    gap: 16px;
    font-size: 12px;
    color: rgba(255,255,255,0.7);
  }
  .status-dot {
    width: 10px;
    height: 10px;
    background: #22C55E;
    border-radius: 50%;
    box-shadow: 0 0 10px #22C55E;
  }

  /* Spatial Stage */
  .spatial-stage {
    position: relative;
    z-index: 2;
    flex: 1;
    display: flex;
    align-items: center;
    justify-content: center;
  }
</style>
</head>
<body>
  <div class="spatial-bg"></div>
  <div class="grid-floor"></div>
  <div class="orb-glow" style="top: -100px; left: 20%;"></div>
  <div class="orb-glow" style="bottom: -100px; right: 20%;"></div>

  <div class="hud-header">
    <div class="hud-brand">
      <img src="${logoBase64}" class="hud-logo" alt="Logo" />
      <div>
        <div class="hud-brand-title">Green Africa <span>Farm</span></div>
        <div style="font-size: 11px; color: rgba(255,255,255,0.6);">Spatial Android XR Engine</div>
      </div>
      <div class="xr-mode-tag">XR IMMERSIVE</div>
    </div>
    <div class="hud-center">
      <h2>${title}</h2>
      <p>${subtitle}</p>
    </div>
    <div class="hud-status">
      <div class="status-dot"></div>
      <span>Highland Spatial Link Active</span>
      <span style="background: rgba(255,255,255,0.1); padding: 6px 12px; border-radius: 8px; font-weight: 700;">6DOF Tracking</span>
    </div>
  </div>

  <div class="spatial-stage">
    ${xrSceneContent}
  </div>
</body>
</html>`;
}

// XR 1: Spatial 3D Produce Inspection
const xr1Content = `
  <div style="display: flex; gap: 32px; width: 100%; max-width: 1680px; align-items: center; justify-content: center;">
    <!-- Left Hologram Card -->
    <div style="width: 480px; background: rgba(9, 38, 22, 0.7); border: 2px solid #22C55E; border-radius: 24px; padding: 32px; backdrop-filter: blur(24px); box-shadow: 0 20px 60px rgba(0,0,0,0.6), 0 0 30px rgba(34,197,94,0.25); transform: perspective(800px) rotateY(8deg);">
      <div style="display: flex; justify-content: space-between; align-items: center;">
        <span style="font-size: 12px; font-weight: 800; color: #4ADE80; letter-spacing: 1px;">3D CROP TELEMETRY</span>
        <span style="background: #14532D; color: #4ADE80; font-size: 11px; font-weight: 800; padding: 4px 10px; border-radius: 6px;">MoA Organic</span>
      </div>
      <div style="font-size: 56px; text-align: center; margin: 24px 0 12px 0;">🥬</div>
      <div style="font-size: 24px; font-weight: 900; text-align: center;">Highland Swiss Chard</div>
      <div style="font-size: 13.5px; color: #4ADE80; text-align: center; margin-top: 4px;">Harvest Window: 05:30 AM Tomorrow</div>
      <div style="margin-top: 20px; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 16px; display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Soil Origin</div>
          <div style="font-size: 14px; font-weight: 800;">Volcanic Basalt</div>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Chemical Residue</div>
          <div style="font-size: 14px; font-weight: 800; color: #4ADE80;">0.00% (Clean)</div>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Transit Time</div>
          <div style="font-size: 14px; font-weight: 800;">&lt; 24 Hours</div>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Price / Unit</div>
          <div style="font-size: 14px; font-weight: 800;">140 ETB / kg</div>
        </div>
      </div>
    </div>

    <!-- Center Spatial Hub -->
    <div style="width: 580px; background: rgba(5, 26, 15, 0.85); border: 2px solid #10B981; border-radius: 28px; padding: 36px; backdrop-filter: blur(28px); box-shadow: 0 30px 80px rgba(0,0,0,0.8), 0 0 50px rgba(16,185,129,0.3); text-align: center;">
      <div style="font-size: 14px; font-weight: 900; color: #4ADE80; text-transform: uppercase; letter-spacing: 2px;">SPATIAL MARKETPLACE</div>
      <div style="font-size: 32px; font-weight: 900; margin-top: 8px; line-height: 1.2;">Interactive Organic Crop Examination</div>
      <div style="font-size: 15px; color: rgba(255,255,255,0.8); margin-top: 10px; line-height: 1.5;">
        Rotate, scale, and analyze farm-gate vitality before ordering. Connect with registered agro-dealers across Ethiopia in mixed reality.
      </div>
      <div style="display: flex; justify-content: center; gap: 14px; margin-top: 24px;">
        <div style="background: #14532D; border: 1px solid #22C55E; padding: 12px 24px; border-radius: 14px; font-weight: 800; font-size: 14px; color: #FFFFFF;">
          🤏 Pinch to Inspect
        </div>
        <div style="background: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.15); padding: 12px 24px; border-radius: 14px; font-weight: 800; font-size: 14px; color: #4ADE80;">
          🎙️ Voice Search
        </div>
      </div>
    </div>

    <!-- Right Hologram Card -->
    <div style="width: 480px; background: rgba(9, 38, 22, 0.7); border: 2px solid #22C55E; border-radius: 24px; padding: 32px; backdrop-filter: blur(24px); box-shadow: 0 20px 60px rgba(0,0,0,0.6), 0 0 30px rgba(34,197,94,0.25); transform: perspective(800px) rotateY(-8deg);">
      <div style="display: flex; justify-content: space-between; align-items: center;">
        <span style="font-size: 12px; font-weight: 800; color: #4ADE80; letter-spacing: 1px;">BIO-FERTILIZER PROFILE</span>
        <span style="background: #14532D; color: #4ADE80; font-size: 11px; font-weight: 800; padding: 4px 10px; border-radius: 6px;">Vermicompost</span>
      </div>
      <div style="font-size: 56px; text-align: center; margin: 24px 0 12px 0;">🌱</div>
      <div style="font-size: 24px; font-weight: 900; text-align: center;">Bio-Humus Vermicompost</div>
      <div style="font-size: 13.5px; color: #4ADE80; text-align: center; margin-top: 4px;">90-Day Microbial Enrichment</div>
      <div style="margin-top: 20px; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 16px; display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Batch Curing</div>
          <div style="font-size: 14px; font-weight: 800;">100% Mature</div>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Bag Weight</div>
          <div style="font-size: 14px; font-weight: 800;">50 Kilograms</div>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Verified Stock</div>
          <div style="font-size: 14px; font-weight: 800; color: #4ADE80;">140 Bags</div>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 10px 14px; border-radius: 10px;">
          <div style="font-size: 10.5px; opacity: 0.6;">Direct Price</div>
          <div style="font-size: 14px; font-weight: 800;">950 ETB</div>
        </div>
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getXrTemplate({
    badge: '🕶️ SPATIAL HUD',
    title: '3D Spatial Produce & Input Inspection',
    subtitle: 'Examine volcanic highland harvest telemetry and bio-nutrient specifications in full mixed reality',
    xrSceneContent: xr1Content
  }),
  path.join(XR_DIR, 'xr_1_spatial_market.png'),
  1920,
  1080
);

// XR 2: Virtual Highland Farm Tour
const xr2Content = `
  <div style="width: 100%; max-width: 1600px; display: flex; flex-direction: column; gap: 24px;">
    <div style="background: rgba(9, 38, 22, 0.85); border: 2px solid #22C55E; border-radius: 24px; padding: 28px 36px; backdrop-filter: blur(24px); display: flex; justify-content: space-between; align-items: center;">
      <div>
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80; letter-spacing: 1.5px; text-transform: uppercase;">PANORAMIC ENVIRONMENT</div>
        <div style="font-size: 26px; font-weight: 900; margin-top: 4px;">Virtual Highland Partner Farm Tour</div>
        <div style="font-size: 14px; color: rgba(255,255,255,0.8); margin-top: 4px;">Step directly onto the Bishoftu Volcanic Plateau • 45+ Verified Partner Farms</div>
      </div>
      <div style="display: flex; gap: 12px;">
        <div style="background: #14532D; padding: 10px 20px; border-radius: 12px; font-weight: 800; font-size: 13px; color: #4ADE80; border: 1px solid #22C55E;">
          Altitude: 1,920m
        </div>
        <div style="background: rgba(255,255,255,0.08); padding: 10px 20px; border-radius: 12px; font-weight: 800; font-size: 13px; color: #FFFFFF;">
          Rainfall: Pure Mountain
        </div>
      </div>
    </div>

    <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px;">
      <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.3); border-radius: 20px; padding: 28px; backdrop-filter: blur(20px);">
        <div style="font-size: 40px; margin-bottom: 12px;">🌋</div>
        <div style="font-size: 18px; font-weight: 900;">Volcanic Mineral Soils</div>
        <div style="font-size: 13.5px; color: rgba(255,255,255,0.8); margin-top: 8px; line-height: 1.5;">
          Rich in potassium, magnesium, and essential biological trace elements that naturally maximize crop nutrition without synthetic additions.
        </div>
        <div style="margin-top: 16px; font-size: 12px; color: #4ADE80; font-weight: 800;">✓ Natural Fertility Index: 98%</div>
      </div>

      <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.3); border-radius: 20px; padding: 28px; backdrop-filter: blur(20px);">
        <div style="font-size: 40px; margin-bottom: 12px;">☀️</div>
        <div style="font-size: 18px; font-weight: 900;">Equatorial High-Sun Cycles</div>
        <div style="font-size: 13.5px; color: rgba(255,255,255,0.8); margin-top: 8px; line-height: 1.5;">
          Abundant African sunshine fosters elevated chlorophyll density, resulting in crisper greens, richer aromas, and longer shelf life.
        </div>
        <div style="margin-top: 16px; font-size: 12px; color: #4ADE80; font-weight: 800;">✓ 12h Pure Daily Luminescence</div>
      </div>

      <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.3); border-radius: 20px; padding: 28px; backdrop-filter: blur(20px);">
        <div style="font-size: 40px; margin-bottom: 12px;">🤝</div>
        <div style="font-size: 18px; font-weight: 900;">Fair Farmer Stewardship</div>
        <div style="font-size: 13.5px; color: rgba(255,255,255,0.8); margin-top: 8px; line-height: 1.5;">
          We work shoulder-to-shoulder with 45+ local farming communities, ensuring fair compensation and ancestral soil restoration practices.
        </div>
        <div style="margin-top: 16px; font-size: 12px; color: #4ADE80; font-weight: 800;">✓ 0% Middleman Exploitation</div>
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getXrTemplate({
    badge: '🌍 PANORAMIC TOURS',
    title: 'Highland Farm Terroir & Ecological Immersion',
    subtitle: 'Explore the volcanic soil chemistry, mountain climate, and sustainable practices in 360°',
    xrSceneContent: xr2Content
  }),
  path.join(XR_DIR, 'xr_2_virtual_farm.png'),
  1920,
  1080
);

// XR 3: Spatial Consultation with Agronomist & Farmers
const xr3Content = `
  <div style="width: 100%; max-width: 1560px; display: grid; grid-template-columns: 1.2fr 1fr; gap: 32px; align-items: center;">
    <div style="background: rgba(9, 38, 22, 0.85); border: 2px solid #22C55E; border-radius: 24px; padding: 36px; backdrop-filter: blur(24px); box-shadow: 0 20px 60px rgba(0,0,0,0.6);">
      <div style="display: flex; align-items: center; gap: 16px; margin-bottom: 20px;">
        <div style="width: 56px; height: 56px; border-radius: 16px; background: #14532D; border: 2px solid #4ADE80; display: flex; align-items: center; justify-content: center; font-size: 26px;">
          👨‍🌾
        </div>
        <div>
          <div style="font-size: 20px; font-weight: 900;">Agronomy Specialist Live Session</div>
          <div style="font-size: 13px; color: #4ADE80; font-weight: 700;">Ministry of Agriculture Certified • Green Africa Farm Network</div>
        </div>
      </div>
      <div style="background: rgba(0,0,0,0.3); border-radius: 16px; padding: 20px; display: flex; flex-direction: column; gap: 12px;">
        <div style="font-size: 14px; line-height: 1.5; color: rgba(255,255,255,0.9);">
          "For your highland garlic and onion plot, applying 200kg of aged bio-vermicompost prior to planting prevents root rots naturally. We also recommend companion marigold planting as biological defense."
        </div>
        <div style="display: flex; gap: 10px; margin-top: 8px;">
          <span style="background: #14532D; color: #4ADE80; font-size: 11px; font-weight: 800; padding: 6px 12px; border-radius: 8px;">Recommended Bio-Input: Vermicompost 50kg</span>
          <span style="background: rgba(255,255,255,0.1); font-size: 11px; font-weight: 700; padding: 6px 12px; border-radius: 8px;">Dosage: 4kg / sq meter</span>
        </div>
      </div>
      <div style="margin-top: 24px; display: flex; gap: 14px;">
        <button style="background: #22C55E; color: #04140B; font-weight: 900; font-size: 14px; border: none; padding: 12px 24px; border-radius: 12px; cursor: pointer;">
          One-Click Add Recommended Inputs
        </button>
        <button style="background: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.15); color: #FFFFFF; font-weight: 800; font-size: 14px; padding: 12px 24px; border-radius: 12px; cursor: pointer;">
          Audio Chat Active
        </button>
      </div>
    </div>

    <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.35); border-radius: 24px; padding: 32px; backdrop-filter: blur(20px);">
      <div style="font-size: 12px; font-weight: 800; color: #4ADE80; letter-spacing: 1.5px; text-transform: uppercase;">REAL-TIME CO-OP DIRECTORY</div>
      <div style="font-size: 22px; font-weight: 900; margin-top: 6px;">Connected Regional Hubs</div>
      <div style="display: flex; flex-direction: column; gap: 14px; margin-top: 20px;">
        <div style="background: rgba(255,255,255,0.05); padding: 14px 18px; border-radius: 14px; display: flex; justify-content: space-between; align-items: center;">
          <div>
            <div style="font-size: 14px; font-weight: 800;">Bishoftu Regional Depot</div>
            <div style="font-size: 11.5px; color: #4ADE80;">24h Cold-Chain Fleet Active</div>
          </div>
          <span style="font-size: 12px; background: #14532D; color: #4ADE80; padding: 4px 10px; border-radius: 6px; font-weight: 800;">Online</span>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 14px 18px; border-radius: 14px; display: flex; justify-content: space-between; align-items: center;">
          <div>
            <div style="font-size: 14px; font-weight: 800;">Debre Zeit Seed Propagation Center</div>
            <div style="font-size: 11.5px; color: #4ADE80;">Heirloom Varieties in Stock</div>
          </div>
          <span style="font-size: 12px; background: #14532D; color: #4ADE80; padding: 4px 10px; border-radius: 6px; font-weight: 800;">Online</span>
        </div>
        <div style="background: rgba(255,255,255,0.05); padding: 14px 18px; border-radius: 14px; display: flex; justify-content: space-between; align-items: center;">
          <div>
            <div style="font-size: 14px; font-weight: 800;">Addis Ababa Central Terminal</div>
            <div style="font-size: 11.5px; color: #4ADE80;">Doorstep Delivery Fleet</div>
          </div>
          <span style="font-size: 12px; background: #14532D; color: #4ADE80; padding: 4px 10px; border-radius: 6px; font-weight: 800;">Online</span>
        </div>
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getXrTemplate({
    badge: '🎙️ SPATIAL CONSULTATION',
    title: 'Agronomic Expert & Grower Spatial Hub',
    subtitle: 'Interact 1-on-1 with accredited agronomists, review diagnostic charts, and verify harvest batches',
    xrSceneContent: xr3Content
  }),
  path.join(XR_DIR, 'xr_3_spatial_consultation.png'),
  1920,
  1080
);

// XR 4: Supply Chain Telemetry
const xr4Content = `
  <div style="width: 100%; max-width: 1600px; display: flex; flex-direction: column; gap: 24px;">
    <div style="background: rgba(9, 38, 22, 0.85); border: 2px solid #22C55E; border-radius: 24px; padding: 28px 36px; backdrop-filter: blur(24px); display: flex; justify-content: space-between; align-items: center;">
      <div>
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80; letter-spacing: 1.5px; text-transform: uppercase;">24-HOUR SUPPLY CHAIN TELEMETRY</div>
        <div style="font-size: 26px; font-weight: 900; margin-top: 4px;">Highland Farm to Table Transit Radar</div>
        <div style="font-size: 14px; color: rgba(255,255,255,0.8); margin-top: 4px;">Real-time GPS tracking from volcanic plot harvest to doorstep drop-off</div>
      </div>
      <div style="background: #14532D; border: 1.5px solid #22C55E; padding: 12px 24px; border-radius: 14px; text-align: right;">
        <div style="font-size: 11px; opacity: 0.8; text-transform: uppercase;">Average Transit Window</div>
        <div style="font-size: 20px; font-weight: 900; color: #4ADE80;">14 Hours 45 Mins</div>
      </div>
    </div>

    <div style="display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px;">
      <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.3); border-radius: 20px; padding: 24px; backdrop-filter: blur(20px);">
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">05:30 AM</div>
        <div style="font-size: 18px; font-weight: 900; margin-top: 4px;">Highland Dawn Harvest</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 8px;">Hand-picked at peak moisture and mineral vitality.</div>
        <div style="font-size: 11px; background: rgba(34,197,94,0.15); color: #4ADE80; padding: 4px 8px; border-radius: 6px; display: inline-block; margin-top: 12px;">Stage 1: Completed</div>
      </div>

      <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.3); border-radius: 20px; padding: 24px; backdrop-filter: blur(20px);">
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">08:15 AM</div>
        <div style="font-size: 18px; font-weight: 900; margin-top: 4px;">Quality & Bio-Safety Sort</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 8px;">MoA organic purity inspection & barcode tagging.</div>
        <div style="font-size: 11px; background: rgba(34,197,94,0.15); color: #4ADE80; padding: 4px 8px; border-radius: 6px; display: inline-block; margin-top: 12px;">Stage 2: Completed</div>
      </div>

      <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.3); border-radius: 20px; padding: 24px; backdrop-filter: blur(20px);">
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">01:30 PM</div>
        <div style="font-size: 18px; font-weight: 900; margin-top: 4px;">Cold-Chain Regional Transit</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 8px;">Temperature controlled dispatch to urban hubs.</div>
        <div style="font-size: 11px; background: rgba(34,197,94,0.15); color: #4ADE80; padding: 4px 8px; border-radius: 6px; display: inline-block; margin-top: 12px;">Stage 3: In Transit</div>
      </div>

      <div style="background: rgba(6, 26, 15, 0.8); border: 1px solid rgba(74,222,128,0.3); border-radius: 20px; padding: 24px; backdrop-filter: blur(20px);">
        <div style="font-size: 12px; font-weight: 800; color: #4ADE80;">BY 05:00 PM</div>
        <div style="font-size: 18px; font-weight: 900; margin-top: 4px;">Doorstep Kitchen Delivery</div>
        <div style="font-size: 13px; color: rgba(255,255,255,0.7); margin-top: 8px;">Arrives fresh with live signature confirmation.</div>
        <div style="font-size: 11px; background: rgba(34,197,94,0.15); color: #4ADE80; padding: 4px 8px; border-radius: 6px; display: inline-block; margin-top: 12px;">Stage 4: Guaranteed</div>
      </div>
    </div>
  </div>
`;

renderHtmlToPng(
  getXrTemplate({
    badge: '🛰️ SUPPLY CHAIN RADAR',
    title: 'Highland Farm to Table 24-Hour Telemetry',
    subtitle: 'Transparent GPS milestones from sunrise harvest to kitchen delivery',
    xrSceneContent: xr4Content
  }),
  path.join(XR_DIR, 'xr_4_supply_chain_telemetry.png'),
  1920,
  1080
);

console.log('✓ All Tablet, Desktop, and Android XR assets generated successfully!');
