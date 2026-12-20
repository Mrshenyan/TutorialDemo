import { router } from '@kit.ArkUI'

// Chapter 63 landing page: App Linking / deep link reception and validation.
// The SDK only exposes deferredLink in @kit.AppLinkingKit; everything else here
// is Want receiving, URI parsing and in-process notification.
@Entry
@Component
struct Ch63Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第63篇：AppLinking 深度链接')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('承接 ch38 的 Want：外部链接拉起应用时，冷启动走 onCreate，热启动走 onNewWant。端侧不构造 AppLinking，链接在 AGC 配域名生成，我们只负责接收、取回延迟链接、校验安全。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 建链与发起：openLink / hdc 模拟')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进建链页')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch63/Ch63Build' } as router.RouterOptions))

        Text('② 接收：want.uri + 冷/热启动分支')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进接收页')
          .width('92%')
          .backgroundColor('#7B1FA2')
          .onClick(() => router.pushUrl({ url: 'pages/ch63/Ch63Receive' } as router.RouterOptions))

        Text('③ 延迟链接：deferredLink.popDeferredLink')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进延迟链接页')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch63/Ch63Deferred' } as router.RouterOptions))

        Text('④ 安全校验：白名单 / 参数 / 幂等 token')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进校验页')
          .width('92%')
          .backgroundColor('#EF6C00')
          .onClick(() => router.pushUrl({ url: 'pages/ch63/Ch63Verify' } as router.RouterOptions))

        Text('真实入口由 EntryAbility 的 onCreate / onNewWant 接入；本目录页面用于观察解析结果、白名单拒绝、参数校验和事件日志。')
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
