// Chapter 52 §C: ArkTS loop vs C++ loop over the SAME 5M-element buffer.
//
// Both sides sum the identical Float64Array — the only difference is where the
// for-loop runs. The buffer is created once in aboutToAppear and shared; no
// copying happens on the native call (napi_get_arraybuffer_info hands back the
// raw pointer).
//
// Fairness notes (checked in testing): run native FIRST, then ArkTS, and
// ignore the first click of each — warm-up matters less in C++, more in ArkTS.
import testNapi from 'libentry.so'

@Entry
@Component
struct Ch52PerfPage {
  @State nativeLog: string = '还没跑'
  @State tsLog: string = '还没跑'
  @State nativeMs: number = 0
  @State tsMs: number = 0
  private buffer: ArrayBuffer = new ArrayBuffer(5000000 * 8)
  private expectSum: number = 2500000

  aboutToAppear(): void {
    const view: Float64Array = new Float64Array(this.buffer)
    for (let i = 0; i < view.length; i++) {
      view[i] = 0.5
    }
  }

  private runNative(): void {
    const t0: number = Date.now()
    const sum: number = testNapi.sumBuffer(this.buffer)
    this.nativeMs = Date.now() - t0
    const ok: boolean = Math.abs(sum - this.expectSum) < 1
    this.nativeLog = `C++ 求和 = ${sum}（${ok ? '正确' : '不对！'}），耗时 ${this.nativeMs} ms`
  }

  private runTs(): void {
    const t0: number = Date.now()
    const view: Float64Array = new Float64Array(this.buffer)
    let sum: number = 0
    for (let i = 0; i < view.length; i++) {
      sum += view[i]
    }
    this.tsMs = Date.now() - t0
    const ok: boolean = Math.abs(sum - this.expectSum) < 1
    this.tsLog = `ArkTS 求和 = ${sum}（${ok ? '正确' : '不对！'}），耗时 ${this.tsMs} ms`
  }

  private ratioText(): string {
    if (this.nativeMs <= 0 || this.tsMs <= 0) {
      return '两边都跑一次，这里出倍数'
    }
    const ratio: number = this.tsMs / this.nativeMs
    return `ArkTS / C++ ≈ ${ratio.toFixed(1)} 倍`
  }

  build() {
    Column({ space: 12 }) {
      Text('C · 500 万个数求和：ArkTS vs C++')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20 })

      Text('同一个 Float64Array，两种循环。native 侧通过 napi_get_arraybuffer_info 直接拿裸指针，一个数都不拷贝——这才是 C++ 的完全体。')
        .fontSize(13)
        .fontColor('#666')
        .width('92%')

      Button('C++ 求和（sumBuffer）')
        .width('92%')
        .backgroundColor('#C62828')
        .onClick(() => this.runNative())

      Text(this.nativeLog)
        .fontSize(14)
        .fontColor('#C62828')
        .width('92%')
        .padding(10)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')

      Button('ArkTS 求和（for 循环）')
        .width('92%')
        .backgroundColor('#1565C0')
        .onClick(() => this.runTs())

      Text(this.tsLog)
        .fontSize(14)
        .fontColor('#1565C0')
        .width('92%')
        .padding(10)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')

      Text(this.ratioText())
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#6A1B9A')
        .width('92%')
        .textAlign(TextAlign.Center)
        .padding(10)

      Text('多点几次再下结论：第一遍都当热身。另外 C++ 快是有边界的——数据要在 C++ 侧待得住才划算，如果每个数都要跨语言传一次参数，往返开销会把优势吃掉大半。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')
    }
    .width('100%')
    .height('100%')
  }
}
