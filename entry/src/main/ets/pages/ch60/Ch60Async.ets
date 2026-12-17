import { router } from '@kit.ArkUI'
import { hiTraceMeter } from '@kit.PerformanceAnalysisKit'

// Async trace: taskId distinguishes concurrent tasks with the same name.
// traceByValue records an integer counter that Profiler renders as a chart.
@Entry
@Component
struct Ch60Async {
  @State private tasks: string[] = []
  @State private counter: number = 0
  @State private status: string = 'idle'
  private taskSeq: number = 0

  private fireAsync(): void {
    this.taskSeq += 1
    const id: number = this.taskSeq
    const level = hiTraceMeter.HiTraceOutputLevel.CRITICAL
    hiTraceMeter.startAsyncTrace(level, 'cc_async_fetch', id, 'net', 'id=' + id)
    this.tasks = this.tasks.concat(['START #' + id + ' @' + Date.now()])
    this.status = 'task #' + id + ' started'
    setTimeout(() => {
      hiTraceMeter.finishAsyncTrace(level, 'cc_async_fetch', id)
      this.tasks = this.tasks.concat(['FINISH #' + id + ' @' + Date.now()])
      this.status = 'task #' + id + ' finished'
    }, 300 + id * 100)
  }

  private bumpCounter(): void {
    this.counter += 1
    const level = hiTraceMeter.HiTraceOutputLevel.CRITICAL
    hiTraceMeter.traceByValue(level, 'cc_events', this.counter)
    this.status = 'counter -> ' + this.counter
  }

  build() {
    Column() {
      Text('异步打点：taskId 并发 + 计数')
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 4 })

      Text(this.status)
        .fontSize(13)
        .fontColor('#666')
        .margin({ bottom: 8 })

      Row({ space: 8 }) {
        Button('发起异步任务')
          .fontSize(14)
          .backgroundColor('#1565C0')
          .onClick(() => this.fireAsync())
        Button('计数 +1')
          .fontSize(14)
          .backgroundColor('#7B1FA2')
          .onClick(() => this.bumpCounter())
      }
      .width('92%')

      Text('counter = ' + this.counter + ' · 已发起 ' + this.taskSeq + ' 个任务')
        .fontSize(14)
        .margin({ top: 12 })

      Column({ space: 4 }) {
        ForEach(this.tasks, (item: string) => {
          Text(item).fontSize(12).fontColor('#444')
        }, (item: string) => item)
      }
      .width('92%')
      .padding(12)
      .backgroundColor('#F5F5F5')
      .borderRadius(8)
      .margin({ top: 6 })

      Text('同名异步任务并发时必须给不同 taskId，否则 Profiler 无法区分；finish 时 name / taskId / level 都要对得上。')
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
