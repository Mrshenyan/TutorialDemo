import { router } from '@kit.ArkUI'

// Chapter 56 landing page: AVSession.
// ch35 already touched AVSession while wiring background audio, but only as a
// side note. This chapter treats the media session as the subject: what the
// system media center actually reads, why position.updateTime matters, and how
// control commands travel back into the app.
@Entry
@Component
struct Ch56Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第56篇：AVSession 媒体会话——让系统知道你在播什么')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('AVPlayer 负责出声，AVSession 负责被系统看见。控制中心的卡片、锁屏的按钮、耳机的线控，读的全是这一层。ch35 只顺手接了一下，这一篇把它拆开讲透。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 最小闭环：元数据与激活')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('建会话 · 喂元数据 · 激活')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch56/Ch56Basic' } as router.RouterOptions))

        Text('② position 与 updateTime：进度条为什么不动')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('同一份数据，两种上报方式对比')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch56/Ch56Position' } as router.RouterOptions))

        Text('③ 指令闭环：从控制中心回到你的代码')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('自建 controller 发命令，看会不会回来')
          .width('92%')
          .backgroundColor('#6A1B9A')
          .onClick(() => router.pushUrl({ url: 'pages/ch56/Ch56Commands' } as router.RouterOptions))

        Text('一个 UIAbility 只能创建一个 AVSession。三个 Demo 各自创建、离开即销毁，真实项目请收口到单例统一管理。')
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
