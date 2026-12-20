import { router, window, display } from '@kit.ArkUI'

// px/vp and rotation pitfalls. windowRect is px, size callback is vp, and
// px2vp/vp2px perform the density-aware conversion that raw math misses.
@Entry
@Component
struct Ch61Pitfall {
  @State private pxWidth: number = 0
  @State private vpWidth: number = 0
  @State private densityDPI: number = 0
  @State private rotation: number = 0
  @State private logs: string[] = []
  private win: window.Window | null = null
  private sizeCb: (size: window.Size) => void = (size: window.Size) => {}
  private displayCb: (displayId: number) => void = (displayId: number) => {}

  aboutToAppear(): void {
    this.refreshDisplay()
    this.init()
    try {
      this.displayCb = (displayId: number) => {
        this.refreshDisplay()
        this.appendLog('display change id=' + displayId + ' rotation=' + this.rotation)
      }
      display.on('change', this.displayCb)
    } catch (e) {
      this.appendLog('display.on(change) unsupported')
    }
  }

  aboutToDisappear(): void {
    try {
      if (this.win !== null) {
        this.win.off('windowSizeChange', this.sizeCb)
      }
      display.off('change', this.displayCb)
    } catch (e) {
      // Ignore cleanup failure on emulator.
    }
    this.win = null
  }

  private async init(): Promise<void> {
    try {
      const win: window.Window = await window.getLastWindow(getContext())
      this.win = win
      this.pxWidth = win.getWindowProperties().windowRect.width
      this.sizeCb = (size: window.Size) => {
        // Compare in px to avoid a @State write for sub-pixel noise.
        const px: number = Math.round(vp2px(size.width))
        if (px !== Math.round(this.pxWidth)) {
          this.vpWidth = size.width
          this.pxWidth = px
        }
      }
      this.vpWidth = px2vp(this.pxWidth)
      win.on('windowSizeChange', this.sizeCb)
      this.appendLog('windowSizeChange registered')
    } catch (e) {
      this.appendLog('getLastWindow failed')
    }
  }

  private density(): number {
    return this.densityDPI > 0 ? this.densityDPI / 160 : 3
  }

  private refreshDisplay(): void {
    try {
      const disp = display.getDefaultDisplaySync()
      this.densityDPI = disp.densityDPI
      this.rotation = disp.rotation
    } catch (e) {
      this.appendLog('getDefaultDisplaySync failed')
    }
  }

  private appendLog(line: string): void {
    const time: string = new Date().toLocaleTimeString()
    this.logs = this.logs.concat([time + '  ' + line])
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('踩坑：px / vp、density 与旋转')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 2 })

        Text('windowRect.width 给的是物理像素，windowSizeChange 给的是 vp。density = densityDPI / 160，两个单位混用会让布局在 3 倍屏上宽出三倍。')
          .fontSize(12)
          .fontColor('#666')
          .width('92%')

        Column({ space: 4 }) {
          Text('windowRect.width（px）：' + Math.round(this.pxWidth))
          Text('size.width（vp）：' + Math.round(this.vpWidth))
          Text('densityDPI：' + this.densityDPI + '  → density = ' + this.density().toFixed(2))
          Text('Display.rotation：' + this.rotation + '°')
          Text('px2vp(pxWidth) = ' + Math.round(px2vp(this.pxWidth)) + 'vp')
          Text('vp2px(vpWidth) = ' + Math.round(vp2px(this.vpWidth)) + 'px')
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)

        Text('同一段 120px，直接当 vp 用 vs 先 px2vp')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .margin({ top: 6 })

        Column({ space: 8 }) {
          Row({ space: 8 }) {
            Text('错误').fontSize(12).fontColor('#C62828').width(40)
            Text('width(120) 当 vp')
              .fontSize(11)
              .fontColor('#FFFFFF')
              .width(120)
              .height(32)
              .textAlign(TextAlign.Center)
              .backgroundColor('#C62828')
              .borderRadius(4)
            Text('在 3 倍屏上相当于 360px').fontSize(11).fontColor('#999')
          }
          Row({ space: 8 }) {
            Text('正确').fontSize(12).fontColor('#2E7D32').width(40)
            Text('width(px2vp(120))')
              .fontSize(11)
              .fontColor('#FFFFFF')
              .width(px2vp(120))
              .height(32)
              .textAlign(TextAlign.Center)
              .backgroundColor('#2E7D32')
              .borderRadius(4)
            Text('约 40vp → 120px').fontSize(11).fontColor('#999')
          }
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#FAFAFA')
        .borderRadius(8)

        Text('旋转坑：横竖屏切换时 Display.rotation 变为 90/270，windowRect 的宽高互换，但 densityDPI 通常不变。别缓存 px 值当布局宽度，也别用固定的 3 去除——用 px2vp / vp2px，它们内部读当前 density。')
          .fontSize(12)
          .fontColor('#317af7')
          .width('92%')
          .margin({ top: 6 })

        Text('折叠屏还有第二层：展开后显示区域变大，部分设备的 density 也会调整。所以 densityDPI 要在 display.on("change") 里重新读，而不是进页面读一次。')
          .fontSize(12)
          .fontColor('#666')
          .width('92%')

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
