/**
 * EntryAbility — ClipBridge 应用入口
 * 负责初始化全局服务（Preferences 持久化、后台常驻）
 * 管理前后台切换时 WebSocket 连接和通知状态
 */

import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { BackgroundService } from '../service/BackgroundService';

const DOMAIN: number = 0x0001;
const TAG: string = 'ClipBridge';

export default class EntryAbility extends UIAbility {
  private backgroundService: BackgroundService = new BackgroundService();

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(
        ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET
      );
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }

    // 初始化 Preferences 持久化工具
    PreferencesUtil.init(this.context);

    // 初始化后台服务
    this.backgroundService.setContext(this.context);

    hilog.info(DOMAIN, TAG, 'EntryAbility onCreate, Preferences and BackgroundService initialized');
  }

  onDestroy(): void {
    // 停止前台通知
    this.backgroundService.stopForegroundNotification();
    hilog.info(DOMAIN, TAG, 'EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onForeground');
    // 回到前台时停止前台通知（可选：保留通知让用户知道服务仍在运行）
    // this.backgroundService.stopForegroundNotification();
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onBackground');
    // 退到后台时启动前台通知和长时任务
    this.backgroundService.startForegroundNotification();
    this.backgroundService.requestLongTermTask();
  }
}
