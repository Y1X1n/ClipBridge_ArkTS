/**
 * ClipBridge Icon Generator
 * 生成与 Windows 端协调一致的 App 图标
 * 
 * 用法: node generate-icon.mjs
 * 输出: foreground.png (1024x1024), background.png (1024x1024)
 */

import { createCanvas } from 'canvas';
import { writeFileSync } from 'fs';
import { join } from 'path';

const SIZE = 1024;

// ─── 配色（与 Windows 端协调）────────────────────────────
const BG     = '#10130F';  // 深黑底板
const ACID   = '#D7FF47';  // 酸绿主色
const PAPER  = '#E7E0CF';  // 纸白
const COPPER = '#D8894D';  // 铜色
const PANEL  = '#1C1F19';  // 面板色

// ─── 生成底板 ──────────────────────────────────────────
function makeBackground() {
  const c = createCanvas(SIZE, SIZE);
  const ctx = c.getContext('2d');

  // 圆角方形底板
  const r = SIZE * 0.22; // 圆角
  const margin = SIZE * 0.04;
  const w = SIZE - margin * 2;
  const h = SIZE - margin * 2;
  const x = margin;
  const y = margin;

  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.lineTo(x + w - r, y);
  ctx.arcTo(x + w, y, x + w, y + r, r);
  ctx.lineTo(x + w, y + h - r);
  ctx.arcTo(x + w, y + h, x + w - r, y + h, r);
  ctx.lineTo(x + r, y + h);
  ctx.arcTo(x, y + h, x, y + h - r, r);
  ctx.lineTo(x, y + r);
  ctx.arcTo(x, y, x + r, y, r);
  ctx.closePath();
  ctx.fillStyle = BG;
  ctx.fill();

  writeFileSync(join(process.cwd(), 'background.png'), c.toBuffer('image/png'));
  console.log('✅ background.png 生成完成');
}

// ─── 绘制剪贴板图标 ────────────────────────────────────
function drawClipboard(ctx, cx, cy, size) {
  ctx.save();
  ctx.translate(cx - size, cy - size * 0.35);

  const s = size * 0.48;
  const rd = s * 0.15;

  // 剪贴板主体
  ctx.beginPath();
  ctx.moveTo(0 + rd, 0);
  ctx.lineTo(0 + s - rd, 0);
  ctx.arcTo(0 + s, 0, 0 + s, rd, rd);
  ctx.lineTo(0 + s, s * 1.3 - rd);
  ctx.arcTo(0 + s, s * 1.3, s - rd, s * 1.3, rd);
  ctx.lineTo(0 + rd, s * 1.3);
  ctx.arcTo(0, s * 1.3, 0, s * 1.3 - rd, rd);
  ctx.lineTo(0, 0 + rd);
  ctx.arcTo(0, 0, 0 + rd, 0, rd);
  ctx.closePath();
  ctx.fillStyle = ACID;
  ctx.fill();

  // 剪贴板顶部夹子
  ctx.beginPath();
  ctx.moveTo(s * 0.2, 0);
  ctx.lineTo(s * 0.8, 0);
  ctx.lineTo(s * 0.85, -s * 0.18);
  ctx.arcTo(s * 0.5, -s * 0.28, s * 0.15, -s * 0.18, s * 0.18);
  ctx.closePath();
  ctx.fillStyle = COPPER;
  ctx.fill();

  // 剪贴板文字线条
  ctx.strokeStyle = BG;
  ctx.lineWidth = s * 0.06;
  ctx.lineCap = 'round';
  ctx.beginPath();
  ctx.moveTo(s * 0.2, s * 0.35);
  ctx.lineTo(s * 0.8, s * 0.35);
  ctx.stroke();
  ctx.beginPath();
  ctx.moveTo(s * 0.2, s * 0.58);
  ctx.lineTo(s * 0.65, s * 0.58);
  ctx.stroke();
  ctx.beginPath();
  ctx.moveTo(s * 0.2, s * 0.81);
  ctx.lineTo(s * 0.55, s * 0.81);
  ctx.stroke();
  ctx.beginPath();
  ctx.moveTo(s * 0.2, s * 1.04);
  ctx.lineTo(s * 0.7, s * 1.04);
  ctx.stroke();

  ctx.restore();
}

// ─── 绘制电脑图标 ──────────────────────────────────────
function drawDesktop(ctx, cx, cy, size) {
  ctx.save();
  ctx.translate(cx + size * 0.25, cy - size * 0.35);

  const s = size * 0.42;
  const rd = s * 0.12;

  // 屏幕边框
  ctx.beginPath();
  ctx.moveTo(0 + rd, 0);
  ctx.lineTo(0 + s - rd, 0);
  ctx.arcTo(0 + s, 0, 0 + s, rd, rd);
  ctx.lineTo(0 + s, s * 0.75 - rd);
  ctx.arcTo(0 + s, s * 0.75, s - rd, s * 0.75, rd);
  ctx.lineTo(0 + rd, s * 0.75);
  ctx.arcTo(0, s * 0.75, 0, s * 0.75 - rd, rd);
  ctx.closePath();
  ctx.fillStyle = ACID;
  ctx.fill();

  // 屏幕内发光
  ctx.beginPath();
  ctx.moveTo(0 + rd * 2, rd * 2);
  ctx.lineTo(0 + s - rd * 2, rd * 2);
  ctx.lineTo(0 + s - rd * 2, s * 0.75 - rd * 2);
  ctx.lineTo(0 + rd * 2, s * 0.75 - rd * 2);
  ctx.closePath();
  ctx.fillStyle = BG;
  ctx.fill();

  // 支架
  ctx.beginPath();
  ctx.moveTo(s * 0.35, s * 0.75);
  ctx.lineTo(s * 0.3, s * 0.95);
  ctx.lineTo(s * 0.7, s * 0.95);
  ctx.lineTo(s * 0.65, s * 0.75);
  ctx.closePath();
  ctx.fillStyle = COPPER;
  ctx.fill();

  // 底座
  ctx.beginPath();
  ctx.moveTo(s * 0.15, s * 0.95);
  ctx.lineTo(s * 0.85, s * 0.95);
  ctx.arcTo(s * 0.85, s * 1.05, s * 0.8, s * 1.05, rd * 0.6);
  ctx.lineTo(s * 0.2, s * 1.05);
  ctx.arcTo(s * 0.15, s * 1.05, s * 0.15, s * 0.95, rd * 0.6);
  ctx.closePath();
  ctx.fillStyle = COPPER;
  ctx.fill();

  ctx.restore();
}

// ─── 绘制桥接弧线 ──────────────────────────────────────
function drawBridge(ctx, cx, cy, size) {
  ctx.save();

  const arcR = size * 0.38;

  // 酸绿桥接弧线
  ctx.strokeStyle = ACID;
  ctx.lineWidth = size * 0.045;
  ctx.lineCap = 'round';
  ctx.beginPath();
  ctx.arc(cx, cy, arcR, Math.PI * 0.35, Math.PI * 0.65);
  ctx.stroke();

  // 外层铜色辅助弧线
  ctx.strokeStyle = COPPER;
  ctx.lineWidth = size * 0.02;
  ctx.setLineDash([size * 0.04, size * 0.03]);
  ctx.beginPath();
  ctx.arc(cx, cy, arcR * 1.15, Math.PI * 0.28, Math.PI * 0.72);
  ctx.stroke();
  ctx.setLineDash([]);

  // 中央节点
  ctx.beginPath();
  ctx.arc(cx, cy - arcR, size * 0.04, 0, Math.PI * 2);
  ctx.fillStyle = PAPER;
  ctx.fill();

  ctx.restore();
}

// ─── 生成前景 ──────────────────────────────────────────
function makeForeground() {
  const c = createCanvas(SIZE, SIZE);
  const ctx = c.getContext('2d');

  const cx = SIZE / 2;
  const cy = SIZE * 0.5;
  const unit = SIZE * 0.22;

  // 桥接弧线（背景层）
  drawBridge(ctx, cx, cy, SIZE);

  // 剪贴板
  drawClipboard(ctx, cx, cy, unit);

  // 电脑/桌面
  drawDesktop(ctx, cx, cy, unit);

  // 顶部品牌文字
  ctx.fillStyle = PAPER;
  ctx.font = 'bold ' + (SIZE * 0.09) + 'px "SF Pro Display", "Helvetica Neue", sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText('CLIP', cx, SIZE * 0.16);

  ctx.fillStyle = ACID;
  ctx.fillText('BRIDGE', cx, SIZE * 0.28);

  writeFileSync(join(process.cwd(), 'foreground.png'), c.toBuffer('image/png'));
  console.log('✅ foreground.png 生成完成');
}

// ─── 主流程 ────────────────────────────────────────────
console.log('🎨 ClipBridge Icon Generator');
console.log('  配色: 酸绿 #D7FF47 / 铜色 #D8894D / 深黑 #10130F\n');

makeBackground();
makeForeground();

console.log('\n📦 图标已生成在当前目录');
console.log('   将 background.png 和 foreground.png 复制到:');
console.log('   - AppScope/resources/base/media/');
console.log('   - entry/src/main/resources/base/media/');
