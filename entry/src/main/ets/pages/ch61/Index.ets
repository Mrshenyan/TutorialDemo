import { router } from '@kit.ArkUI'

// Chapter 61 landing page: responsive layout and foldable adaptation.
// Each demo page isolates one concept so the numbers stay easy to compare.
@Entry
@Component
struct Ch61Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第61篇：响应式布局与折叠屏适配')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('断点不是设备的标签，而是内容的容器。本篇把 GridRow 断点、WindowSize/ComponentSize 差异、窗口监听降频、折叠态状态保留和 px/vp 换算一次讲透。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 断点栅格：阈值、reference 与 12 栏')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进断点栅格页')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch61/Ch61Breakpoint' } as router.RouterOptions))

        Text('② 窗口监听：每像素回调与断点桶降频')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进窗口监听页')
          .width('92%')
          .backgroundColor('#7B1FA2')
          .onClick(() => router.pushUrl({ url: 'pages/ch61/Ch61Window' } as router.RouterOptions))

        Text('③ 折叠屏：FoldStatus / FoldMode / 状态保留')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进折叠屏页')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch61/Ch61Fold' } as router.RouterOptions))

        Text('④ 踩坑：px/vp、density 与旋转')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进踩坑页')
          .width('92%')
          .backgroundColor('#EF6C00')
          .onClick(() => router.pushUrl({ url: 'pages/ch61/Ch61Pitfall' } as router.RouterOptions))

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
