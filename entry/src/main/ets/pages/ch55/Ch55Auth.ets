// Shared login state for the HMRouter demo.
// A plain static is enough for the interceptor, but pages need to re-render
// when it flips — so the source of truth is AppStorage, mirrored into a static
// for the interceptor's synchronous check.
export class Ch55Auth {
  static isLogin: boolean = false
  static userName: string = 'cc'

  static login(name: string): void {
    Ch55Auth.isLogin = true
    if (name.length > 0) {
      Ch55Auth.userName = name
    }
    AppStorage.setOrCreate('ch55_login', true)
    AppStorage.setOrCreate('ch55_user', Ch55Auth.userName)
  }

  static logout(): void {
    Ch55Auth.isLogin = false
    AppStorage.setOrCreate('ch55_login', false)
  }
}
