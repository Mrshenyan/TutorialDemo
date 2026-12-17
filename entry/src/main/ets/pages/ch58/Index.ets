import { router } from '@kit.ArkUI'

// Chapter 58 landing page: the GPU-backed drawing module.
// Unlike ch57, no native library is involved: Canvas + DrawingRenderingContext
// hands us a drawing.Canvas driven by the system graphics pipeline.
@Entry
@Component
struct Ch58Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第58篇：GPU 绘制引擎 drawing')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('ch27 的 Canvas 走的是 CanvasRenderingContext2D。这一篇换个更底层的选择：drawing 模块直接暴露 Pen、Brush、Path 和 ShaderEffect，绘制命令交给系统图形管线，而不是自己写 EGL。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 最小闭环：Pen / Brush / Path')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进基础绘制页：画一个仪表盘')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch58/Ch58Basic' } as router.RouterOptions))

        Text('② 渐变与路径效果：ShaderEffect')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进特效页：线性 / 径向 / 扫描渐变')
          .width('92%')
          .backgroundColor('#7B1FA2')
          .onClick(() => router.pushUrl({ url: 'pages/ch58/Ch58Shader' } as router.RouterOptions))

        Text('③ 性能实测：drawing vs Canvas2D')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进实测页：5000 个圆谁更快')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch58/Ch58Perf' } as router.RouterOptions))

        Text('本章不需要 native 代码：核心是 Canvas(this.ctx) + ctx.canvas + ctx.invalidate()。改动仅涉及 pages/ch58 与两个注册文件。')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')
          .margin({ top: 10 })

        Button('返回首页')
          .width('92%')
          .margin({ top: 16 })
          .onClick(() => router.back())
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
  }
}
