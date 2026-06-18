/**
 * Index — ClipBridge 主页面
 * 现代暗色主题 UI，手机/平板自适应布局
 */

import { ConnectionState, ProtocolMessage, MessageType } from '../model/Protocol';
import { AppText, AppTextMap, Language } from '../common/AppText';
import { Constants } from '../common/Constants';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { TransferRecord } from '../model/TransferRecord';
import { WebSocketService } from '../service/WebSocketService';
import { ClipboardService } from '../service/ClipboardService';
import { HistoryStore } from '../service/HistoryStore';
import { StatusBanner } from '../components/StatusBanner';
import { PairingPanel } from '../components/PairingPanel';
import { ControlsPanel } from '../components/ControlsPanel';
import { HistoryList } from '../components/HistoryList';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { mediaquery } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { common, Want } from '@kit.AbilityKit';

const DOMAIN: number = 0x0001;
const TAG: string = 'Index';

@Entry
@Component
struct Index {
  @State connectionState: ConnectionState = ConnectionState.DISCONNECTED;
  @State statusDetail: string = '';
  @State language: Language = 'zh';
  @State autoMonitor: boolean = true;
  @State autoWrite: boolean = true;
  @State historyItems: TransferRecord[] = [];
  @StorageLink('currentBreakpoint') currentBreakpoint: string = 'sm';

  private wsService: WebSocketService = new WebSocketService();
  private clipboardService: ClipboardService = new ClipboardService();
  private historyStore: HistoryStore = new HistoryStore();
  private t: AppTextMap = AppText.get(this.language);
  private smListener: mediaquery.MediaQueryListener | null = null;
  private mdListener: mediaquery.MediaQueryListener | null = null;

  aboutToAppear(): void {
    this.loadLanguage();
    this.initServices();
    this.wsService.onStatusChanged((state: ConnectionState, detail: string) => {
      this.connectionState = state;
      this.statusDetail = detail;
    });
    this.wsService.onMessageReceived((msg: ProtocolMessage) => {
      this.handleMessage(msg);
    });
    this.setupBreakpoints();
    this.loadPreferences();
  }

  aboutToDisappear(): void {
    this.clipboardService.stopMonitoring();
    if (this.smListener !== null) { this.smListener.off('change'); }
    if (this.mdListener !== null) { this.mdListener.off('change'); }
    this.wsService.disconnect();
  }

  private async loadLanguage(): Promise<void> {
    let saved: string = await PreferencesUtil.getString(Constants.PREF_KEY_LANGUAGE, 'zh');
    if (saved === 'en') { this.language = 'en'; }
    this.t = AppText.get(this.language);
  }

  private async initServices(): Promise<void> {
    let deviceId: string = await PreferencesUtil.getString(Constants.PREF_KEY_DEVICE_ID, '');
    if (deviceId.length === 0) {
      deviceId = 'harmonyos_' + this.generateShortId();
      await PreferencesUtil.setString(Constants.PREF_KEY_DEVICE_ID, deviceId);
    }
    this.wsService.setDeviceId(deviceId);
    this.historyItems = await this.historyStore.load();
  }

  private async loadPreferences(): Promise<void> {
    this.autoMonitor = await PreferencesUtil.getBoolean(Constants.PREF_KEY_AUTO_MONITOR, true);
    this.autoWrite = await PreferencesUtil.getBoolean(Constants.PREF_KEY_AUTO_WRITE, true);
  }

  private setupBreakpoints(): void {
    this.smListener = mediaquery.matchMediaSync('(320vp<=width<600vp)');
    this.smListener.on('change', (result: mediaquery.MediaQueryResult) => {
      if (result.matches) { this.currentBreakpoint = 'sm'; }
    });
    this.mdListener = mediaquery.matchMediaSync('(600vp<=width)');
    this.mdListener.on('change', (result: mediaquery.MediaQueryResult) => {
      if (result.matches) { this.currentBreakpoint = 'md'; }
    });
    if (this.smListener !== null && this.smListener.matches) {
      this.currentBreakpoint = 'sm';
    } else if (this.mdListener !== null && this.mdListener.matches) {
      this.currentBreakpoint = 'md';
    }
  }

  private handleConnect(host: string, port: number): void {
    this.wsService.connect(host, port, false);
    this.startClipboardMonitorIfNeeded();
  }

  private handleScanResult(host: string, port: number): void {
    this.wsService.connect(host, port, false);
    this.startClipboardMonitorIfNeeded();
  }

  private startClipboardMonitorIfNeeded(): void {
    if (this.autoMonitor) {
      this.clipboardService.startMonitoring((content: string) => {
        this.wsService.sendClipboard(content);
        this.historyStore.addSent('windows', content);
        this.historyItems = this.historyStore.list();
        this.historyStore.save();
      });
    }
  }

  private handleMessage(msg: ProtocolMessage): void {
    if (msg.type === MessageType.CLIPBOARD_UPDATE && msg.content.length > 0) {
      if (this.autoWrite) {
        this.clipboardService.markAsRemoteWrite();
        this.clipboardService.writeText(msg.content);
      }
      this.historyStore.addReceived(msg.fromDeviceId, msg.content);
      this.historyItems = this.historyStore.list();
      this.historyStore.save();
    }
  }

  private handleToggleMonitor(enabled: boolean): void {
    this.autoMonitor = enabled;
    if (enabled && this.wsService.isConnected()) {
      this.clipboardService.startMonitoring((content: string) => {
        this.wsService.sendClipboard(content);
        this.historyStore.addSent('windows', content);
        this.historyItems = this.historyStore.list();
        this.historyStore.save();
      });
    } else {
      this.clipboardService.stopMonitoring();
    }
  }

  private handleToggleAutoWrite(enabled: boolean): void { this.autoWrite = enabled; }

  private async manualSend(): Promise<void> {
    let content: string = await this.clipboardService.readText();
    if (content.length === 0) {
      promptAction.showToast({ message: this.t.clipboardEmpty, duration: 2000 });
      return;
    }
    this.wsService.sendClipboard(content);
    this.historyStore.addSent('windows', content);
    this.historyItems = this.historyStore.list();
    this.historyStore.save();
    promptAction.showToast({ message: this.t.sent, duration: 1500 });
  }

  private handleCopyItem(content: string): void { this.clipboardService.writeText(content); }

  private async refreshHistory(): Promise<void> { this.historyItems = await this.historyStore.load(); }

  private toggleLanguage(): void {
    let next: Language = this.language === 'zh' ? 'en' : 'zh';
    this.language = next;
    this.t = AppText.get(next);
    PreferencesUtil.setString(Constants.PREF_KEY_LANGUAGE, next);
  }

  private generateShortId(): string {
    let chars: string = '0123456789abcdef';
    let result: string = '';
    for (let i: number = 0; i < 8; i++) { result += chars.charAt(Math.floor(Math.random() * chars.length)); }
    return result;
  }

  // ─── 构建 PC 下载页脚 ───
  @Builder
  Footer() {
    Column() {
      Divider().color('#30363D').margin({ top: 8, bottom: 16 });

      Row() {
        // 下载图标占位
        Text('💻')
          .fontSize(28)
          .margin({ right: 12 });
        Column() {
          Text(this.t.pcDownloadTitle)
            .fontSize(15)
            .fontColor('#E6EDF3')
            .fontWeight(FontWeight.Medium);
          Text(this.t.pcDownloadDesc)
            .fontSize(12)
            .fontColor('#8B949E')
            .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start);
        Blank();
      }
      .width('100%')
      .padding({ top: 4, bottom: 10 });

      // GitHub 链接区域
      Row() {
        Text('🔗')
          .fontSize(18)
          .margin({ right: 8 });
        Text(this.t.githubLinkLabel)
          .fontSize(14)
          .fontColor('#58A6FF')
          .fontWeight(FontWeight.Medium);
        Text('  ')
          .fontSize(12);
        Text(this.t.githubLinkUrl)
          .fontSize(12)
          .fontColor('#8B949E')
          .decoration({ type: TextDecorationType.Underline });
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#161B22')
      .borderRadius(10)
      .border({ width: 1, color: '#30363D' })
      .onClick(() => {
        let ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
        let want: Want = {
          action: 'ohos.want.action.viewData',
          entities: ['entity.system.browser'],
          uri: this.t.githubLinkUrl
        };
        ctx.startAbility(want);
      });

      Text('© 2026 ClipBridge · Made with ArkTS')
        .fontSize(10)
        .fontColor('#484F58')
        .textAlign(TextAlign.Center)
        .width('100%')
        .margin({ top: 12, bottom: 24 });
    }
    .width('100%');
  }

  // ─── 小屏内容 ───
  @Builder
  SmallScreenContent() {
    Scroll() {
      Column() {
        StatusBanner({
          connectionState: this.connectionState,
          statusDetail: this.statusDetail,
          language: this.language
        }).margin({ bottom: 14 });

        PairingPanel({
          language: this.language,
          onConnect: (host: string, port: number) => { this.handleConnect(host, port); },
          onScanResult: (host: string, port: number) => { this.handleScanResult(host, port); }
        }).margin({ bottom: 14 });

        ControlsPanel({
          language: this.language,
          connectionState: this.connectionState,
          onToggleMonitor: (enabled: boolean) => { this.handleToggleMonitor(enabled); },
          onToggleAutoWrite: (enabled: boolean) => { this.handleToggleAutoWrite(enabled); },
          onManualSend: () => { this.manualSend(); }
        }).margin({ bottom: 14 });

        HistoryList({
          language: this.language,
          historyItems: this.historyItems,
          onCopyItem: (content: string) => { this.handleCopyItem(content); },
          onRefresh: () => { this.refreshHistory(); }
        });

        this.Footer();
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 4 });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off);
  }

  // ─── 大屏内容 ───
  @Builder
  LargeScreenContent() {
    Scroll() {
      Column() {
        StatusBanner({
          connectionState: this.connectionState,
          statusDetail: this.statusDetail,
          language: this.language
        }).margin({ bottom: 14 });

        Row() {
          Column() {
            PairingPanel({
              language: this.language,
              onConnect: (host: string, port: number) => { this.handleConnect(host, port); },
              onScanResult: (host: string, port: number) => { this.handleScanResult(host, port); }
            });
            ControlsPanel({
              language: this.language,
              connectionState: this.connectionState,
              onToggleMonitor: (enabled: boolean) => { this.handleToggleMonitor(enabled); },
              onToggleAutoWrite: (enabled: boolean) => { this.handleToggleAutoWrite(enabled); },
              onManualSend: () => { this.manualSend(); }
            }).margin({ top: 14 });
          }
          .width('50%')
          .padding({ right: 7 });

          HistoryList({
            language: this.language,
            historyItems: this.historyItems,
            onCopyItem: (content: string) => { this.handleCopyItem(content); },
            onRefresh: () => { this.refreshHistory(); }
          })
          .width('50%')
          .padding({ left: 7 });
        }
        .width('100%');

        this.Footer();
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 4 });
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off);
  }

  build() {
    Column() {
      // ─── 顶部导航栏 ───
      Row() {
        Column() {
          Row() {
            Text('C')
              .fontSize(18)
              .fontColor('#0D1117')
              .fontWeight(FontWeight.Bold)
              .backgroundColor('#58A6FF')
              .borderRadius(6)
              .width(28)
              .height(28)
              .textAlign(TextAlign.Center);

            Text('lipBridge')
              .fontSize(22)
              .fontColor('#E6EDF3')
              .fontWeight(FontWeight.Bold)
              .margin({ left: 6 });
          }
          Text(this.t.subtitle)
            .fontSize(11)
            .fontColor('#8B949E')
            .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start);
        Blank();
        Button(this.t.languageToggle)
          .fontSize(11)
          .fontColor('#E6EDF3')
          .backgroundColor('#21262D')
          .border({ width: 1, color: '#30363D' })
          .borderRadius(6)
          .height(30)
          .padding({ left: 10, right: 10 })
          .onClick(() => { this.toggleLanguage(); });
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 10, bottom: 8 });

      if (this.currentBreakpoint === 'md') {
        this.LargeScreenContent();
      } else {
        this.SmallScreenContent();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0D1117');
  }
}
