/**
 * 传输记录数据模型
 * 表示一次剪贴板传输（发送或接收）
 */

export class TransferRecord {
  id: string = '';
  direction: string = '';
  sourceDevice: string = '';
  contentType: string = 'text';
  content: string = '';
  timestamp: number = 0;
}
