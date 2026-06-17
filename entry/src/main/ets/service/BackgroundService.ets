/**
 * BackgroundService — 后台常驻服务
 * 管理前台通知和长时任务，保持 WebSocket 在后台活跃
 */

import { backgroundTaskManager } from '@kit.BackgroundTasksKit';
import { notificationManager } from '@kit.NotificationKit';
import { wantAgent, WantAgent, common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppText, AppTextMap, Language } from '../common/AppText';

const DOMAIN: number = 0x0001;
const TAG: string = 'BackgroundService';

/** 通知 ID */
const NOTIFICATION_ID: number = 1001;

export class BackgroundService {
  private context: common.Context | null = null;
  private language: Language = 'zh';
  private isRunning: boolean = false;

  /**
   * 设置上下文
   */
  setContext(context: common.Context): void {
    this.context = context;
  }

  /**
   * 设置语言
   */
  setLanguage(lang: Language): void {
    this.language = lang;
  }

  /**
   * 启动前台通知（显示后台服务正在运行）
   */
  async startForegroundNotification(): Promise<void> {
    if (this.isRunning) {
      return;
    }

    let t: AppTextMap = AppText.get(this.language);

    try {
      // 创建 WantAgent（点击通知返回应用）
      let wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [
          {
            bundleName: 'com.clipbridge.arkts',
            abilityName: 'EntryAbility'
          }
        ],
        operationType: wantAgent.OperationType.START_ABILITY,
        requestCode: 0,
        wantAgentFlags: [wantAgent.WantAgentFlags.CONSTANT_FLAG]
      };

      let wantAgentObj: WantAgent =
        await wantAgent.getWantAgent(wantAgentInfo);

      // 构建通知
      let notificationRequest: notificationManager.NotificationRequest = {
        id: NOTIFICATION_ID,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: t.backgroundNotification,
            text: t.backgroundNotificationText
          }
        },
        notificationSlotType: notificationManager.SlotType.SERVICE_INFORMATION,
        isOngoing: true, // 常驻通知，用户不可手动清除
        wantAgent: wantAgentObj
      };

      await notificationManager.publish(notificationRequest);
      this.isRunning = true;
      hilog.info(DOMAIN, TAG, 'Foreground notification started');
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to start notification: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 更新通知内容
   */
  async updateNotification(text: string): Promise<void> {
    if (!this.isRunning) {
      return;
    }

    let t: AppTextMap = AppText.get(this.language);

    try {
      let notificationRequest: notificationManager.NotificationRequest = {
        id: NOTIFICATION_ID,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: t.backgroundNotification,
            text: text
          }
        },
        notificationSlotType: notificationManager.SlotType.SERVICE_INFORMATION,
        isOngoing: true
      };

      await notificationManager.publish(notificationRequest);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to update notification');
    }
  }

  /**
   * 停止前台通知
   */
  async stopForegroundNotification(): Promise<void> {
    if (!this.isRunning) {
      return;
    }

    try {
      await notificationManager.cancel(NOTIFICATION_ID);
      this.isRunning = false;
      hilog.info(DOMAIN, TAG, 'Foreground notification stopped');
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to stop notification: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 申请长时任务（DATA_TRANSFER 类型）
   */
  requestLongTermTask(): void {
    try {
      let delayInfo: backgroundTaskManager.DelaySuspendInfo =
        backgroundTaskManager.requestSuspendDelay('clipboard_bridge', () => {
          hilog.warn(DOMAIN, TAG, 'Long-term task timeout warning');
        });
      hilog.info(DOMAIN, TAG, 'Long-term task requested, requestId: %{public}d', delayInfo.requestId);
    } catch (err) {
      hilog.error(DOMAIN, TAG, 'Failed to request long-term task: %{public}s', JSON.stringify(err));
    }
  }

  /**
   * 取消长时任务
   */
  cancelLongTermTask(): void {
    // Note: HarmonyOS 长时任务随应用进程结束自动取消
    hilog.info(DOMAIN, TAG, 'Long-term task cancelling');
  }

  /**
   * 是否正在运行
   */
  getIsRunning(): boolean {
    return this.isRunning;
  }
}
