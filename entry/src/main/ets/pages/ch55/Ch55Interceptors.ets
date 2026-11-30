import { HMInterceptor, HMInterceptorAction, HMInterceptorInfo, HMRouterMgr, IHMInterceptor } from '@hadss/hmrouter'
import { Ch55Auth } from './Ch55Auth'

// A named interceptor. Pages opt in with:
//   @HMRouter({ pageUrl: 'Ch55Detail', interceptors: ['LoginInterceptor'] })
// Returning DO_REJECT stops the navigation where it is; DO_NEXT lets it through.
@HMInterceptor({ interceptorName: 'LoginInterceptor' })
export class LoginInterceptor implements IHMInterceptor {
  handle(info: HMInterceptorInfo): HMInterceptorAction {
    if (Ch55Auth.isLogin) {
      return HMInterceptorAction.DO_NEXT
    }
    // Not logged in: park the user on the login page instead of the target.
    HMRouterMgr.push({ navigationId: 'Ch55Nav', pageUrl: 'Ch55Login' })
    return HMInterceptorAction.DO_REJECT
  }
}
