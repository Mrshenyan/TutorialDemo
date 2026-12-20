import { router, uiAppearance } from '@kit.ArkUI'

// Chapter 62 §3: fp follows the system font-size setting; vp does not.
// EntryAbility writes sys.fontSizeScale into AppStorage; @StorageProp keeps it live.
// Canvas fillText is fixed at the literal unit we pass, so it must be scaled by hand.
@Entry
@Component
struct Ch62FontScale {
  @StorageProp('sys.fontSizeScale') @Watch('onScaleChanged') systemScale: number = 1.0
  @State apiScale: number = 1.0
  @State canvasInfo: string = ''
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)

  aboutToAppear(): void {
    this.apiScale = uiAppearance.getFontScale()
  }

  // Re-render the fixed-size canvas when the system setting changes.
  onScaleChanged(): void {
    this.drawCanvas()
  }

  private drawCanvas(): void {
    const ctx: CanvasRenderingContext2D = this.ctx
    ctx.clearRect(0, 0, 600, 180)
    ctx.fillStyle = '#FFFFFF'
    ctx.fillRect(0, 0, 600, 180)
    ctx.fillStyle = '#C62828'
    ctx.font = '16vp sans-serif'
    ctx.fillText('16vp fixed (never follows)', 16, 46)
    ctx.fillStyle = '#2E7D32'
    ctx.font = (16 * this.systemScale).toFixed(1) + 'vp sans-serif'
    ctx.fillText('16 x ' + this.systemScale.toFixed(2) + ' vp (manual)', 16, 110)
    this.canvasInfo = 'system scale=' + this.systemScale.toFixed(2) +
      ' | upper 16vp | lower ' + (16 * this.systemScale).toFixed(1) + 'vp'
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('③ 字号缩放：fp 跟随，vp 不跟随')
          .fontSize(19).fontWeight(FontWeight.Bold).margin({ top: 16 })

        Text('系统字号 scale=' + this.systemScale.toFixed(2) +
          '（来自 EntryAbility 写入的 sys.fontSizeScale）')
          .fontSize(13).fontColor('#666').width('92%')

        Text('A · ArkUI 文本：同一行代码只差单位')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 4 })

        Row({ space: 8 }) {
          Column({ space: 6 }) {
            Text('fontSize(16) · fp').fontSize(12).fontColor('#2E7D32')
            Text('跟随系统字号放大').fontSize(16)
            Text('默认单位 fp').fontSize(12).fontColor('#666')
          }.layoutWeight(1)
          Column({ space: 6 }) {
            Text('fontSize("16vp") · vp').fontSize(12).fontColor('#C62828')
            Text('不跟随系统字号').fontSize('16vp')
            Text('固定物理尺寸').fontSize(12).fontColor('#666')
          }.layoutWeight(1)
        }
        .width('92%').padding(12).backgroundColor('#F5F5F5').borderRadius(8)

        Text('把系统字号调到最大再回来：左边变大，右边纹丝不动。适老化页面里，所有正文都应留在 fp 轨道上。')
          .fontSize(12).fontColor('#888').width('92%')

        Text('B · 自绘文字：Canvas 不会自动缩放')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Canvas(this.ctx)
          .width('92%')
          .height(180)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .onReady(() => this.drawCanvas())

        Text(this.canvasInfo).fontSize(12).fontColor('#666').width('92%')

        Text('ch58 的 drawing 引擎同理：drawing.Font.setSize(16) 是固定像素，系统字号变化不会通知它，必须写成 setSize(16 * scale) 再重绘。')
          .fontSize(12).fontColor('#888').width('92%')

        Text('C · 直接读 API 20 的 getFontScale()')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Text('uiAppearance.getFontScale() = ' + this.apiScale.toFixed(2))
          .fontSize(14).fontColor('#1565C0').width('92%')

        Button('重新读取并刷新 AppStorage 字号')
          .width('92%').fontSize(14).backgroundColor('#2E7D32')
          .onClick(() => {
            this.apiScale = uiAppearance.getFontScale()
            AppStorage.setOrCreate('sys.fontSizeScale', this.apiScale)
            this.drawCanvas()
          })

        Button('返回').width('92%').margin({ top: 12 }).onClick(() => router.back())
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }
}
