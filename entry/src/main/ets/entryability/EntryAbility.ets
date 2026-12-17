import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { uiAppearance, window } from '@kit.ArkUI';
import { deferredLink } from '@kit.AppLinkingKit';
import { emitter } from '@kit.BasicServicesKit';
import resourceManager from '@ohos.resourceManager';
import { Ch50Trace } from '../pages/ch50data/Ch50Trace';
import { CH63_OPEN_EVENT, Ch63LinkResult, parseLink } from '../pages/ch63/Ch63LinkParser';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  // ch39: the launching Want comes from the INHERITED UIAbility.launchWant (populated by the
  // framework). NEVER redeclare it with a `new Want()` field initializer: the native Want class
  // (@ohos:app.ability.Want) is not constructible on every system image (the local emulator
  // 6.1.0.126 fails to load it), and a throwing field initializer kills the whole Ability at
  // construction -> white screen + "starting ability time out".
  private mainWindowStage?: window.WindowStage;
  // ch63: deferredLink.popDeferredLink() is deliberately called only once per ability instance.
  private deferredChecked: boolean = false;

  // ch63: parse the incoming Want.uri into an allow-listed page target.
  private resolveAppLink(want: Want): Ch63LinkResult {
    const raw: string = typeof want.uri === 'string' ? want.uri : '';
    return parseLink(raw);
  }

  // ch63: publish every parsed link into AppStorage so the target page can read it
  // even when the link arrived through a cold start and loadContent skipped the home page.
  private publishAppLink(result: Ch63LinkResult): void {
    if (result.target.length === 0) {
      return;
    }
    AppStorage.setOrCreate('ch63.link.target', result.target);
    AppStorage.setOrCreate('ch63.link.raw', result.raw);
    AppStorage.setOrCreate('ch63.link.source', result.source);
    AppStorage.setOrCreate('ch63.link.params', result.params);
  }

  // ch63: App Linking deferred links survive a 10-minute install window and can be
  // popped exactly once. If there was no direct Want.uri, fall back to that cached link.
  private consumeDeferredLink(): void {
    if (this.deferredChecked) {
      return;
    }
    this.deferredChecked = true;
    deferredLink.popDeferredLink().then((raw: string) => {
      if (raw.length === 0) {
        return;
      }
      const result: Ch63LinkResult = parseLink(raw);
      if (result.target.length === 0) {
        return;
      }
      this.publishAppLink(result);
      // The home page (or any live page subscribing to this event) will route it.
      emitter.emit<Ch63LinkResult>(CH63_OPEN_EVENT, { data: result });
    }).catch((e: Error) => {
      hilog.error(DOMAIN, 'testTag', 'deferredLink.popDeferredLink failed: %{public}s', JSON.stringify(e));
    });
  }

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    // ch50: milestone for the startup timeline (main thread, before any window).
    Ch50Trace.tAbilityCreate = Date.now();
    this.launchWant = want;
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  // Push the CURRENT system configuration into AppStorage under app-owned keys, so pages can
  // read them live via @StorageProp. We use OUR OWN keys (sys.colorMode / sys.fontSizeScale)
  // instead of Environment's colorMode/fontScale, because on HarmonyOS 5 (API 12+) Environment's
  // colorMode/fontScale do NOT sync back to AppStorage when system settings change (a known
  // framework behavior — only languageCode/fontWeightScale follow). See ch33 Environment demo.
  private syncSystemConfig(): void {
    // colorMode: resourceManager.Configuration HAS colorMode (since API 12).
    try {
      const cfg: resourceManager.Configuration = this.context.resourceManager.getConfigurationSync();
      AppStorage.setOrCreate('sys.colorMode', cfg.colorMode ?? ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'syncSystemConfig colorMode failed: %{public}s', JSON.stringify(e));
    }
    // fontScale: resourceManager.Configuration has NO font field. The system font scale must come
    // from uiAppearance.getFontScale() (since API 20). Project target is API 24, so it is available.
    try {
      AppStorage.setOrCreate('sys.fontSizeScale', uiAppearance.getFontScale());
    } catch (e) {
      hilog.error(DOMAIN, 'testTag', 'syncSystemConfig fontScale failed: %{public}s', JSON.stringify(e));
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');
    // ch50: the content is not loaded yet — this is the last milestone before a
    // frame can be produced.
    Ch50Trace.tWindowStage = Date.now();

    // ① Sync system config once at startup so the first page already shows the real mode/scale.
    this.syncSystemConfig();

    // ② Environment is still usable, but it only provides a READ-ONLY SNAPSHOT: on HarmonyOS 5,
    //    its colorMode/fontScale do NOT follow live system-setting changes (verified on the
    //    Huawei dev forum — languageCode/fontWeightScale DO follow). Kept here only for contrast
    //    teaching; for live updates use onConfigurationUpdate below.
    Environment.envProp('colorMode', 1);   // default light if system value unavailable
    Environment.envProp('fontScale', 1.0); // system font scale (e.g. 1.0 / 1.5)

    // ③ ch39: deep-link from a notification tap. If the launching Want carries `notifyTarget`
    //    (set by a notification's WantAgent), load that page instead of the home Index.
    //    ch63: an App Linking Want.uri takes priority and is published to AppStorage before
    //    the target page is created, so the page can read its parameters in aboutToAppear.
    this.mainWindowStage = windowStage;
    const appLink: Ch63LinkResult = this.resolveAppLink(this.launchWant);
    this.publishAppLink(appLink);
    const target: string | undefined = appLink.target.length > 0 ? appLink.target : this.resolveNotifyTarget();
    windowStage.loadContent(target ?? 'pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', '%{public}s', 'Succeeded in loading the content.');
    });

    // ch63: safely attempt the one-shot deferred link even when there was no direct Want.uri.
    this.consumeDeferredLink();
  }

  // ch39: read the `notifyTarget` page path from the launching Want, allowing only known pages.
  private resolveNotifyTarget(): string | undefined {
    const raw: Object | undefined = this.launchWant?.parameters?.['notifyTarget'];
    const allowed: string[] = ['pages/ch39/Ch39NotifyTarget'];
    if (typeof raw === 'string' && allowed.includes(raw)) {
      return raw;
    }
    return undefined;
  }

  // ch39: when the app is already running and the user taps a notification, re-route to the target.
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.launchWant = want;
    // ch63: a warm start must NOT call loadContent — that would reset the whole
    // router stack. Publish the link and notify live pages through emitter instead.
    const appLink: Ch63LinkResult = this.resolveAppLink(want);
    if (appLink.target.length > 0) {
      this.publishAppLink(appLink);
      emitter.emit<Ch63LinkResult>(CH63_OPEN_EVENT, { data: appLink });
      return;
    }
    // ch39: notification taps keep the original loadContent behavior for compatibility.
    const target: string | undefined = this.resolveNotifyTarget();
    if (target && this.mainWindowStage) {
      this.mainWindowStage.loadContent(target);
    }
  }

  // ③ Live system-configuration callback — the AUTHORITATIVE way to follow dark-mode / font-scale
  //    changes. Fires when the user toggles dark mode or changes font size in system Settings.
  onConfigurationUpdate(newConfig: Configuration): void {
    AppStorage.setOrCreate('sys.colorMode', newConfig.colorMode ?? ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
    AppStorage.setOrCreate('sys.fontSizeScale', newConfig.fontSizeScale ?? 1.0);
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
