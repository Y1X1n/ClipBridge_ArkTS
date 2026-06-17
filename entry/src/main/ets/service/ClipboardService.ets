/**
 * ClipboardService — 系统剪贴板服务
 * 负责读取/写入/监听 HarmonyOS 系统剪贴板
 */

import { pasteboard } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';
import { Constants } from '../common/Constants';

const DOMAIN: number = 0x0001;
const TAG: string = 'Clipboard';

export type ClipboardChangeCallback = (content: string) => void;

export class ClipboardService {
  private systemPasteboard: pasteboard.SystemPasteboard | null = null;
  private context: common.Context | null = null;
  private lastContent: string = '';
  private monitorCallback: ClipboardChangeCallback | null = null;
  private isMonitoring: boolean = false;
  private isRemoteWriting: boolean = false;
  private pollTimer: number | null = null;
  private changeListener: (() => void) | null = null;

  /**
   * 初始化系统剪贴板
   */
  init(context: common.Context): void {
    this.context = context;
    try {
      this.systemPasteboard = pasteboard.getSystemPasteboard();
      hilog.info(DOMAIN, TAG, 'ClipboardService initialized');
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to init pasteboard: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 读取当前剪贴板文本
   */
  async readText(): Promise<string> {
    if (this.systemPasteboard === null) {
      return '';
    }

    try {
      let data: pasteboard.PasteData = await this.systemPasteboard.getPasteData();
      if (data !== null) {
        let text: string = data.getPrimaryText();
        return text !== null ? text : '';
      }
      return '';
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to read clipboard: %{public}s', JSON.stringify(err));
      return '';
    }
  }

  /**
   * 写入文本到系统剪贴板
   */
  async writeText(content: string): Promise<void> {
    if (this.systemPasteboard === null || content.length === 0) {
      return;
    }

    try {
      // 标记为远程写入（防止循环同步）
      this.isRemoteWriting = true;

      let data: pasteboard.PasteData = pasteboard.createPlainTextData(content);
      await this.systemPasteboard.setPasteData(data);

      this.lastContent = content;

      // 延迟重置标记
      setTimeout(() => {
        this.isRemoteWriting = false;
      }, 500);

      hilog.info(DOMAIN, TAG, 'Text written to clipboard');
    } catch (err) {
      this.isRemoteWriting = false;
      hilog.error(DOMAIN, TAG, 'Failed to write clipboard: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 标记为远程写入（外部调用，防止循环同步）
   */
  markAsRemoteWrite(): void {
    this.isRemoteWriting = true;
    setTimeout(() => {
      this.isRemoteWriting = false;
    }, 500);
  }

  /**
   * 是否正在远程写入
   */
  isRemote(): boolean {
    return this.isRemoteWriting;
  }

  /**
   * 开始监听剪贴板变化
   * 策略：pasteboard.on('update') 事件 + 500ms 轮询兜底
   */
  startMonitoring(callback: ClipboardChangeCallback): void {
    if (this.isMonitoring) {
      return;
    }

    this.monitorCallback = callback;
    this.isMonitoring = true;

    // 方案1：注册系统剪贴板变化事件（API 10+）
    if (this.systemPasteboard !== null) {
      try {
        this.changeListener = () => {
          this.checkAndNotify();
        };
        this.systemPasteboard.on('update', this.changeListener);
        hilog.info(DOMAIN, TAG, 'Pasteboard update listener registered');
      } catch (err) {
        hilog.warn(DOMAIN, TAG, 'Pasteboard event listener not supported, using polling');
      }
    }

    // 方案2：轮询兜底（500ms 间隔）
    this.pollTimer = setInterval(() => {
      this.checkAndNotify();
    }, Constants.CLIPBOARD_POLL_INTERVAL_MS);

    hilog.info(DOMAIN, TAG, 'Clipboard monitoring started');
  }

  /**
   * 停止监听
   */
  stopMonitoring(): void {
    if (!this.isMonitoring) {
      return;
    }

    this.isMonitoring = false;

    // 移除事件监听
    if (this.systemPasteboard !== null && this.changeListener !== null) {
      try {
        this.systemPasteboard.off('update', this.changeListener);
      } catch (err) {
        hilog.error(DOMAIN, TAG, 'Failed to remove pasteboard listener');
      }
      this.changeListener = null;
    }

    // 停止轮询
    if (this.pollTimer !== null) {
      clearInterval(this.pollTimer);
      this.pollTimer = null;
    }

    this.monitorCallback = null;
    hilog.info(DOMAIN, TAG, 'Clipboard monitoring stopped');
  }

  /**
   * 检查剪贴板变化并通知
   */
  private async checkAndNotify(): Promise<void> {
    if (!this.isMonitoring || this.monitorCallback === null) {
      return;
    }

    // 跳过远程写入（防止循环同步）
    if (this.isRemoteWriting) {
      return;
    }

    let content: string = await this.readText();
    if (content.length === 0) {
      return;
    }

    // 去重
    if (content === this.lastContent) {
      return;
    }

    this.lastContent = content;

    // 内容长度限制
    if (content.length > Constants.MAX_CONTENT_LENGTH) {
      content = content.substring(0, Constants.MAX_CONTENT_LENGTH);
    }

    this.monitorCallback(content);
  }

  /**
   * 获取上次内容（用于去重）
   */
  getLastContent(): string {
    return this.lastContent;
  }
}
