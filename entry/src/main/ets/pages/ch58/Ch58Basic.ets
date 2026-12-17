import { router, LengthMetricsUnit } from '@kit.ArkUI'
import { drawing, common2D } from '@kit.ArkGraphics2D'

// Chapter 58 §A: the smallest drawing loop.
//
// Canvas(this.ctx) binds a DrawingRenderingContext to an ArkUI Canvas.
// ctx.canvas returns a drawing.Canvas backed by the system graphics pipeline.
// Drawing commands are issued in onReady; ctx.invalidate() re-triggers the draw.
interface DashOption {
  label: string;
  intervals: number[];
}

@Entry
@Component
struct Ch58BasicPage {
  // PX unit keeps ctx.size and drawing.Canvas coordinates in the same space.
  // The default (vp) shrinks every drawing command on a 3.5x density device.
  private ctx: DrawingRenderingContext = new DrawingRenderingContext(LengthMetricsUnit.PX)
  @State info: string = 'ready'
  @State dashIndex: number = 0
  @State progress: number = 0.72
  private dashes: DashOption[] = [
    { label: 'solid', intervals: [] },
    { label: 'dash 12/8', intervals: [12, 8] },
    { label: 'dash 4/6', intervals: [4, 6] }
  ]

  private draw(): void {
    const canvas: drawing.Canvas = this.ctx.canvas
    const size: Size = this.ctx.size
    const w: number = size.width
    const h: number = size.height

    // clear takes an ARGB integer; canvas coordinates are in px.
    canvas.clear(0xFF101522)

    // --- background: brush fill with a rounded rect ---
    const brush: drawing.Brush = new drawing.Brush()
    brush.setAntiAlias(true)
    brush.setColor(0xFF1C2233)
    canvas.attachBrush(brush)

    const panel: drawing.RoundRect = new drawing.RoundRect(
      { left: 12, top: 12, right: w - 12, bottom: h - 12 }, 24, 24
    )
    canvas.drawRoundRect(panel)
    canvas.detachBrush()

    // --- gauge track: thick pen, no fill ---
    const trackPen: drawing.Pen = new drawing.Pen()
    trackPen.setAntiAlias(true)
    trackPen.setStrokeWidth(18)
    trackPen.setColor(0xFF333A4D)
    canvas.attachPen(trackPen)
    canvas.drawArc({ left: 40, top: 40, right: w - 40, bottom: h - 40 }, 135, 270)
    canvas.detachPen()

    // --- gauge value: dash effect changes the stroke pattern ---
    const valuePen: drawing.Pen = new drawing.Pen()
    valuePen.setAntiAlias(true)
    valuePen.setStrokeWidth(18)
    valuePen.setColor(0xFF42A5F5)
    const intervals: number[] = this.dashes[this.dashIndex].intervals
    if (intervals.length > 0) {
      valuePen.setPathEffect(drawing.PathEffect.createDashPathEffect(intervals, 0))
    }
    canvas.attachPen(valuePen)
    canvas.drawArc({ left: 40, top: 40, right: w - 40, bottom: h - 40 }, 135, 270 * this.progress)
    canvas.detachPen()

    // --- center path: a filled triangle drawn with Path ---
    const triangle: drawing.Path = new drawing.Path()
    const cx: number = w / 2
    const cy: number = h / 2 + 10
    triangle.moveTo(cx, cy - 42)
    triangle.lineTo(cx + 36, cy + 26)
    triangle.lineTo(cx - 36, cy + 26)
    triangle.close()

    const fill: drawing.Brush = new drawing.Brush()
    fill.setAntiAlias(true)
    fill.setColor(0xFF66BB6A)
    canvas.attachBrush(fill)
    canvas.drawPath(triangle)
    canvas.detachBrush()

    this.info = 'canvas ' + Math.round(w) + '×' + Math.round(h) + ' px · stroke ' + this.dashes[this.dashIndex].label
  }

  build() {
    Column({ space: 10 }) {
      Text('A · 最小绘制闭环')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16 })

      Text('Canvas 绑定 DrawingRenderingContext，onReady 里拿到 drawing.Canvas 直接下命令。这里的圆弧、圆角矩形和三角形都由 GPU 图形管线绘制，没有一行 C++。')
        .fontSize(13)
        .fontColor('#666')
        .width('92%')

      Stack() {
        Canvas(this.ctx)
          .width('100%')
          .height('100%')
          .onReady(() => {
            this.draw()
          })
      }
      .width('92%')
      .height(320)
      .borderRadius(12)
      .clip(true)

      Text(this.info)
        .fontSize(13)
        .fontColor('#333')
        .width('92%')

      Row({ space: 8 }) {
        Button('虚线：' + this.dashes[this.dashIndex].label)
          .fontSize(13)
          .layoutWeight(1)
          .backgroundColor('#1565C0')
          .onClick(() => {
            this.dashIndex = (this.dashIndex + 1) % this.dashes.length
            this.draw()
            this.ctx.invalidate()
          })
        Button('进度 +10%')
          .fontSize(13)
          .layoutWeight(1)
          .backgroundColor('#2E7D32')
          .onClick(() => {
            this.progress = this.progress >= 0.99 ? 0.1 : this.progress + 0.1
            this.draw()
            this.ctx.invalidate()
          })
      }
      .width('92%')

      Text('注意：默认 context 的 size 是 vp，而 drawing 坐标是 px——必须传 LengthMetricsUnit.PX，否则图形只占左上角一块；改完状态要 invalidate。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')

      Button('返回')
        .width('92%')
        .onClick(() => router.back())
    }
    .width('100%')
    .height('100%')
  }
}
