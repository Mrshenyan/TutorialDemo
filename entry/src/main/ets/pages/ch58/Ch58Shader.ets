import { router, LengthMetricsUnit } from '@kit.ArkUI'
import { drawing, common2D } from '@kit.ArkGraphics2D'

// Chapter 58 §B: ShaderEffect + PathEffect.
// A Brush carrying a shader paints gradients; a Pen carrying a PathEffect
// turns a plain stroke into dashes. Both run inside the same drawing.Canvas.
@Entry
@Component
struct Ch58ShaderPage {
  private ctx: DrawingRenderingContext = new DrawingRenderingContext(LengthMetricsUnit.PX)
  @State modeText: string = 'linear'
  @State modeIndex: number = 0
  private modes: string[] = ['linear', 'radial', 'sweep']

  private drawGradient(canvas: drawing.Canvas, w: number, h: number): void {
    const colors: number[] = [0xFF2196F3, 0xFF7B1FA2, 0xFFFF7043]
    const positions: number[] = [0, 0.5, 1]
    let shader: drawing.ShaderEffect

    const center: common2D.Point = { x: w / 2, y: h / 2 }
    if (this.modeIndex === 0) {
      shader = drawing.ShaderEffect.createLinearGradient(
        { x: 0, y: 0 }, { x: w, y: h }, colors, drawing.TileMode.CLAMP, positions
      )
    } else if (this.modeIndex === 1) {
      shader = drawing.ShaderEffect.createRadialGradient(
        center, Math.min(w, h) / 2, colors, drawing.TileMode.CLAMP, positions
      )
    } else {
      shader = drawing.ShaderEffect.createSweepGradient(
        center, colors, drawing.TileMode.CLAMP, 0, 360, positions
      )
    }

    const brush: drawing.Brush = new drawing.Brush()
    brush.setAntiAlias(true)
    brush.setShaderEffect(shader)
    canvas.attachBrush(brush)

    const panel: drawing.RoundRect = new drawing.RoundRect(
      { left: 16, top: 16, right: w - 16, bottom: h - 16 }, 20, 20
    )
    canvas.drawRoundRect(panel)
    canvas.detachBrush()

    // Overlay a dashed circle to prove PathEffect composes with a different Pen.
    const pen: drawing.Pen = new drawing.Pen()
    pen.setAntiAlias(true)
    pen.setStrokeWidth(6)
    pen.setColor(0xFFFFFFFF)
    pen.setPathEffect(drawing.PathEffect.createDashPathEffect([14, 10], 0))
    canvas.attachPen(pen)
    canvas.drawCircle(w / 2, h / 2, Math.min(w, h) / 2 - 40)
    canvas.detachPen()
  }

  private draw(): void {
    const canvas: drawing.Canvas = this.ctx.canvas
    const size: Size = this.ctx.size
    canvas.clear(0xFF101522)
    this.drawGradient(canvas, size.width, size.height)
    this.modeText = this.modes[this.modeIndex]
  }

  build() {
    Column({ space: 10 }) {
      Text('B · ShaderEffect 渐变')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16 })

      Text('Brush 挂上 ShaderEffect 就是渐变填充；Pen 挂上 PathEffect 就是虚线描边。渐变在图形管线里生成，不需要先把图画到图片上。')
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
      .height(300)
      .borderRadius(12)
      .clip(true)

      Row({ space: 8 }) {
        ForEach(this.modes, (item: string, index: number) => {
          Button(item)
            .fontSize(13)
            .layoutWeight(1)
            .backgroundColor(this.modeIndex === index ? '#7B1FA2' : '#546E7A')
            .onClick(() => {
              this.modeIndex = index
              this.draw()
              this.ctx.invalidate()
            })
        })
      }
      .width('92%')

      Text('当前：' + this.modeText + ' · colors=[蓝, 紫, 橙] · positions=[0, 0.5, 1]')
        .fontSize(13)
        .fontColor('#333')
        .width('92%')

      Text('TileMode.CLAMP 让边界外的像素取边缘色。createSweepGradient 的角度用度数，从 3 点方向起算。')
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
