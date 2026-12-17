import { router } from '@kit.ArkUI'

// Chapter 60 landing page: hiTraceMeter performance tracing.
// All pages use the API 19+ trace APIs exported by @kit.PerformanceAnalysisKit.
@Entry
@Component
struct Ch60Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第60篇：性能追踪 hiTraceMeter')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('卡顿定位的第一步是"看得见"。hiTraceMeter 让你在 ArkTS 代码里打点，数据进入系统 trace，DevEco Profiler 或 hitrace 命令都能读。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 同步打点：startSyncTrace / finishSyncTrace')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进同步打点页')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch60/Ch60Sync' } as router.RouterOptions))

        Text('② 异步打点：taskId 并发 + traceByValue 计数')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进异步打点页')
          .width('92%')
          .backgroundColor('#7B1FA2')
          .onClick(() => router.pushUrl({ url: 'pages/ch60/Ch60Async' } as router.RouterOptions))

        Text('③ 采集状态监听：API 22 registerTraceListener')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进状态监听页')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch60/Ch60Listener' } as router.RouterOptions))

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
