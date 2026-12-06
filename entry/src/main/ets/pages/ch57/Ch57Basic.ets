import { router } from '@kit.ArkUI'

// Chapter 57 §A: the smallest EGL loop.
//
// XComponent(type: SURFACE, libraryname: 'glrender') loads libglrender.so.
// The framework injects OH_NATIVE_XCOMPONENT_OBJ into the NAPI exports, so
// native registers surface callbacks there and starts the render thread.
// onLoad hands back the same exports object: it carries setSpeed / setColor /
// getStats, so ArkTS controls the renderer through the XComponent context.
interface GlContext {
  setSpeed: (speed: number) => void;
  setColor: (gray: number) => void;
  getStats: () => GlStats;
}

interface GlStats {
  frames: number;
  width: number;
  height: number;
}

@Entry
@Component
struct Ch57BasicPage {
  @State status: string = 'loading'
  @State frames: number = 0
  @State tapCount: number = 0
  @State speedText: string = '1.0'

  private gl: GlContext | null = null
  private timer: number = -1

  aboutToAppear(): void {
    this.timer = setInterval(() => {
      if (this.gl !== null) {
        const stats: GlStats = this.gl.getStats()
        this.frames = stats.frames
      }
    }, 500)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  build() {
    Column({ space: 10 }) {
      Text('A · 最小 EGL 闭环')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16 })

      Text('这块画布由 C++ 渲染：EGL 建上下文，GLES 画旋转的彩色三角形。点画布切换明暗，下面的按钮改转速。')
        .fontSize(13)
        .fontColor('#666')
        .width('92%')

      Stack() {
        XComponent({
          id: 'ch57_basic_surface',
          type: XComponentType.SURFACE,
          libraryname: 'glrender'
        })
          .onLoad((context?: object) => {
            if (context !== undefined) {
              this.gl = context as GlContext
              this.status = 'EGL rendering'
            }
          })
          .onDestroy(() => {
            this.gl = null
            this.status = 'surface destroyed'
          })
          .width('100%')
          .height('100%')

        Text(this.status)
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#99000000')
          .padding(6)
          .borderRadius(4)
          .margin({ top: 8, left: 8 })
      }
      .width('92%')
      .height(300)
      .borderRadius(10)
      .clip(true)
      .backgroundColor('#0E1220')
      .onClick(() => {
        this.tapCount++
      })

      Row({ space: 10 }) {
        Button('转速 ×0.5')
          .fontSize(13)
          .layoutWeight(1)
          .backgroundColor('#1565C0')
          .onClick(() => {
            if (this.gl !== null) {
              this.gl.setSpeed(0.5)
              this.speedText = '0.5'
            }
          })
        Button('转速 ×2')
          .fontSize(13)
          .layoutWeight(1)
          .backgroundColor('#2E7D32')
          .onClick(() => {
            if (this.gl !== null) {
              this.gl.setSpeed(2.0)
              this.speedText = '2.0'
            }
          })
        Button('重置')
          .fontSize(13)
          .layoutWeight(1)
          .onClick(() => {
            if (this.gl !== null) {
              this.gl.setSpeed(1.0)
              this.gl.setColor(255)
              this.speedText = '1.0'
            }
          })
      }
      .width('92%')

      Text('native 累计帧数：' + this.frames + '   当前转速：' + this.speedText + '   ArkTS 点击次数：' + this.tapCount)
        .fontSize(13)
        .fontColor('#333')
        .width('92%')

      Text('触摸三角形会切换明暗——事件走 OH_NativeXComponent_GetTouchEvent，在 native 侧直接改 uniform，不经过 ArkUI 布局。')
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
