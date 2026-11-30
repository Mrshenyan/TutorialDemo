import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { Ch55Auth } from './Ch55Auth'

// Home page of the HMRouter demo. pageUrl is the routing key; there is no
// route_map.json and no builder switch to maintain.
// NOTE: an @HMRouter struct must NOT wrap its content in NavDestination —
// the framework adds that for you. Doing it manually fails the build with
// "Structure with @HMRouter annotation cannot contain NavDestination".
@HMRouter({ pageUrl: 'Ch55Home' })
@Component
export struct Ch55Home {
  @StorageLink('ch55_login') isLogin: boolean = false
  @StorageLink('ch55_user') userName: string = 'cc'
  @State lastEvent: string = '等待操作'

  private gotoDetail(): void {
    this.lastEvent = 'push Ch55Detail'
    HMRouterMgr.push({ navigationId: 'Ch55Nav', pageUrl: 'Ch55Detail', param: { from: 'home', ts: Date.now() } })
  }

  private gotoLogin(): void {
    this.lastEvent = 'push Ch55Login'
    HMRouterMgr.push({ navigationId: 'Ch55Nav', pageUrl: 'Ch55Login' })
  }

  build() {
    Column({ space: 12 }) {
      Text('这是 HMRouter 的首页')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
        .textAlign(TextAlign.Start)

      Text('路由键 pageUrl = Ch55Home，由 @HMRouter 注解声明；标题栏和 NavDestination 由框架补。')
        .fontSize(12)
        .fontColor('#666')
        .width('100%')
        .textAlign(TextAlign.Start)

      Row() {
        Text('登录态')
          .fontSize(13)
          .fontColor('#666')
          .width(70)
        Text(this.isLogin ? '已登录（' + this.userName + '）' : '未登录')
          .fontSize(13)
          .fontColor(this.isLogin ? '#2E7D32' : '#C62828')
          .layoutWeight(1)
      }
      .width('100%')
      .padding(10)
      .backgroundColor('#F5F5F5')
      .borderRadius(8)

      Button('去详情页（受拦截器保护）')
        .width('100%')
        .backgroundColor('#1565C0')
        .onClick(() => this.gotoDetail())

      Button('去登录页')
        .width('100%')
        .backgroundColor('#2E7D32')
        .onClick(() => this.gotoLogin())

      Button('登出')
        .width('100%')
        .backgroundColor('#C62828')
        .onClick(() => {
          Ch55Auth.logout()
          this.lastEvent = '已登出'
        })

      Text('最近操作：' + this.lastEvent)
        .fontSize(12)
        .fontColor('#888')
        .width('100%')
        .textAlign(TextAlign.Start)

      Text('试法：先点"去详情页"——拦截器会把你转到登录页；登录后自动返回首页，再点一次就能进详情。')
        .fontSize(11)
        .fontColor('#888')
        .width('100%')
        .margin({ top: 6 })
    }
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
  }
}
