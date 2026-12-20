import { router, window, display } from '@kit.ArkUI'

// Window listener demo. windowSizeChange fires on every size step, so raw
// values must be quantized into breakpoint buckets before writing @State.
@Entry
@Component
struct Ch61Window {
  @State private vpWidth: number = 0
  @State private vpHeight: number = 0
  @State private pxWidth: number = 0
  @State private densityDPI: number = 0
  @State private rotation: number = 0
  @State private rawCount: number = 0
  @State private bucketWrites: number = 0
  @State private bucket: string = '-'
  @State private logs: string[] = []
  private lastBucket: string = ''
  private rawTotal: number = 0
  private win: window.Window | null = null
  private sizeCb: (size: window.Size) => void = (size: window.Size) => {}
  private displayCb: (displayId: number) => void = (displayId: number) => {}

  aboutToAppear(): void {
    this.refreshDisplay()
    this.init()
    try {
      this.displayCb = (displayId: number) => {
        this.refreshDisplay()
        this.appendLog('display change id=' + displayId)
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
      // windowRect is in px; the size callback below reports vp.
      this.pxWidth = win.getWindowProperties().windowRect.width
      this.sizeCb = (size: window.Size) => {
        // Counting is instrumentation only; it must stay off the render path.
        this.rawTotal += 1
        const b: string = this.toBucket(size.width)
        if (b !== this.lastBucket) {
          this.lastBucket = b
          this.bucket = b
          this.bucketWrites += 1
          // Correct path: all layout state updates are batched at the bucket edge.
          this.rawCount = this.rawTotal
          this.vpWidth = size.width
          this.vpHeight = size.height
          this.pxWidth = Math.round(size.width * this.density())
          this.appendLog('bucket=' + b + ' w=' + Math.round(size.width) + 'vp')
        }
      }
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

  private toBucket(w: number): string {
    if (w < 320) {
      return 'xs'
    }
    if (w < 600) {
      return 'sm'
    }
    if (w < 840) {
      return 'md'
    }
    return 'lg'
  }

  private appendLog(line: string): void {
    const time: string = new Date().toLocaleTimeString()
    this.logs = this.logs.concat([time + '  ' + line])
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('窗口监听：每像素回调 vs 断点桶降频')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 2 })

        Text('拖动窗口或分屏时，windowSizeChange 每一步像素变化都会回调。把原始宽度直接写进 @State，会让整页在那几毫秒里重建几十次。')
          .fontSize(12)
          .fontColor('#666')
          .width('92%')

        Row({ space: 12 }) {
          Column({ space: 6 }) {
            Text('错误写法').fontSize(13).fontColor('#C62828').fontWeight(FontWeight.Bold)
            Text('@State w = size.width').fontSize(12).fontColor('#666')
            Text('写入 ' + this.rawCount + ' 次').fontSize(20).fontColor('#C62828').fontWeight(FontWeight.Bold)
            Text('回调数与写入数 1:1').fontSize(11).fontColor('#999')
          }
          .width('46%')
          .padding(12)
          .backgroundColor('#FFEBEE')
          .borderRadius(8)

          Column({ space: 6 }) {
            Text('正确写法').fontSize(13).fontColor('#2E7D32').fontWeight(FontWeight.Bold)
            Text('先算 bucket，变了再写').fontSize(12).fontColor('#666')
            Text('写入 ' + this.bucketWrites + ' 次').fontSize(20).fontColor('#2E7D32').fontWeight(FontWeight.Bold)
            Text('当前桶 ' + this.bucket).fontSize(11).fontColor('#999')
          }
          .width('46%')
          .padding(12)
          .backgroundColor('#E8F5E9')
          .borderRadius(8)
        }
        .width('92%')
        .margin({ top: 6 })

        Text('实时数值').fontSize(14).fontWeight(FontWeight.Medium).margin({ top: 6 })

        Column({ space: 4 }) {
          Text('回调宽度（vp）：' + Math.round(this.vpWidth) + ' × ' + Math.round(this.vpHeight))
          Text('windowRect（px）：' + Math.round(this.pxWidth))
          Text('densityDPI：' + this.densityDPI + '  → density = ' + this.density().toFixed(2))
          Text('Display.rotation：' + this.rotation + '°')
          Text('px2vp(windowRect) = ' + Math.round(px2vp(this.pxWidth)) + 'vp')
          Text('vp2px(callback) = ' + Math.round(vp2px(this.vpWidth)) + 'px')
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)

        Text('注意：getWindowProperties().windowRect 是 px，size.width 是 vp。两者不能直接比大小，先 px2vp 或 vp2px 统一单位。density 在折叠屏展开/旋转后可能变化，回调里别把 3 当常量写死。')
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
