import { router } from '@kit.ArkUI'

// Chapter 51 landing page: LazyForEach in depth.
// ch16 showed the minimal IDataSource; this chapter is about the five ways the
// list silently refuses to update, and how to tell them apart by counting the
// calls the framework makes.
@Entry
@Component
struct Ch51Index {
  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('第51篇：LazyForEach 的失效清单')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 2 })

        Text('九个页面，九种「列表不动」或「白干一场」。每个页面都自己数：容器问了几次 totalCount、取了几条数据、真正构造了几个行组件。')
          .fontSize(12)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 4 })

        Text('A · 框架到底问了几次')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1565C0')
          .width('92%')

        Button('300 条列表，滚动看计数')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Probe' } as router.RouterOptions))

        Text('B · 改了数据，列表没动')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2E7D32')
          .width('92%')
          .margin({ top: 6 })

        Button('四种改法：静默 / 通知 / 换对象 / 重载')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Silent' } as router.RouterOptions))

        Text('C · 换了数据源实例')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#6A1B9A')
          .width('92%')
          .margin({ top: 6 })

        Button('this.src = new Xxx() 之后')
          .width('92%')
          .backgroundColor('#6A1B9A')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Replace' } as router.RouterOptions))

        Text('D · key 的三条路')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#EF6C00')
          .width('92%')
          .margin({ top: 6 })

        Button('id / index / group 三种 key')
          .width('92%')
          .backgroundColor('#EF6C00')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Key' } as router.RouterOptions))

        Text('E · 容器说了才算')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#C62828')
          .width('92%')
          .margin({ top: 6 })

        Button('List 里 vs Column 里')
          .width('92%')
          .backgroundColor('#C62828')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Container' } as router.RouterOptions))

        Text('F · 退化：能刷新，但整屏重建')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#F9A825')
          .width('92%')
          .margin({ top: 6 })

        Button('key 带版本号 / cachedCount 开满')
          .width('92%')
          .backgroundColor('#F9A825')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Degrade' } as router.RouterOptions))

        Text('G · 退化：高度不给，懒加载作废')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#00838F')
          .width('92%')
          .margin({ top: 6 })

        Button('List 有高度 vs List 塞进 Scroll')
          .width('92%')
          .backgroundColor('#00838F')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Height' } as router.RouterOptions))

        Text('H · 退化成 forEach 了吗')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#455A64')
          .width('92%')
          .margin({ top: 6 })

        Button('LazyForEach / ForEach 同台对照')
          .width('92%')
          .backgroundColor('#455A64')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51ForEach' } as router.RouterOptions))

        Text('I · 还有哪些写法拿不到视口')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#AD1457')
          .width('92%')
          .margin({ top: 6 })

        Button('100% / Column / Grid 三种误区')
          .width('92%')
          .backgroundColor('#AD1457')
          .onClick(() => router.pushUrl({ url: 'pages/ch51/Ch51Viewport' } as router.RouterOptions))

        Text('本章不介绍 LazyForEach 怎么写（ch16 已给最小模板），只回答「为什么它不动」和「怎么让它动」。')
          .fontSize(11)
          .fontColor('#888')
          .width('92%')
          .margin({ top: 10 })

        Button('返回首页')
          .width('92%')
          .margin({ top: 12, bottom: 16 })
          .onClick(() => router.back())
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
  }
}
