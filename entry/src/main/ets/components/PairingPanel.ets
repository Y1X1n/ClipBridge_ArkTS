/**
 * PairingPanel — 配对面板（扫码 + 手动输入）
 */

import { scanBarcode } from '@kit.ScanKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppText, AppTextMap, Language } from '../common/AppText';
import { parsePairingPayload } from '../model/Protocol';
import { Constants } from '../common/Constants';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { BusinessError } from '@kit.BasicServicesKit';

const DOMAIN: number = 0x0001;
const TAG: string = 'PairingPanel';

@Component
export struct PairingPanel {
  @Prop language: Language = 'zh';
  @State hostInput: string = '';
  @State portInput: string = '7890';
  @State scanStatus: string = '';
  onConnect: (host: string, port: number) => void = () => {};
  onScanResult: (host: string, port: number) => void = () => {};
  private t: AppTextMap = AppText.get(this.language);

  aboutToAppear(): void { this.loadLastEndpoint(); }

  private async loadLastEndpoint(): Promise<void> {
    let lastHost: string = await PreferencesUtil.getString(Constants.PREF_KEY_LAST_HOST, '');
    let lastPort: number = await PreferencesUtil.getNumber(Constants.PREF_KEY_LAST_PORT, Constants.DEFAULT_PORT);
    if (lastHost.length > 0) { this.hostInput = lastHost; this.portInput = String(lastPort); }
  }

  private async saveEndpoint(host: string, port: number): Promise<void> {
    await PreferencesUtil.setString(Constants.PREF_KEY_LAST_HOST, host);
    await PreferencesUtil.setNumber(Constants.PREF_KEY_LAST_PORT, port);
  }

  private scanQr(): void {
    let options: scanBarcode.ScanOptions = {
      scanTypes: [1],
      enableAlbum: true,
      enableMultiMode: false
    };
    try {
      scanBarcode.startScanForResult(getContext(this), options)
        .then((result: scanBarcode.ScanResult) => {
          this.handleScanResult(result.originalValue);
        })
        .catch((err: BusinessError) => {
          hilog.error(DOMAIN, TAG, 'Scan failed: %{public}s', JSON.stringify(err));
          this.scanStatus = this.t.invalidQr;
        });
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'startScanForResult exception');
      this.scanStatus = this.t.invalidQr;
    }
  }

  private handleScanResult(payload: string): void {
    let parsed: Record<string, Object> | null = parsePairingPayload(payload);
    if (parsed === null) { this.scanStatus = this.t.invalidQr; return; }
    let host: string = parsed['host'] as string;
    let port: number = parsed['port'] as number;
    if (host.length === 0) { this.scanStatus = this.t.invalidQr; return; }
    if (!port || port <= 0) { port = Constants.DEFAULT_PORT; }
    this.hostInput = host;
    this.portInput = String(port);
    this.scanStatus = host + ':' + port;
    this.saveEndpoint(host, port);
    this.onScanResult(host, port);
  }

  private manualConnect(): void {
    let host: string = this.hostInput.trim();
    let port: number = Number(this.portInput);
    if (host.length === 0) { return; }
    if (!port || port <= 0 || port > 65535) { port = Constants.DEFAULT_PORT; this.portInput = String(port); }
    this.saveEndpoint(host, port);
    this.onConnect(host, port);
  }

  build() {
    Column() {
      // Section label
      Text('01  ' + this.t.pairAndroid)
        .fontSize(12)
        .fontColor('#58A6FF')
        .fontWeight(FontWeight.Bold)
        .letterSpacing(0.06)
        .width('100%')
        .margin({ bottom: 12 });

      // Scan button
      Button(this.t.scanQr)
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .backgroundColor('#238636')
        .borderRadius(8)
        .onClick(() => { this.scanQr(); });

      if (this.scanStatus.length > 0) {
        Text(this.scanStatus)
          .fontSize(12)
          .fontColor('#3FB950')
          .margin({ top: 8 });
      }

      // Divider
      Row() {
        Divider().color('#30363D').layoutWeight(1);
        Text('  ' + this.t.manualHint + '  ')
          .fontSize(11)
          .fontColor('#484F58');
        Divider().color('#30363D').layoutWeight(1);
      }
      .width('100%')
      .margin({ top: 14, bottom: 12 });

      // IP input
      TextInput({ placeholder: this.t.hostHint, text: this.hostInput })
        .width('100%')
        .height(42)
        .fontSize(13)
        .fontColor('#E6EDF3')
        .placeholderColor('#484F58')
        .backgroundColor('#0D1117')
        .border({ width: 1, color: '#30363D' })
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .onChange((value: string) => { this.hostInput = value; });

      // Port input
      TextInput({ placeholder: this.t.portHint, text: this.portInput })
        .width('100%')
        .height(42)
        .fontSize(13)
        .fontColor('#E6EDF3')
        .placeholderColor('#484F58')
        .backgroundColor('#0D1117')
        .border({ width: 1, color: '#30363D' })
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .type(InputType.Number)
        .margin({ top: 8 })
        .onChange((value: string) => { this.portInput = value; });

      // Connect button
      Button(this.t.connect)
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .backgroundColor('#1F6FEB')
        .borderRadius(8)
        .margin({ top: 10 })
        .onClick(() => { this.manualConnect(); });
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#161B22')
    .borderRadius(10)
    .border({ width: 1, color: '#30363D' });
  }
}
