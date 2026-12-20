import { accessibility } from '@kit.AccessibilityKit'
import { router } from '@kit.ArkUI'

// Chapter 62 §2: focus follows the component tree, not the visual layout.
// This page also probes the on-device accessibility state; an app can READ it,
// but it cannot turn a screen reader on by itself.
@Entry
@Component
struct Ch62Focus {
  @State a11yOn: boolean = false
  @State readerOn: boolean = false
  @State extCount: number = 0
  @State extNames: string = '无'
  @State logs: string = '（暂无状态变化）'
  @State focusName: string = '尚未聚焦'

  // Named callback so off() can remove exactly the same reference.
  private a11yStateCb: (enabled: boolean) => void = (enabled: boolean): void => {
    this.a11yOn = enabled
    this.logs = 'accessibilityStateChange=' + enabled
  }

  aboutToAppear(): void {
    this.refreshState()
    accessibility.on('accessibilityStateChange', this.a11yStateCb)
  }

  aboutToDisappear(): void {
    accessibility.off('accessibilityStateChange', this.a11yStateCb)
  }

  private refreshState(): void {
    try {
      this.a11yOn = accessibility.isOpenAccessibilitySync()
    } catch (e) {
      this.a11yOn = false
    }
    try {
      this.readerOn = accessibility.isScreenReaderOpenSync()
    } catch (e) {
      this.readerOn = false
    }
    try {
      const list = accessibility.getAccessibilityExtensionListSync('all', 'enable')
      const names: string[] = []
      for (let i = 0; i < list.length; i++) {
        names.push(list[i].name)
      }
      this.extCount = list.length
      this.extNames = names.length > 0 ? names.join(' / ') : '无'
    } catch (e) {
      this.extCount = 0
      this.extNames = '查询失败'
    }
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('② 焦点顺序与读屏状态')
          .fontSize(19).fontWeight(FontWeight.Bold).margin({ top: 16 })

        Text('焦点按组件树遍历，不按眼睛看到的左右上下。 Tab 键顺序由 tabIndex 决定，stateStyles 的 focused 分支只负责"看得见"，不会改变焦点走向。')
          .fontSize(13).fontColor('#666').width('92%')

        Text('A · 视觉顺序 C→A→B，焦点顺序 A→B→C')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 4 })

        Row({ space: 8 }) {
          Button('C · tabIndex=3').fontSize(12).layoutWeight(1).tabIndex(3)
            .stateStyles({ focused: { .backgroundColor('#7B1FA2').borderWidth(3).borderColor('#FFC107') } })
            .onFocus(() => { this.focusName = 'C（最后一位）' })
          Button('A · tabIndex=1').fontSize(12).layoutWeight(1).tabIndex(1)
            .stateStyles({ focused: { .backgroundColor('#1565C0').borderWidth(3).borderColor('#FFC107') } })
            .onFocus(() => { this.focusName = 'A（第一位）' })
          Button('B · tabIndex=2').fontSize(12).layoutWeight(1).tabIndex(2)
            .stateStyles({ focused: { .backgroundColor('#2E7D32').borderWidth(3).borderColor('#FFC107') } })
            .onFocus(() => { this.focusName = 'B（第二位）' })
        }
        .width('92%')

        Text('当前焦点：' + this.focusName + '（接键盘或外接设备 Tab 验证）')
          .fontSize(13).fontColor('#1565C0').width('92%')

        Text('B · 看起来能点，键盘却到不了')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Row({ space: 8 }) {
          Button('真按钮 · 可 Tab').fontSize(13).layoutWeight(1)
            .onFocus(() => { this.focusName = '真按钮' })
          Text('假按钮 · focusable(false)').fontSize(13).layoutWeight(1)
            .textAlign(TextAlign.Center).padding(10)
            .backgroundColor('#E0E0E0').borderRadius(8)
            .focusable(false)
        }
        .width('92%')
        Text('假按钮只是画成按钮的样子，focusable(false) 后键盘和读屏都不会停在上面。')
          .fontSize(12).fontColor('#888').width('92%')

        Text('C · 读屏状态：只能检测，不能代劳打开')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Column({ space: 6 }) {
          Text('isOpenAccessibilitySync()：' + (this.a11yOn ? 'ON' : 'OFF'))
            .fontSize(14).fontColor(this.a11yOn ? '#2E7D32' : '#C62828')
          Text('isScreenReaderOpenSync()：' + (this.readerOn ? 'ON' : 'OFF'))
            .fontSize(14).fontColor(this.readerOn ? '#2E7D32' : '#C62828')
          Text('getAccessibilityExtensionListSync(all, enable)：' + this.extCount + ' 个')
            .fontSize(13).fontColor('#666')
          Text('已启用扩展：' + this.extNames).fontSize(12).fontColor('#666')
          Text('状态回调：' + this.logs).fontSize(12).fontColor('#666')
        }
        .width('92%').padding(12).backgroundColor('#F5F5F5').borderRadius(8)

        Button('重新读取状态').width('92%').fontSize(14).margin({ top: 8 })
          .onClick(() => this.refreshState())

        Text('去系统设置开启读屏后回到本页，状态会变；on("accessibilityStateChange") 只推送变化，不补发历史，所以进页面先主动读一次。')
          .fontSize(12).fontColor('#888').width('92%')

        Text('AccessibilityExtensionAbility 需要用户手动启用，且 onConnect/onDisconnect/onAccessibilityEvent/onKeyEvent 自 API 12 起已 deprecated；应用自己启动扩展会拿到 9300003。')
          .fontSize(12).fontColor('#888').width('92%')

        Button('返回').width('92%').margin({ top: 12 }).onClick(() => router.back())
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }
}
