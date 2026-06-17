/**
 * HistoryList — 传输历史列表
 */

import { TransferRecord } from '../model/TransferRecord';
import { AppText, AppTextMap, Language } from '../common/AppText';

@Component
export struct HistoryList {
  @Prop language: Language = 'zh';
  @Prop historyItems: TransferRecord[] = [];
  onCopyItem: (content: string) => void = () => {};
  onRefresh: () => void = () => {};
  private t: AppTextMap = AppText.get(this.language);

  private formatTime(timestamp: number): string {
    let date: Date = new Date(timestamp);
    let h: string = String(date.getHours()).padStart(2, '0');
    let m: string = String(date.getMinutes()).padStart(2, '0');
    let s: string = String(date.getSeconds()).padStart(2, '0');
    return h + ':' + m + ':' + s;
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('03  ' + this.t.transferLog)
          .fontSize(12)
          .fontColor('#58A6FF')
          .fontWeight(FontWeight.Bold)
          .letterSpacing(0.06);
        Blank();
        Button(this.t.pollNow)
          .fontSize(11)
          .fontColor('#8B949E')
          .backgroundColor('#21262D')
          .border({ width: 1, color: '#30363D' })
          .borderRadius(6)
          .height(28)
          .padding({ left: 10, right: 10 })
          .onClick(() => { this.onRefresh(); });
      }
      .width('100%')
      .margin({ bottom: 10 });

      // Empty state
      if (this.historyItems.length === 0) {
        Text(this.t.emptyHistory)
          .fontSize(12)
          .fontColor('#484F58')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ top: 20, bottom: 20 });
      }

      // List
      ForEach(this.historyItems, (item: TransferRecord, index: number) => {
        Column() {
          Row() {
            Text(item.direction === 'sent' ? '↑' : '↓')
              .fontSize(13)
              .fontColor(item.direction === 'sent' ? '#D29922' : '#3FB950')
              .margin({ right: 6 });
            Text(item.direction === 'sent' ? this.t.sent : this.t.received)
              .fontSize(11)
              .fontColor('#8B949E');
            Text(' · ')
              .fontSize(11)
              .fontColor('#484F58');
            Text(item.sourceDevice)
              .fontSize(11)
              .fontColor('#58A6FF');
            Blank();
            Text(this.formatTime(item.timestamp))
              .fontSize(10)
              .fontColor('#484F58');
          }
          .width('100%');

          Text(item.content)
            .fontSize(13)
            .fontColor('#E6EDF3')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
            .margin({ top: 6, bottom: 8 });

          Button(this.t.copy)
            .fontSize(11)
            .fontColor('#E6EDF3')
            .backgroundColor('#21262D')
            .border({ width: 1, color: '#30363D' })
            .borderRadius(6)
            .padding({ left: 10, right: 10, top: 3, bottom: 3 })
            .height(26)
            .onClick(() => { this.onCopyItem(item.content); });
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#161B22')
        .borderRadius(8)
        .border({ width: 1, color: '#30363D' })
        .margin({ bottom: 8 });
      }, (item: TransferRecord, index: number): string => {
        return item.id;
      });
    }
    .width('100%');
  }
}
