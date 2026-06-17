/**
 * Preferences 持久化工具类
 * 封装 @ohos.data.preferences，提供简化的键值存取接口
 */

import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Constants } from './Constants';

export class PreferencesUtil {
  private static pref: preferences.Preferences | null = null;
  private static context: common.Context | null = null;

  /**
   * 初始化（在 EntryAbility.onCreate 中调用一次）
   */
  static init(context: common.Context): void {
    PreferencesUtil.context = context;
  }

  /**
   * 获取 Preferences 实例（懒加载）
   */
  private static async getPref(): Promise<preferences.Preferences> {
    if (PreferencesUtil.pref !== null) {
      return PreferencesUtil.pref;
    }
    if (PreferencesUtil.context === null) {
      throw new Error('PreferencesUtil not initialized');
    }
    PreferencesUtil.pref = await preferences.getPreferences(
      PreferencesUtil.context,
      Constants.PREF_NAME
    );
    return PreferencesUtil.pref;
  }

  /**
   * 保存字符串键值
   */
  static async setString(key: string, value: string): Promise<void> {
    let pref: preferences.Preferences = await PreferencesUtil.getPref();
    await pref.put(key, value);
    await pref.flush();
  }

  /**
   * 读取字符串键值
   */
  static async getString(key: string, defaultValue: string): Promise<string> {
    let pref: preferences.Preferences = await PreferencesUtil.getPref();
    let result: preferences.ValueType = await pref.get(key, defaultValue);
    return result as string;
  }

  /**
   * 保存布尔键值
   */
  static async setBoolean(key: string, value: boolean): Promise<void> {
    let pref: preferences.Preferences = await PreferencesUtil.getPref();
    await pref.put(key, value);
    await pref.flush();
  }

  /**
   * 读取布尔键值
   */
  static async getBoolean(key: string, defaultValue: boolean): Promise<boolean> {
    let pref: preferences.Preferences = await PreferencesUtil.getPref();
    let result: preferences.ValueType = await pref.get(key, defaultValue);
    return result as boolean;
  }

  /**
   * 保存数字键值
   */
  static async setNumber(key: string, value: number): Promise<void> {
    let pref: preferences.Preferences = await PreferencesUtil.getPref();
    await pref.put(key, value);
    await pref.flush();
  }

  /**
   * 读取数字键值
   */
  static async getNumber(key: string, defaultValue: number): Promise<number> {
    let pref: preferences.Preferences = await PreferencesUtil.getPref();
    let result: preferences.ValueType = await pref.get(key, defaultValue);
    return result as number;
  }

  /**
   * 删除键
   */
  static async delete(key: string): Promise<void> {
    let pref: preferences.Preferences = await PreferencesUtil.getPref();
    await pref.delete(key);
    await pref.flush();
  }
}
