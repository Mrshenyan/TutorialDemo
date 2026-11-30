import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'

// Protected page. The interceptor list is declared here, not at every call site,
// so every entry point into this page is guarded by the same rule.
@HMRouter({ pageUrl: 'Ch55Detail', interceptors: ['LoginInterceptor'] })
@Component
export struct Ch55Detail {
  @State paramText: string = '(没拿到参数)'

  aboutToAppear(): void {
    try {
      const param: Object | null = HMRouterMgr.getCurrentParam() as Object | null
      if (param !== null && param !== undefined) {
        this.paramText = JSON.stringify(param)
      }
    } catch (err) {
      this.paramText = '(参数解析失败)'
    }
  }

  build() {
      Column({ space: 12 }) {
        Text('详情页（已通过拦截器）')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Start)

        Text('能到这一页，说明 LoginInterceptor 返回了 DO_NEXT。')
          .fontSize(12)
          .fontColor('#666')
          .width('100%')
          .textAlign(TextAlign.Start)

        Column({ space: 4 }) {
          Text('收到的参数')
            .fontSize(12)
            .fontColor('#666')
            .width('100%')
          Text(this.paramText)
            .fontSize(12)
            .fontColor('#1565C0')
            .width('100%')
        }
        .width('100%')
        .padding(10)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)

        Button('返回首页')
          .width('100%')
          .onClick(() => {
            HMRouterMgr.pop({ navigationId: 'Ch55Nav' })
          })
      }
      .width('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)
  }
}
