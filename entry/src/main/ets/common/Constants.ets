/**
 * 应用常量配置
 */

export class Constants {
  /** 默认 WebSocket 端口 */
  static readonly DEFAULT_PORT: number = 7890;

  /** 协议版本 */
  static readonly PROTOCOL_VERSION: number = 1;

  /** 传输历史最大保留条数 */
  static readonly MAX_HISTORY: number = 100;

  /** 心跳间隔（毫秒），每30秒发送一次 */
  static readonly HEARTBEAT_INTERVAL_MS: number = 30000;

  /** 剪贴板轮询兜底间隔（毫秒） */
  static readonly CLIPBOARD_POLL_INTERVAL_MS: number = 500;

  /** WebSocket 连接超时（毫秒） */
  static readonly CONNECT_TIMEOUT_MS: number = 10000;

  /** 自动重连最大次数 */
  static readonly MAX_RECONNECT_ATTEMPTS: number = 5;

  /** 重连基础延迟（毫秒），指数退避 */
  static readonly RECONNECT_BASE_DELAY_MS: number = 2000;

  /** 内容去重窗口（毫秒），同一内容在此时间内不重复处理 */
  static readonly DEDUP_WINDOW_MS: number = 2000;

  /** 最大内容长度限制（字节），超出截断 */
  static readonly MAX_CONTENT_LENGTH: number = 10240;

  /** 背景保活填充数据大小（字节），满足 16kB/60s */
  static readonly KEEPALIVE_PADDING_SIZE: number = 4096;

  /** 断点阈值：小屏最大宽度 (vp) */
  static readonly BREAKPOINT_SM_MAX: number = 600;

  /** 断点阈值：中屏最小宽度 (vp) */
  static readonly BREAKPOINT_MD_MIN: number = 600;

  /** Preferences 存储文件名 */
  static readonly PREF_NAME: string = 'clipbridge_prefs';

  /** Preferences Keys */
  static readonly PREF_KEY_LANGUAGE: string = 'language';
  static readonly PREF_KEY_LAST_HOST: string = 'last_host';
  static readonly PREF_KEY_LAST_PORT: string = 'last_port';
  static readonly PREF_KEY_AUTO_MONITOR: string = 'auto_monitor';
  static readonly PREF_KEY_AUTO_WRITE: string = 'auto_write';
  static readonly PREF_KEY_HISTORY: string = 'history_items';
  static readonly PREF_KEY_USE_WSS: string = 'use_wss';
  static readonly PREF_KEY_DEVICE_ID: string = 'device_id';
}
