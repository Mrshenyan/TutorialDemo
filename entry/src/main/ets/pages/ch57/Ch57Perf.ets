import { router } from '@kit.ArkUI'
import glrender, { GlGlobalStats } from 'libglrender.so'

// Chapter 57 §B: measure the native render loop from ArkTS.
// The render thread counts every eglSwapBuffers in C++; ArkTS samples the
// counter with a 1s timer and computes FPS. This avoids asking ArkUI how fast
// it is drawing — we measure the actual GL swap rate.
@Entry
@Component
struct Ch57PerfPage {
  @State fps: string = 'sampling...'
  @State totalFrames: number = 0
  @State elapsedMs: number = 0
  @State history: string[] = []

  private timer: number = -1
  private lastFrames: number = 0
  private lastTime: number = 0
  private samples: number = 0

  aboutToAppear(): void {
    this.lastFrames = glrender.getGlobalStats().totalFrames
    this.lastTime = Date.now()
    this.timer = setInterval(() => {
      const now: number = Date.now()
      const stats: GlGlobalStats = glrender.getGlobalStats()
      const deltaFrames: number = stats.totalFrames - this.lastFrames
      const deltaMs: number = now - this.lastTime
      this.totalFrames = stats.totalFrames
      this.elapsedMs = deltaMs
      const fps: number = deltaMs > 0 ? deltaFrames * 1000 / deltaMs : 0
      this.fps = fps.toFixed(1) + ' fps'
      this.lastFrames = stats.totalFrames
      this.lastTime = now
      this.samples++
      if (this.samples <= 8) {
        this.history = this.history.concat([
          '#' + this.samples + '  ' + fps.toFixed(1) + ' fps  (' + deltaFrames + ' frames / ' + deltaMs + 'ms)'
        ])
      }
    }, 1000)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('B · 帧率实测')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16 })

        Text('native 渲染线程每完成一次 eglSwapBuffers 就给 atomic 计数加一；ArkTS 每秒取一次差值算 FPS。两个线程之间只有这一个数字在流动。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')

        XComponent({
          id: 'ch57_perf_surface',
          type: XComponentType.SURFACE,
          libraryname: 'glrender'
        })
          .onLoad(() => {
            this.lastFrames = glrender.getGlobalStats().totalFrames
            this.lastTime = Date.now()
          })
          .width('92%')
          .height(160)
          .borderRadius(10)
          .backgroundColor('#0E1220')

        Row() {
          Column({ space: 4 }) {
            Text(this.fps)
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1565C0')
            Text('GL 交换帧率')
              .fontSize(12)
              .fontColor('#888')
          }
          .layoutWeight(1)
          .padding(14)
          .backgroundColor('#F5F7FA')
          .borderRadius(10)

          Column({ space: 4 }) {
            Text(String(this.totalFrames))
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2E7D32')
            Text('累计帧数')
              .fontSize(12)
              .fontColor('#888')
          }
          .layoutWeight(1)
          .padding(14)
          .backgroundColor('#F5F7FA')
          .borderRadius(10)
        }
        .width('92%')

        Text('采样明细：')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .width('92%')
          .margin({ top: 6 })

        ForEach(this.history, (line: string) => {
          Text(line)
            .fontSize(12)
            .fontColor('#444')
            .width('92%')
            .padding(8)
            .backgroundColor('#FAFAFA')
            .borderRadius(6)
        })

        Text('说明：模拟器的 GPU 是软件实现，FPS 只反映趋势，不代表真机性能。这里的重点是验证统计链路：GL 线程写、ArkTS 线程读，无锁只有一个 atomic<uint64_t>。')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')
          .margin({ top: 8 })

        Button('返回')
          .width('92%')
          .onClick(() => router.back())
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
  }
}
