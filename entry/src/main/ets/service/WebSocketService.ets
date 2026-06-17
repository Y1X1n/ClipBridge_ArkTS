/**
 * WebSocketService — WebSocket 客户端管理
 * 负责与 Windows 端建立/断开 WebSocket 连接，收发消息，维护连接状态
 */

import { webSocket } from '@kit.NetworkKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import {
  ConnectionState,
  ProtocolMessage,
  buildHello,
  buildClipboardUpdate,
  buildPing,
  buildClipboardAck,
  stringifyProtocolMessage,
  parseProtocolMessage,
  MessageType
} from '../model/Protocol';
import { Constants } from '../common/Constants';

const DOMAIN: number = 0x0001;
const TAG: string = 'WebSocket';

/** 状态变化回调 */
export type StatusCallback = (state: ConnectionState, detail: string) => void;

/** 消息接收回调 */
export type MessageCallback = (message: ProtocolMessage) => void;

export class WebSocketService {
  private ws: webSocket.WebSocket | null = null;
  private host: string = '';
  private port: number = 0;
  private deviceId: string = 'harmonyos_client';
  private connectionState: ConnectionState = ConnectionState.DISCONNECTED;
  private statusCallbacks: StatusCallback[] = [];
  private messageCallbacks: MessageCallback[] = [];
  private reconnectTimer: number | null = null;
  private reconnectAttempts: number = 0;
  private heartbeatTimer: number | null = null;
  private useWss: boolean = false;

  /**
   * 设置设备 ID
   */
  setDeviceId(id: string): void {
    this.deviceId = id;
  }

  /**
   * 连接到 Windows 端 WebSocket 服务器
   */
  async connect(host: string, port: number, useWss: boolean): Promise<void> {
    this.host = host;
    this.port = port;
    this.useWss = useWss;
    this.reconnectAttempts = 0;

    this.updateState(ConnectionState.CONNECTING, host + ':' + port);

    let protocol: string = useWss ? 'wss://' : 'ws://';
    let url: string = protocol + host + ':' + port;

    try {
      this.ws = webSocket.createWebSocket();

      // 注册事件回调
      this.ws.on('open', (err: BusinessError, value: Object) => {
        if (err) {
          hilog.error(DOMAIN, TAG, 'WebSocket open error: %{public}s', JSON.stringify(err));
          this.updateState(ConnectionState.ERROR, 'Open failed');
          return;
        }
        hilog.info(DOMAIN, TAG, 'WebSocket connected to %{public}s', url);
        this.updateState(ConnectionState.VALIDATING, host + ':' + port);

        // 发送 device.hello
        let hello: ProtocolMessage = buildHello(this.deviceId);
        this.send(hello);
      });

      this.ws.on('message', (err: BusinessError, value: string | ArrayBuffer) => {
        if (err) {
          hilog.error(DOMAIN, TAG, 'WebSocket message error');
          return;
        }
        let text: string = '';
        if (typeof value === 'string') {
          text = value;
        }
        if (text.length === 0) {
          return;
        }

        let msg: ProtocolMessage = parseProtocolMessage(text);

        // 处理 pairing.confirm
        if (msg.type === MessageType.PAIRING_CONFIRM) {
          hilog.info(DOMAIN, TAG, 'Pairing confirmed');
          this.updateState(ConnectionState.CONNECTED, host + ':' + port);
          this.reconnectAttempts = 0;
          this.startHeartbeat();
        }

        // 通知所有消息监听者
        for (let i: number = 0; i < this.messageCallbacks.length; i++) {
          this.messageCallbacks[i](msg);
        }
      });

      this.ws.on('close', (err: BusinessError, value: webSocket.CloseResult) => {
        hilog.warn(DOMAIN, TAG, 'WebSocket closed, code: %{public}d', value.code);
        this.stopHeartbeat();
        this.updateState(ConnectionState.DISCONNECTED, 'Closed');
        this.tryReconnect();
      });

      this.ws.on('error', (err: BusinessError) => {
        hilog.error(DOMAIN, TAG, 'WebSocket error: %{public}s', JSON.stringify(err));
        this.updateState(ConnectionState.ERROR, 'Error');
      });

      // 发起连接
      await this.ws.connect(url);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'WebSocket connect failed: %{public}s', JSON.stringify(err));
      this.updateState(ConnectionState.ERROR, 'Connect failed');
      this.tryReconnect();
    }
  }

  /**
   * 断开连接
   */
  disconnect(): void {
    this.stopHeartbeat();
    this.cancelReconnect();

    if (this.ws !== null) {
      try {
        this.ws.close();
      } catch (err) {
        hilog.error(DOMAIN, TAG, 'WebSocket close error');
      }
      this.ws = null;
    }

    this.updateState(ConnectionState.DISCONNECTED, 'Disconnected');
  }

  /**
   * 发送消息
   */
  private send(msg: ProtocolMessage): void {
    if (this.ws === null || this.connectionState === ConnectionState.DISCONNECTED) {
      return;
    }
    try {
      let payload: string = stringifyProtocolMessage(msg);
      this.ws.send(payload);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Send failed: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 发送 device.hello 消息
   */
  sendHello(): void {
    let msg: ProtocolMessage = buildHello(this.deviceId);
    this.send(msg);
  }

  /**
   * 发送剪贴板更新消息
   */
  sendClipboard(content: string): void {
    if (content.length === 0) {
      return;
    }
    let msg: ProtocolMessage = buildClipboardUpdate(this.deviceId, content);
    this.send(msg);
  }

  /**
   * 发送心跳
   */
  sendPing(): void {
    let msg: ProtocolMessage = buildPing(this.deviceId);
    this.send(msg);
  }

  /**
   * 注册状态变化监听
   */
  onStatusChanged(callback: StatusCallback): void {
    this.statusCallbacks.push(callback);
  }

  /**
   * 注册消息接收监听
   */
  onMessageReceived(callback: MessageCallback): void {
    this.messageCallbacks.push(callback);
  }

  /**
   * 获取当前连接状态
   */
  getConnectionState(): ConnectionState {
    return this.connectionState;
  }

  /**
   * 是否已连接且校验通过
   */
  isConnected(): boolean {
    return this.connectionState === ConnectionState.CONNECTED;
  }

  /**
   * 更新连接状态并通知
   */
  private updateState(state: ConnectionState, detail: string): void {
    this.connectionState = state;
    for (let i: number = 0; i < this.statusCallbacks.length; i++) {
      this.statusCallbacks[i](state, detail);
    }
  }

  /**
   * 启动心跳定时器
   */
  private startHeartbeat(): void {
    this.stopHeartbeat();
    this.heartbeatTimer = setInterval(() => {
      this.sendPing();
    }, Constants.HEARTBEAT_INTERVAL_MS);
  }

  /**
   * 停止心跳定时器
   */
  private stopHeartbeat(): void {
    if (this.heartbeatTimer !== null) {
      clearInterval(this.heartbeatTimer);
      this.heartbeatTimer = null;
    }
  }

  /**
   * 尝试自动重连（指数退避）
   */
  private tryReconnect(): void {
    if (this.reconnectAttempts >= Constants.MAX_RECONNECT_ATTEMPTS) {
      hilog.warn(DOMAIN, TAG, 'Max reconnect attempts reached');
      return;
    }

    let delay: number = Constants.RECONNECT_BASE_DELAY_MS *
      Math.pow(2, this.reconnectAttempts);

    this.reconnectAttempts++;

    this.reconnectTimer = setTimeout(() => {
      hilog.info(DOMAIN, TAG, 'Reconnecting attempt %{public}d', this.reconnectAttempts);
      this.connect(this.host, this.port, this.useWss);
    }, delay);
  }

  /**
   * 取消重连
   */
  private cancelReconnect(): void {
    if (this.reconnectTimer !== null) {
      clearTimeout(this.reconnectTimer);
      this.reconnectTimer = null;
    }
  }
}
