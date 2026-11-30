import { router } from '@kit.ArkUI'

// Chapter 54 landing page: WebMessagePort + same-layer rendering.
// ch30 covered javaScriptProxy (native object injected into JS) and
// onInterceptRequest. This chapter goes after the two things ch30 deliberately
// skipped: a real two-way message channel, and what "same-layer" actually means.
@Entry
@Component
struct Ch54Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第54篇：WebMessagePort 与同层渲染')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('ch30 讲了 javaScriptProxy：原生往网页里塞一个对象，网页回调它。那条路是"网页调原生"，反过来只能靠 runJavaScript 塞字符串。这一篇补两条更硬的：真正的双向通道，以及网页里挖个洞交给原生渲染。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① WebMessagePort：双向通道')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('建端口，两边互发消息')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch54/Ch54Port' } as router.RouterOptions))

        Text('② 同层渲染：网页里的洞归原生画')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('开 native embed，看生命周期回调')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch54/Ch54Embed' } as router.RouterOptions))

        Text('两条都能在模拟器上跑通。同层渲染这一节只验证"规则命中 + 生命周期 + 尺寸回传"，真正把原生画面画进那个洞里要动 C++，这一篇把边界说清楚。')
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
