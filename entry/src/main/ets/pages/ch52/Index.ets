import { router } from '@kit.ArkUI'

// Chapter 52 landing page: NAPI — ArkTS <-> C/C++.
// The native module lives in entry/src/main/cpp (entry.cpp + CMakeLists.txt);
// the ArkTS side imports it as 'libentry.so', typed by cpp/types/libentry.
@Entry
@Component
struct Ch52Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第52篇：NAPI——ArkTS 与 C/C++ 互通')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('第一次碰原生层：一个手写的 C++ 模块（libentry.so），ArkTS 里 import 进来直接调。三页分别看基础类型往返、AsyncWork 异步任务、以及大数组求和的 ArkTS vs C++ 性能对比。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 基础往返：数字与字符串')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('add 和 reverseString 走一趟')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch52/Ch52Basic' } as router.RouterOptions))

        Text('② 异步任务：AsyncWork + Promise')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('C++ 里睡 2 秒，界面照常跳')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch52/Ch52Async' } as router.RouterOptions))

        Text('③ 性能对比：500 万数求和')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('ArkTS 循环 vs C++ 循环')
          .width('92%')
          .backgroundColor('#C62828')
          .onClick(() => router.pushUrl({ url: 'pages/ch52/Ch52Perf' } as router.RouterOptions))

        Text('本章改动：entry/src/main/cpp/（C++ 与 CMakeLists）+ cpp/types/libentry（d.ts 声明）+ oh-package.json5 / build-profile.json5。native 改动必须重新构建安装。')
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
