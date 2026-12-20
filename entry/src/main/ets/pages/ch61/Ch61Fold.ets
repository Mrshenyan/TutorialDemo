import { router, display } from '@kit.ArkUI'

// Probe with its own local state. Visibility keeps it alive; conditional
// rendering destroys it, so the hit counter is the visible proof.
@Component
struct StateProbe {
  @State private hits: number = 0
  label: string = ''

  build() {
    Column({ space: 4 }) {
      Text(this.label + ' hits=' + this.hits)
        .fontSize(12)
      Button('+1')
        .fontSize(12)
        .width('70%')
        .onClick(() => {
          this.hits += 1
        })
    }
  }
}

// Foldable demo: fold status is a width jump plus a configuration change.
// Real fold hardware is required for live callbacks; a manual button is provided.
@Entry
@Component
struct Ch61Fold {
  @State private foldable: boolean = false
  @State private foldStatus: string = '-'
  @State private foldMode: string = '-'
  @State private foldAngle: string = '-'
  @State private angleApi: string = 'not checked'
  @State private logs: string[] = []
  @State private epoch: number = 0
  private statusCb: (status: display.FoldStatus) => void = (status: display.FoldStatus) => {}
  private modeCb: (mode: display.FoldDisplayMode) => void = (mode: display.FoldDisplayMode) => {}
  private angleCb: (angles: Array<number>) => void = (angles: Array<number>) => {}
  private displayCb: (displayId: number) => void = (displayId: number) => {}

  aboutToAppear(): void {
    try {
      this.foldable = display.isFoldable()
      this.foldStatus = this.statusText(display.getFoldStatus())
      this.foldMode = this.modeText(display.getFoldDisplayMode())
    } catch (e) {
      this.foldable = false
      this.appendLog('fold query unsupported')
    }
    this.register()
  }

  aboutToDisappear(): void {
    try {
      display.off('foldStatusChange', this.statusCb)
      display.off('foldDisplayModeChange', this.modeCb)
      if (this.angleApi.indexOf('registered') === 0) {
        display.off('foldAngleChange', this.angleCb)
      }
      display.off('change', this.displayCb)
    } catch (e) {
      // Ignore cleanup failure on emulator.
    }
  }

  private register(): void {
    try {
      this.statusCb = (status: display.FoldStatus) => {
        this.foldStatus = this.statusText(status)
        this.epoch += 1
        this.appendLog('foldStatus=' + this.foldStatus + ' epoch=' + this.epoch)
      }
      display.on('foldStatusChange', this.statusCb)

      this.modeCb = (mode: display.FoldDisplayMode) => {
        this.foldMode = this.modeText(mode)
        this.appendLog('foldMode=' + this.foldMode)
      }
      display.on('foldDisplayModeChange', this.modeCb)

      // foldAngleChange is API 12+ and reports an array of hinge angles.
      this.angleCb = (angles: Array<number>) => {
        let text: string = ''
        for (let i = 0; i < angles.length; i++) {
          if (i > 0) {
            text = text + ', '
          }
          text = text + Math.round(angles[i]).toString()
        }
        this.foldAngle = '[' + text + ']'
        this.appendLog('foldAngle=' + this.foldAngle)
      }
      display.on('foldAngleChange', this.angleCb)
      this.angleApi = 'registered (API 12+)'

      this.displayCb = (displayId: number) => {
        this.appendLog('display change id=' + displayId)
      }
      display.on('change', this.displayCb)
    } catch (e) {
      this.angleApi = 'partially unsupported on this device'
      this.appendLog('fold listener registration partial')
    }
  }

  private statusText(s: display.FoldStatus): string {
    if (s === display.FoldStatus.FOLD_STATUS_EXPANDED) {
      return '展开 EXPANDED'
    }
    if (s === display.FoldStatus.FOLD_STATUS_FOLDED) {
      return '折叠 FOLDED'
    }
    if (s === display.FoldStatus.FOLD_STATUS_HALF_FOLDED) {
      return '半折 HALF_FOLDED'
    }
    return '未知'
  }

  private modeText(m: display.FoldDisplayMode): string {
    if (m === display.FoldDisplayMode.FOLD_DISPLAY_MODE_FULL) {
      return '全屏 FULL'
    }
    if (m === display.FoldDisplayMode.FOLD_DISPLAY_MODE_MAIN) {
      return '主屏 MAIN'
    }
    if (m === display.FoldDisplayMode.FOLD_DISPLAY_MODE_SUB) {
      return '副屏 SUB'
    }
    if (m === display.FoldDisplayMode.FOLD_DISPLAY_MODE_COORDINATION) {
      return '协同 COORDINATION'
    }
    return '未知'
  }

  private appendLog(line: string): void {
    const time: string = new Date().toLocaleTimeString()
    this.logs = this.logs.concat([time + '  ' + line])
  }

  private simulate(): void {
    this.epoch += 1
    this.appendLog('manual simulate epoch=' + this.epoch)
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('折叠屏：宽度突变 + 配置变更')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 2 })

        Text('折叠不是单纯的 resize：窗口宽度跳变的同时，display 配置也变了。布局要重算，但用户的输入状态不该跟着丢。')
          .fontSize(12)
          .fontColor('#666')
          .width('92%')

        Column({ space: 4 }) {
          Text('isFoldable：' + (this.foldable ? 'true' : 'false（模拟器降级）'))
          Text('FoldStatus：' + this.foldStatus)
          Text('FoldDisplayMode：' + this.foldMode)
          Text('FoldAngle：' + this.foldAngle + '  |  ' + this.angleApi)
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)

        if (!this.foldable) {
          Column({ space: 4 }) {
            Text('当前设备不支持折叠 / 模拟器降级')
              .fontSize(13)
              .fontColor('#EF6C00')
              .fontWeight(FontWeight.Medium)
            Text('真机折叠屏才会收到 foldStatusChange / foldAngleChange。模拟器上用下方按钮手动模拟一次配置变更，观察右侧组件被重建。')
              .fontSize(11)
              .fontColor('#888')
          }
          .width('92%')
          .padding(10)
          .backgroundColor('#FFF8E1')
          .borderRadius(8)
        }

        Text('状态保留对照：先各点一次 +1，再触发折叠')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .margin({ top: 6 })

        Row({ space: 12 }) {
          Column({ space: 6 }) {
            Text('常驻（key 不变）').fontSize(12).fontColor('#2E7D32').fontWeight(FontWeight.Bold)
            Text('visibility 切换，不销毁').fontSize(10).fontColor('#888')
            StateProbe({ label: 'A' })
          }
          .width('46%')
          .padding(10)
          .backgroundColor('#E8F5E9')
          .borderRadius(8)

          Column({ space: 6 }) {
            Text('条件渲染（重建）').fontSize(12).fontColor('#C62828').fontWeight(FontWeight.Bold)
            Text('if 分支随 epoch 切换，状态清零').fontSize(10).fontColor('#888')
            if (this.epoch % 2 === 0) {
              StateProbe({ label: 'B' })
            } else {
              Text('B 已销毁，下次回到分支会重新创建')
                .fontSize(11)
                .fontColor('#999')
            }
          }
          .width('46%')
          .padding(10)
          .backgroundColor('#FFEBEE')
          .borderRadius(8)
        }
        .width('92%')

        Button('模拟折叠（切换配置）')
          .width('92%')
          .margin({ top: 10 })
          .backgroundColor('#EF6C00')
          .onClick(() => this.simulate())

        Text('策略：折叠态本身不要放进会影响节点身份的 key。需要保留的输入、滚动位置、展开状态，提升到父组件 @State / @StorageLink 或持久化；只有真正随屏幕形态改变的分支才用 if 重建。')
          .fontSize(12)
          .fontColor('#317af7')
          .width('92%')
          .margin({ top: 6 })

        Text('事件记录').fontSize(14).fontWeight(FontWeight.Medium).margin({ top: 6 })
        Column({ space: 4 }) {
          ForEach(this.logs, (item: string) => {
            Text(item).fontSize(12).fontColor('#444')
          }, (item: string) => item)
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#FAFAFA')
        .borderRadius(8)

        Button('返回')
          .width('92%')
          .margin({ top: 14 })
          .onClick(() => router.back())
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
  }
}
