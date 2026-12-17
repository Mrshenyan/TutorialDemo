import { router } from '@kit.ArkUI'
import { hiTraceMeter } from '@kit.PerformanceAnalysisKit'

// Synchronous trace: startSyncTrace / finishSyncTrace must share the same
// output level, and the work between them runs on the calling thread.
@Entry
@Component
struct Ch60Sync {
  @State private captureOn: boolean = false
  @State private cost: number = 0
  @State private status: string = 'not run yet'
  @State private runCount: number = 0

  aboutToAppear(): void {
    this.captureOn = hiTraceMeter.isTraceEnabled()
  }

  private heavySort(n: number): void {
    const arr: number[] = []
    for (let i = 0; i < n; i++) {
      arr.push((i * 7919) % n)
    }
    arr.sort((a: number, b: number) => a - b)
  }

  private runTraced(): void {
    const level = hiTraceMeter.HiTraceOutputLevel.CRITICAL
    hiTraceMeter.startSyncTrace(level, 'cc_sort_demo', 'n=20000,runs=' + this.runCount)
    const t0: number = Date.now()
    this.heavySort(20000)
    this.cost = Date.now() - t0
    hiTraceMeter.finishSyncTrace(level)
    this.runCount += 1
    this.status = 'sync trace BEGIN/FINISH emitted'
  }

  private runPlain(): void {
    const t0: number = Date.now()
    this.heavySort(20000)
    this.cost = Date.now() - t0
    this.status = 'plain run, no trace markers'
  }

  build() {
    Column() {
      Text('同步打点：startSyncTrace / finishSyncTrace')
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 4 })

      Text('采集开关：' + (this.captureOn ? 'ON' : 'OFF') + '（isTraceEnabled）')
        .fontSize(13)
        .fontColor(this.captureOn ? '#2E7D32' : '#999')
        .margin({ bottom: 8 })

      Column({ space: 6 }) {
        Text('本次耗时：' + this.cost + ' ms').fontSize(15)
        Text(this.status).fontSize(13).fontColor('#666')
        Text('累计打点次数：' + this.runCount).fontSize(13).fontColor('#666')
      }
      .width('92%')
      .padding(14)
      .backgroundColor('#F5F5F5')
      .borderRadius(8)

      Button('运行：带 trace 打点的排序')
        .width('92%')
        .margin({ top: 14 })
        .backgroundColor('#1565C0')
        .onClick(() => this.runTraced())

      Button('运行：不打点的排序（对照）')
        .width('92%')
        .margin({ top: 8 })
        .backgroundColor('#888')
        .onClick(() => this.runPlain())

      Text('关键约束：finishSyncTrace 的 level 必须与 start 一致；name 不能含竖线 |；单条 trace 记录上限 512 字符。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')
        .margin({ top: 12 })

      Text('想让打点真正落盘：先执行 hdc shell hitrace --trace_begin -t 20 app ark ace，再点按钮，最后 --trace_finish -o /data/local/tmp/ch60.trace。不带 category 时 tag 为空，打点不会写盘。')
        .fontSize(12)
        .fontColor('#317af7')
        .width('92%')
        .margin({ top: 8 })

      Button('返回')
        .width('92%')
        .margin({ top: 14 })
        .onClick(() => router.back())
    }
    .width('100%')
    .height('100%')
    .padding(16)
  }
}
