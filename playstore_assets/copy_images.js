const fs = require('fs');
const path = require('path');

const brainDir = 'C:\\Users\\For you\\.gemini\\antigravity-ide\\brain\\5f3717e1-419c-4455-a64c-440213235adc';
const destDir = 'c:\\Users\\For you\\OneDrive\\Desktop\\folders\\website\\NEXT_JS_PROJECTS\\Green_Africa_Farm\\playstore_assets\\prompt image 1';

if (!fs.existsSync(destDir)) {
  fs.mkdirSync(destDir, { recursive: true });
}

const mappings = [
  { src: 'feature_graphic_1790619283828.jpg', dest: '1_feature_graphic_1024x500.jpg' },
  { src: 'phone_screenshot_1_1790619371815.jpg', dest: '2_phone_screenshot_1.jpg' },
  { src: 'phone_screenshot_2_1790619650915.jpg', dest: '2_phone_screenshot_2.jpg' },
  { src: 'phone_screenshot_3_1790619797164.jpg', dest: '2_phone_screenshot_3.jpg' },
  { src: 'phone_screenshot_4_1790619944566.jpg', dest: '2_phone_screenshot_4.jpg' },
  { src: 'tablet_7inch_1_1790620146839.jpg', dest: '3_tablet_7inch_1.jpg' },
  { src: 'tablet_7inch_2_1790620317202.jpg', dest: '3_tablet_7inch_2.jpg' },
  { src: 'tablet_10inch_1_1790620517519.jpg', dest: '4_tablet_10inch_1.jpg' },
  { src: 'tablet_10inch_2_1790620792306.jpg', dest: '4_tablet_10inch_2.jpg' },
  { src: 'desktop_screenshot_1_1790621022256.jpg', dest: '5_desktop_screenshot_1.jpg' }
];

mappings.forEach(item => {
  const srcPath = path.join(brainDir, item.src);
  const destPath = path.join(destDir, item.dest);
  if (fs.existsSync(srcPath)) {
    fs.copyFileSync(srcPath, destPath);
    console.log(`Copied ${item.src} -> ${item.dest} (${fs.statSync(destPath).size} bytes)`);
  } else {
    console.warn(`Source not found: ${srcPath}`);
  }
});
