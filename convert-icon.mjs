/**
 * SVG → PNG icon converter
 * 将 icon.svg 转为 foreground.png 和 background.png
 */
import sharp from 'sharp';
import { readFileSync, writeFileSync } from 'fs';

async function main() {
  const svg = readFileSync('icon.svg');

  // 生成 foreground.png (1024x1024)
  await sharp(svg)
    .resize(1024, 1024)
    .png()
    .toFile('foreground.png');

  // 生成 background.png (纯深色底板 1024x1024)
  await sharp({
    create: {
      width: 1024,
      height: 1024,
      channels: 4,
      background: { r: 16, g: 19, b: 15, alpha: 1 }
    }
  })
    .png()
    .toFile('background.png');

  // 生成小尺寸图标 (512x512)
  await sharp(svg)
    .resize(512, 512)
    .png()
    .toFile('icon_512.png');

  // 生成启动图标 (288x288)
  await sharp(svg)
    .resize(288, 288)
    .png()
    .toFile('startIcon.png');

  console.log('✅ 图标生成完成！');
  console.log('   foreground.png (1024x1024)');
  console.log('   background.png (1024x1024)');
  console.log('   icon_512.png (512x512)');
  console.log('   startIcon.png (288x288)');
  console.log('\n复制到项目目录:');
  console.log('   foreground.png → AppScope/resources/base/media/ + entry/src/main/resources/base/media/');
  console.log('   background.png → AppScope/resources/base/media/ + entry/src/main/resources/base/media/');
  console.log('   startIcon.png  → entry/src/main/resources/base/media/startIcon.png');
}

main().catch(err => {
  console.error('❌ 图标生成失败:', err.message);
  process.exit(1);
});
