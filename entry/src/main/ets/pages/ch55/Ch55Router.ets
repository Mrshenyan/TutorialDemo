import { common } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { HMNavigation, HMNavigationOption, HMRouterMgr } from '@hadss/hmrouter'
// Side-effect import: the @HMInterceptor decorator registers the interceptor
// with the generated route table. Without this the page-level "interceptors"
// name would resolve to nothing at runtime.
import './Ch55Interceptors'

// The only @Entry of this demo. HMRouter rides on the system Navigation, so the
// app needs exactly one HMNavigation container; every @HMRouter page is pushed
// into that container's stack.
@Entry
@Component
struct Ch55Router {
  @State ready: boolean = false
  @State message: string = '正在初始化路由…'

  aboutToAppear(): void {
    this.initRouter()
  }

  private async initRouter(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
      // openLog must be called before init, otherwise the init logs are lost.
      HMRouterMgr.openLog('INFO')
      await HMRouterMgr.init({ context: ctx })
      this.ready = true
      this.message = '路由就绪'
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.message = '初始化失败 ' + e.code + ': ' + e.message
    }
  }

  build() {
    Column() {
      if (this.ready) {
        HMNavigation({
          navigationId: 'Ch55Nav',
          homePageUrl: 'Ch55Home',
          options: new HMNavigationOption()
        })
      } else {
        Column({ space: 10 }) {
          LoadingProgress()
            .width(36)
            .height(36)
          Text(this.message)
            .fontSize(13)
            .fontColor('#666')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
}
