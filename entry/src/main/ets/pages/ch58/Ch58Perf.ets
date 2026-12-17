import { router, LengthMetricsUnit } from '@kit.ArkUI'
import { drawing } from '@kit.ArkGraphics2D'

// Chapter 58 §C: drawing.Canvas vs CanvasRenderingContext2D.
// Both canvas components are driven from the same ArkUI page. The timer wraps
// command submission only — GPU work is asynchronous, so this measures the
// CPU cost of issuing commands, not the time until pixels appear.
@Entry
@Component
struct Ch58PerfPage {
  private drawCtx: DrawingRenderingContext = new DrawingRenderingContext(LengthMetricsUnit.PX)
  private ctx2d: CanvasRenderingContext2D = new CanvasRenderingContext2D()
  @State count: number = 5000
  @State drawMs: number = 0
  @State ctx2dMs: number = 0
  @State running: boolean = false
  private counts: number[] = [1000, 5000, 10000]

  private runDrawing(w: number, h: number): number {
    const canvas: drawing.Canvas = this.drawCtx.canvas
    canvas.clear(0xFF101522)

    const pen: drawing.Pen = new drawing.Pen()
    pen.setAntiAlias(false)
    pen.setStrokeWidth(2)
    pen.setColor(0xFF42A5F5)
    canvas.attachPen(pen)

    const t0: number = Date.now()
    for (let i = 0; i < this.count; i++) {
      const x: number = (i * 37) % Math.max(1, Math.floor(w))
      const y: number = (i * 61) % Math.max(1, Math.floor(h))
      canvas.drawCircle(x, y, 4)
    }
    const elapsed: number = Date.now() - t0

    canvas.detachPen()
    this.drawCtx.invalidate()
    return elapsed
  }

  private runCtx2d(w: number, h: number): number {
    const ctx: CanvasRenderingContext2D = this.ctx2d
    ctx.clearRect(0, 0, w, h)
    ctx.strokeStyle = '#42A5F5'
    ctx.lineWidth = 2

    const t0: number = Date.now()
    for (let i = 0; i < this.count; i++) {
      const x: number = (i * 37) % Math.max(1, Math.floor(w))
      const y: number = (i * 61) % Math.max(1, Math.floor(h))
      ctx.beginPath()
      ctx.arc(x, y, 4, 0, 2 * Math.PI)
      ctx.stroke()
    }
    return Date.now() - t0
  }

  private runOnce(): void {
    this.running = true
    const dSize: Size = this.drawCtx.size
    const c2: CanvasRenderingContext2D = this.ctx2d
    this.drawMs = this.runDrawing(dSize.width, dSize.height)
    this.ctx2dMs = this.runCtx2d(c2.width, c2.height)
    this.running = false
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('C · drawing vs Canvas2D')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16 })

        Text('同一页放两块画布：上面走 drawing.Canvas，下面走 CanvasRenderingContext2D。各画 N 个圆，统计命令提交耗时。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')

        Stack() {
          Canvas(this.drawCtx)
            .width('100%')
            .height('100%')
            .onReady(() => {
              this.runOnce()
            })
        }
        .width('92%')
        .height(180)
        .borderRadius(10)
        .clip(true)
        .backgroundColor('#101522')

        Text('drawing.Canvas · ' + this.drawMs + ' ms')
          .fontSize(13)
          .fontColor('#42A5F5')
          .width('92%')

        Stack() {
          Canvas(this.ctx2d)
            .width('100%')
            .height('100%')
            .onReady(() => {
              // The 2D canvas paints on its own; drawing page triggers both runs.
            })
        }
        .width('92%')
        .height(180)
        .borderRadius(10)
        .clip(true)
        .backgroundColor('#101522')

        Text('CanvasRenderingContext2D · ' + this.ctx2dMs + ' ms')
          .fontSize(13)
          .fontColor('#FFB74D')
          .width('92%')

        Row({ space: 8 }) {
          ForEach(this.counts, (item: number) => {
            Button(item + ' 圆')
              .fontSize(13)
              .layoutWeight(1)
              .backgroundColor(this.count === item ? '#2E7D32' : '#546E7A')
              .onClick(() => {
                this.count = item
                this.runOnce()
              })
          })
        }
        .width('92%')

        Text('计时只覆盖命令提交，GPU 绘制是异步的。两者差距反映的是 API 层的开销，不等同于最终帧时间。')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')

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
