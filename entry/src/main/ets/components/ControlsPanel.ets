/**
 * ControlsPanel — 同步控制面板
 */

import { AppText, AppTextMap, Language } from '../common/AppText';
import { Constants } from '../common/Constants';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { ConnectionState } from '../model/Protocol';

@Component
export struct ControlsPanel {
  @Prop language: Language = 'zh';
  @Prop connectionState: ConnectionState = ConnectionState.DISCONNECTED;
  @State autoMonitor: boolean = true;
  @State autoWrite: boolean = true;
  onToggleMonitor: (enabled: boolean) => void = () => {};
  onToggleAutoWrite: (enabled: boolean) => void = () => {};
  onManualSend: () => void = () => {};
  private t: AppTextMap = AppText.get(this.language);

  aboutToAppear(): void { this.loadPreferences(); }

  private async loadPreferences(): Promise<void> {
    this.autoMonitor = await PreferencesUtil.getBoolean(Constants.PREF_KEY_AUTO_MONITOR, true);
    this.autoWrite = await PreferencesUtil.getBoolean(Constants.PREF_KEY_AUTO_WRITE, true);
  }

  build() {
    Column() {
      Text('02  ' + this.t.relayRules)
        .fontSize(12)
        .fontColor('#58A6FF')
        .fontWeight(FontWeight.Bold)
        .letterSpacing(0.06)
        .width('100%')
        .margin({ bottom: 12 });

      // Auto-monitor toggle
      Row() {
        Text(this.t.autoMonitorToggle)
          .fontSize(13)
          .fontColor('#E6EDF3')
          .layoutWeight(1);
        Toggle({ type: ToggleType.Switch, isOn: this.autoMonitor })
          .selectedColor('#3FB950')
          .onChange((isOn: boolean) => {
            this.autoMonitor = isOn;
            PreferencesUtil.setBoolean(Constants.PREF_KEY_AUTO_MONITOR, isOn);
            this.onToggleMonitor(isOn);
          });
      }
      .width('100%')
      .margin({ bottom: 10 });

      // Auto-write toggle
      Row() {
        Text(this.t.autoWriteToggle)
          .fontSize(13)
          .fontColor('#E6EDF3')
          .layoutWeight(1);
        Toggle({ type: ToggleType.Switch, isOn: this.autoWrite })
          .selectedColor('#3FB950')
          .onChange((isOn: boolean) => {
            this.autoWrite = isOn;
            PreferencesUtil.setBoolean(Constants.PREF_KEY_AUTO_WRITE, isOn);
            this.onToggleAutoWrite(isOn);
          });
      }
      .width('100%')
      .margin({ bottom: 14 });

      // Manual send button
      Button(this.t.sendClipboard)
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .backgroundColor(this.connectionState === ConnectionState.CONNECTED ? '#1F6FEB' : '#30363D')
        .borderRadius(8)
        .enabled(this.connectionState === ConnectionState.CONNECTED)
        .onClick(() => { this.onManualSend(); });
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#161B22')
    .borderRadius(10)
    .border({ width: 1, color: '#30363D' });
  }
}
