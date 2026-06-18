/**
 * 中英双语文案字典
 * 统一管理所有界面文案，支持 zh（中文）和 en（英文）
 */

export type Language = 'zh' | 'en';

export interface AppTextMap {
  booting: string;
  socketOpen: (address: string) => string;
  eyebrow: string;
  subtitle: string;
  statusAria: string;
  nodeStatus: string;
  pairAndroid: string;
  qrLabel: string;
  qrAlt: string;
  lanAddress: string;
  pairingCode: string;
  expires: string;
  preparing: string;
  relayRules: string;
  clipboardWatch: string;
  monitorClipboard: string;
  androidInbound: string;
  open: string;
  writeInbound: string;
  armed: string;
  win: string;
  lan: string;
  droid: string;
  transferLog: string;
  pollNow: string;
  emptyHistory: string;
  inboundFrom: string;
  outboundTo: string;
  languageToggle: string;
  scanHint: string;
  scanQr: string;
  connect: string;
  sendClipboard: string;
  copy: string;
  disconnected: string;
  connecting: string;
  connected: string;
  validating: string;
  linkValidated: string;
  connectionFailed: string;
  invalidQr: string;
  clipboardEmpty: string;
  sent: string;
  received: string;
  hostHint: string;
  portHint: string;
  manualHint: string;
  autoWriteToggle: string;
  autoMonitorToggle: string;
  expired: string;
  backgroundNotification: string;
  backgroundNotificationText: string;
  pcDownloadTitle: string;
  pcDownloadDesc: string;
  githubLinkLabel: string;
  githubLinkUrl: string;
}

const zh: AppTextMap = {
  booting: '正在启动局域网节点...',
  socketOpen: (address: string): string => {
    return '局域网通道已开启 · ' + address;
  },
  eyebrow: '本地链路 / 无云端',
  subtitle: '把 Windows 桌面和 HarmonyOS 设备变成一条私有剪贴板通道。',
  statusAria: '本地服务状态',
  nodeStatus: '节点状态',
  pairAndroid: '配对 Windows',
  qrLabel: '配对二维码',
  qrAlt: 'ClipBridge 配对二维码',
  lanAddress: '局域网地址',
  pairingCode: '配对码',
  expires: '有效期至',
  preparing: '正在准备配对信息...',
  relayRules: '同步规则',
  clipboardWatch: '剪贴板监控',
  monitorClipboard: '自动监控剪贴板',
  androidInbound: '接收通道',
  open: '开启',
  writeInbound: '收到内容写入剪贴板',
  armed: '已启用',
  win: '电脑',
  lan: '局域网',
  droid: '手机',
  transferLog: '传输记录',
  pollNow: '刷新',
  emptyHistory: '暂无传输记录。连接 Windows 后，发送一段文本到这端。',
  inboundFrom: '来自',
  outboundTo: '发送到',
  languageToggle: 'EN',
  scanHint: '扫描 Windows 端二维码，或手动输入下方地址。',
  scanQr: '扫描二维码',
  connect: '连接',
  sendClipboard: '发送当前剪贴板',
  copy: '复制',
  disconnected: '未连接',
  connecting: '正在连接...',
  connected: '已连接',
  validating: '校验链路...',
  linkValidated: '信息通路校验成功',
  connectionFailed: '连接失败',
  invalidQr: '无效的配对二维码',
  clipboardEmpty: '剪贴板为空',
  sent: '已发送',
  received: '已接收',
  hostHint: 'Windows IP 地址',
  portHint: '端口号',
  manualHint: '或手动输入 Windows 端地址：',
  autoWriteToggle: '自动写入系统剪贴板',
  autoMonitorToggle: '自动监控剪贴板',
  expired: '已过期',
  backgroundNotification: 'ClipBridge 正在运行',
  backgroundNotificationText: '剪贴板桥接服务运行中',
  pcDownloadTitle: 'Windows 桌面端',
  pcDownloadDesc: '前往 GitHub 下载 Windows 版 ClipBridge',
  githubLinkLabel: 'GitHub',
  githubLinkUrl: 'https://github.com/Y1X1n/ClipBridge/releases/download/v0.3.0/clipbridge.exe'
};

const en: AppTextMap = {
  booting: 'Booting LAN node...',
  socketOpen: (address: string): string => {
    return 'LAN socket open · ' + address;
  },
  eyebrow: 'Local link layer / no cloud',
  subtitle: 'A private clipboard relay for your Windows desk and HarmonyOS pocket.',
  statusAria: 'Local service status',
  nodeStatus: 'Node status',
  pairAndroid: 'Pair Windows',
  qrLabel: 'Pairing QR code',
  qrAlt: 'ClipBridge pairing QR code',
  lanAddress: 'LAN address',
  pairingCode: 'Pairing code',
  expires: 'Expires',
  preparing: 'Preparing pairing payload...',
  relayRules: 'Relay rules',
  clipboardWatch: 'Clipboard watch',
  monitorClipboard: 'Auto-monitor clipboard',
  androidInbound: 'Inbound lane',
  open: 'Open',
  writeInbound: 'Write inbound text',
  armed: 'Armed',
  win: 'WIN',
  lan: 'LAN',
  droid: 'HOS',
  transferLog: 'Transfer log',
  pollNow: 'Poll now',
  emptyHistory: 'No packets yet. Connect Windows, then send a text payload across the LAN.',
  inboundFrom: 'Inbound from',
  outboundTo: 'Outbound to',
  languageToggle: '中',
  scanHint: 'Scan with the Windows app, or enter this address manually.',
  scanQr: 'Scan QR',
  connect: 'Connect',
  sendClipboard: 'Send Clipboard',
  copy: 'Copy',
  disconnected: 'Disconnected',
  connecting: 'Connecting...',
  connected: 'Connected',
  validating: 'Validating link...',
  linkValidated: 'Link validated',
  connectionFailed: 'Connection failed',
  invalidQr: 'Invalid pairing QR code',
  clipboardEmpty: 'Clipboard is empty',
  sent: 'Sent',
  received: 'Received',
  hostHint: 'Windows IP address',
  portHint: 'Port',
  manualHint: 'Or enter Windows address manually:',
  autoWriteToggle: 'Auto-write to system clipboard',
  autoMonitorToggle: 'Auto-monitor clipboard',
  expired: 'Expired',
  backgroundNotification: 'ClipBridge is running',
  backgroundNotificationText: 'Clipboard bridge service active',
  pcDownloadTitle: 'Windows Desktop',
  pcDownloadDesc: 'Download ClipBridge for Windows on GitHub',
  githubLinkLabel: 'GitHub',
  githubLinkUrl: 'https://github.com/Y1X1n/ClipBridge/releases/download/v0.3.0/clipbridge.exe'
};

export class AppText {
  static zh: AppTextMap = zh;
  static en: AppTextMap = en;

  static get(language: Language): AppTextMap {
    return language === 'en' ? AppText.en : AppText.zh;
  }
}
