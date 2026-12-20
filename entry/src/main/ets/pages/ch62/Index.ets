import { router } from '@kit.ArkUI'

// Chapter 62 landing page: accessibility and age-friendly UI.
// Four practice pages cover the semantic tree, focus order, font scaling and contrast.
@Entry
@Component
struct Ch62Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第62篇：无障碍与适老化')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('读屏看到的不是你的 UI 树，而是语义树。本篇把语义节点、焦点顺序、字号缩放、对比度四件事拆开，每一页都有好写法与坏写法的现场对照。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 语义树：accessibilityText / Group / Level / 朗读事件')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进语义树页')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch62/Ch62Semantic' } as router.RouterOptions))

        Text('② 焦点与读屏状态：tabIndex / focused / 状态检测')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进焦点页')
          .width('92%')
          .backgroundColor('#7B1FA2')
          .onClick(() => router.pushUrl({ url: 'pages/ch62/Ch62Focus' } as router.RouterOptions))

        Text('③ 字号缩放：fp 跟随 / vp 不跟随 / 自绘手动乘 scale')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进字号页')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch62/Ch62FontScale' } as router.RouterOptions))

        Text('④ 对比度：颜色不能作为唯一信息载体')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进对比度页')
          .width('92%')
          .backgroundColor('#EF6C00')
          .onClick(() => router.pushUrl({ url: 'pages/ch62/Ch62Contrast' } as router.RouterOptions))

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
