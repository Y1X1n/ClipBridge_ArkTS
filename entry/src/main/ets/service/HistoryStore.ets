/**
 * HistoryStore — 传输历史 CRUD + 持久化
 * 将 TransferRecord[] 以 JSON 格式存入 Preferences，上限 100 条
 */

import { TransferRecord } from '../model/TransferRecord';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { Constants } from '../common/Constants';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN: number = 0x0001;
const TAG: string = 'History';

export class HistoryStore {
  private items: TransferRecord[] = [];
  private loaded: boolean = false;

  /**
   * 从 Preferences 加载历史记录
   */
  async load(): Promise<TransferRecord[]> {
    if (this.loaded) {
      return this.items;
    }

    try {
      let jsonStr: string = await PreferencesUtil.getString(
        Constants.PREF_KEY_HISTORY, '[]'
      );

      let parsed: Record<string, Object>[] =
        JSON.parse(jsonStr) as Record<string, Object>[];

      this.items = [];
      for (let i: number = 0; i < parsed.length; i++) {
        let item: TransferRecord = new TransferRecord();
        item.id = parsed[i]['id'] as string;
        item.direction = parsed[i]['direction'] as string;
        item.sourceDevice = parsed[i]['sourceDevice'] as string;
        item.contentType = parsed[i]['contentType'] as string;
        item.content = parsed[i]['content'] as string;
        item.timestamp = parsed[i]['timestamp'] as number;
        this.items.push(item);
      }

      this.loaded = true;
      hilog.info(DOMAIN, TAG, 'History loaded: %{public}d items', this.items.length);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to load history: %{public}s', JSON.stringify(err));
      this.items = [];
    }

    return this.items;
  }

  /**
   * 添加发送记录
   */
  addSent(targetDevice: string, content: string): void {
    let item: TransferRecord = new TransferRecord();
    item.id = this.generateUUID();
    item.direction = 'sent';
    item.sourceDevice = targetDevice;
    item.contentType = 'text';
    item.content = content;
    item.timestamp = Date.now();

    // 去重：相同内容 2 秒内不重复添加
    if (this.items.length > 0 &&
      this.items[0].content === content &&
      this.items[0].direction === 'sent' &&
      (item.timestamp - this.items[0].timestamp) < Constants.DEDUP_WINDOW_MS) {
      return;
    }

    this.items.unshift(item);
    this.truncate();
  }

  /**
   * 添加接收记录
   */
  addReceived(sourceDevice: string, content: string): void {
    let item: TransferRecord = new TransferRecord();
    item.id = this.generateUUID();
    item.direction = 'received';
    item.sourceDevice = sourceDevice;
    item.contentType = 'text';
    item.content = content;
    item.timestamp = Date.now();

    // 去重：相同内容 2 秒内不重复添加
    if (this.items.length > 0 &&
      this.items[0].content === content &&
      this.items[0].direction === 'received' &&
      (item.timestamp - this.items[0].timestamp) < Constants.DEDUP_WINDOW_MS) {
      return;
    }

    this.items.unshift(item);
    this.truncate();
  }

  /**
   * 获取全部记录（按时间倒序）
   */
  list(): TransferRecord[] {
    return this.items;
  }

  /**
   * 持久化到 Preferences
   */
  async save(): Promise<void> {
    try {
      let jsonStr: string = JSON.stringify(this.items);
      await PreferencesUtil.setString(Constants.PREF_KEY_HISTORY, jsonStr);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to save history: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 截断到最大保留条数
   */
  private truncate(): void {
    if (this.items.length > Constants.MAX_HISTORY) {
      this.items = this.items.slice(0, Constants.MAX_HISTORY);
    }
  }

  /**
   * 生成 UUID
   */
  private generateUUID(): string {
    let hex: string = '0123456789abcdef';
    let uuid: string = '';
    for (let i: number = 0; i < 36; i++) {
      if (i === 8 || i === 13 || i === 18 || i === 23) {
        uuid += '-';
      } else if (i === 14) {
        uuid += '4';
      } else if (i === 19) {
        uuid += hex[(Math.floor(Math.random() * 4) + 8)];
      } else {
        uuid += hex[Math.floor(Math.random() * 16)];
      }
    }
    return uuid;
  }
}
