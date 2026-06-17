/**
 * StatusBanner — 连接状态卡片
 */

import { ConnectionState } from '../model/Protocol';
import { AppText, AppTextMap, Language } from '../common/AppText';

@Component
export struct StatusBanner {
  @Prop connectionState: ConnectionState = ConnectionState.DISCONNECTED;
  @Prop statusDetail: string = '';
  @Prop language: Language = 'zh';
  private t: AppTextMap = AppText.get(this.language);

  private getStatusText(): string {
    if (this.statusDetail.length > 0 && this.connectionState !== ConnectionState.DISCONNECTED) {
      if (this.connectionState === ConnectionState.CONNECTED) {
        return this.t.socketOpen(this.statusDetail);
      }
      return this.statusDetail;
    }
    switch (this.connectionState) {
      case ConnectionState.DISCONNECTED: return this.t.disconnected;
      case ConnectionState.CONNECTING: return this.t.connecting;
      case ConnectionState.VALIDATING: return this.t.validating;
      case ConnectionState.CONNECTED: return this.t.socketOpen(this.statusDetail);
      case ConnectionState.ERROR: return this.t.connectionFailed;
      default: return this.t.booting;
    }
  }

  private getPulseColor(): string {
    switch (this.connectionState) {
      case ConnectionState.CONNECTED: return '#3FB950';
      case ConnectionState.CONNECTING:
      case ConnectionState.VALIDATING: return '#D29922';
      case ConnectionState.ERROR: return '#F85149';
      default: return '#484F58';
    }
  }

  build() {
    Row() {
      Circle({ width: 10, height: 10 }).fill(this.getPulseColor());
      Column() {
        Text(this.t.nodeStatus)
          .fontSize(10)
          .fontColor('#8B949E')
          .letterSpacing(0.08);
        Text(this.getStatusText())
          .fontSize(13)
          .fontColor('#E6EDF3')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 10 });
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .backgroundColor('#161B22')
    .borderRadius(10)
    .border({ width: 1, color: '#30363D' });
  }
}
