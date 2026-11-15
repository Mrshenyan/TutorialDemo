// Chapter 52 §B: AsyncWork — heavy C++ task on a worker thread.
//
// The C side creates a Promise, queues an async work item, sleeps on the
// WORKER thread, then resolves back on the JS thread. From ArkTS it is just
// an ordinary Promise — await and go.
//
// Proof it is really off-thread: a 100 ms heartbeat keeps ticking while the
// native task sleeps for 2 s. If someone "optimizes" this into a synchronous
// sleep on the JS thread, the heartbeat flatlines (see ch50 for that story).
import testNapi from 'libentry.so'

@Entry
@Component
struct Ch52AsyncPage {
  @State ticks: number = 0
  @State log: string = '心跳跑着呢，点下面的按钮，C++ 会睡 2 秒'
  private timer: number = -1

  aboutToAppear(): void {
    this.timer = setInterval(() => {
      this.ticks++
    }, 100)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  private runHeavy(): void {
    const before: number = this.ticks
    this.log = '已提交，C++ 正在后台线程睡觉…'
    testNapi.heavyTask(2000).then((elapsed: number) => {
      const actual: number = this.ticks - before
      this.log = `C++ 实际睡了 ${Math.round(elapsed)} ms；这期间 ArkTS 心跳跳了 ${actual} 次（约 20 次是满的）——界面一次都没卡。`
    })
  }

  build() {
    Column({ space: 12 }) {
      Text('B · AsyncWork：C++ 的活别压在 JS 线程上')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20 })

      Text('C++ 里用 napi_create_async_work + napi_queue_async_work 把任务丢进线程池：Execute 在工作线程跑，Complete 回到 JS 线程收尾并 resolve Promise。')
        .fontSize(13)
        .fontColor('#666')
        .width('92%')

      Text(`心跳：${this.ticks}`)
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2E7D32')
        .width('92%')
        .textAlign(TextAlign.Center)
        .padding(12)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')

      Button('让 C++ 睡 2000 ms')
        .width('92%')
        .backgroundColor('#2E7D32')
        .onClick(() => this.runHeavy())

      Text(this.log)
        .fontSize(13)
        .fontColor('#317af7')
        .width('92%')
        .padding(10)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')

      Text('规矩：Execute 回调里不许碰任何 JS 值（napi_create_* 一律不行），要带回去的数据先存进上下文结构体，等 Complete 回到 JS 线程再创建。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')
    }
    .width('100%')
    .height('100%')
  }
}
