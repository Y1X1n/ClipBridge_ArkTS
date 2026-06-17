/**
 * 配对信息数据模型
 * 对应 ClipBridge 配对二维码中的 JSON 载荷结构
 */

export class PairingInfo {
  app: string = 'clipbridge';
  version: number = 1;
  host: string = '';
  port: number = 7890;
  pairingCode: string = '';
  deviceName: string = '';
  expiresAt: number = 0;
}
