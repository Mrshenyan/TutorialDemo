import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { Ch55Auth } from './Ch55Auth'

// Where the interceptor parks unauthenticated users.
// pop() returns to the page they came from; they can then retry the target.
@HMRouter({ pageUrl: 'Ch55Login' })
@Component
export struct Ch55Login {
  @State hint: string = '这个页面需要登录'

  build() {
      Column({ space: 12 }) {
        Text('登录')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Start)

        Text('详情页被 LoginInterceptor 拦下了。这里做一次假登录，再回去重试。')
          .fontSize(12)
          .fontColor('#666')
          .width('100%')
          .textAlign(TextAlign.Start)

        Button('一键登录（cc）')
          .width('100%')
          .backgroundColor('#2E7D32')
          .onClick(() => {
            Ch55Auth.login('cc')
            this.hint = '已登录，正在返回…'
            HMRouterMgr.pop({ navigationId: 'Ch55Nav' })
          })

        Button('取消，回上一页')
          .width('100%')
          .backgroundColor('#9AA3AF')
          .onClick(() => {
            HMRouterMgr.pop({ navigationId: 'Ch55Nav' })
          })

        Text(this.hint)
          .fontSize(12)
          .fontColor('#888')
          .width('100%')
          .textAlign(TextAlign.Start)
      }
      .width('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)
  }
}
