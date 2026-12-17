import { router } from '@kit.ArkUI'
import { hiTraceMeter } from '@kit.PerformanceAnalysisKit'

// API 22: registerTraceListener notifies when trace capture is captureOn
// for this application. The callback fires immediately on registration,
// then whenever the capture status changes.
@Entry
@Component
struct Ch60Listener {
  @State private captureOn: boolean = false
  @State private logs: string[] = []
  @State private regResult: number = -99
  private cbIndex: number = -1

  aboutToAppear(): void {
    this.captureOn = hiTraceMeter.isTraceEnabled()
    const cb: (status: boolean) => void = (status: boolean) => {
      this.captureOn = status
      const time: string = new Date().toLocaleTimeString()
      this.logs = this.logs.concat([time + '  capture=' + status])
    }
    this.cbIndex = hiTraceMeter.registerTraceListener(cb)
    this.regResult = this.cbIndex
  }

  aboutToDisappear(): void {
    if (this.cbIndex >= 0) {
      hiTraceMeter.unregisterTraceListener(this.cbIndex)
      this.cbIndex = -1
    }
  }

  private refresh(): void {
    this.captureOn = hiTraceMeter.isTraceEnabled()
    const time: string = new Date().toLocaleTimeString()
    this.logs = this.logs.concat([time + '  manual check=' + this.captureOn])
  }

  private emit(): void {
    const level = hiTraceMeter.HiTraceOutputLevel.CRITICAL
    hiTraceMeter.startSyncTrace(level, 'cc_listener_probe', 'from=ch60')
    hiTraceMeter.finishSyncTrace(level)
    const time: string = new Date().toLocaleTimeString()
    this.logs = this.logs.concat([time + '  probe emitted'])
  }

  build() {
    Column() {
      Text('采集状态监听：registerTraceListener')
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 4 })

      Row() {
        Text('当前采集状态：')
          .fontSize(16)
        Text(this.captureOn ? 'ON' : 'OFF')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.captureOn ? '#2E7D32' : '#C62828')
      }
      .margin({ top: 6, bottom: 8 })

      Text('注册结果：' + this.regResult + '（>=0 表示成功，返回回调索引）')
        .fontSize(12)
        .fontColor('#666')

      Row({ space: 8 }) {
        Button('手动刷新状态')
          .fontSize(14)
          .onClick(() => this.refresh())
        Button('发一个探针打点')
          .fontSize(14)
          .onClick(() => this.emit())
      }
      .width('92%')
      .margin({ top: 10 })

      Text('事件记录')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .margin({ top: 14 })

      Column({ space: 4 }) {
        ForEach(this.logs, (item: string) => {
          Text(item).fontSize(12).fontColor('#444')
        }, (item: string) => item)
      }
      .width('92%')
      .padding(12)
      .backgroundColor('#F5F5F5')
      .borderRadius(8)
      .margin({ top: 6 })

      Text('实测：先在模拟器执行 hdc shell hitrace --trace_begin -t 20 app ark ace，本页状态会自动变 ON；执行 --trace_finish 后变 OFF。不带 category 打点不会写盘。回调里不要做耗时操作。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')
        .margin({ top: 12 })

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
