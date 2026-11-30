import { router } from '@kit.ArkUI'

// Chapter 55 landing page: HMRouter.
// ch17 built a Navigation stack by hand: route_map.json, a global @Builder,
// a NavPathStack kept outside @State, and hand-written back interception.
// This chapter does the same job with compile-time annotations.
@Entry
@Component
struct Ch55Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第55篇：HMRouter 路由实战')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('ch17 手写 Navigation：路由表、页面映射、返回拦截全得自己搭。这一篇换成注解式路由：@HMRouter 标页面，@HMInterceptor 标拦截器，编译期生成路由表。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 注解式路由 + 登录拦截')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进路由 Demo：未登录 → 拦截 → 登录后放行')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch55/Ch55Router' } as router.RouterOptions))

        Text('接入这三篇里的东西都齐了：三方库 @hadss/hmrouter、hvigor 编译插件、HMNavigation 容器。Demo 里把初始化、跳转、参数、拦截器、生命周期串成一条线。')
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
