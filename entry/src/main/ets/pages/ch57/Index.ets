import { router } from '@kit.ArkUI'

// Chapter 57 landing page: XComponent + EGL / OpenGL ES.
// The native renderer lives in entry/src/main/cpp/glrender.cpp and is loaded
// by XComponent through libraryname: 'glrender' (libglrender.so).
@Entry
@Component
struct Ch57Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第57篇：XComponent + EGL 原生渲染')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('ch52 用 NAPI 把 C++ 算出来的数字传回 ArkTS，界面还是 ArkUI 画的。这次反过来：界面上一块 XComponent 画布交给 C++，EGL 建上下文、GLES 画三角形，渲染循环跑在独立线程里。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 最小闭环：彩色三角形 + 触摸')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进 EGL Demo：看三角形转起来')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch57/Ch57Basic' } as router.RouterOptions))

        Text('② 帧率与尺寸：native 侧统计')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进实测页：frames / width / height')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch57/Ch57Perf' } as router.RouterOptions))

        Text('本章改动：cpp/glrender.cpp + CMakeLists（第二个 target）+ cpp/types/libglrender + oh-package.json5。native 改动必须重新构建安装。')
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
