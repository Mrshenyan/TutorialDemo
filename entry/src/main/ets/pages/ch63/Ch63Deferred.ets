import { router } from '@kit.ArkUI'
import { deferredLink } from '@kit.AppLinkingKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { Ch63LinkResult, parseLink } from './Ch63LinkParser'

// Deferred link page: @kit.AppLinkingKit only exports deferredLink.
// popDeferredLink() is API 15+, returns a cached link once, then the system
// deletes it. Cache window is 10 minutes and the first open is the only chance.
const STORAGE_KEY: string = 'ch63.deferred.link'

@Entry
@Component
struct Ch63Deferred {
  @State private status: string = 'not popped yet'
  @State private raw: string = ''
  @State private stored: string = ''
  @State private target: string = ''
  @State private source: string = ''
  @State private logs: string[] = []

  private stamp(): string {
    return new Date().toLocaleTimeString()
  }

  private appendLog(line: string): void {
    this.logs = this.logs.concat([this.stamp() + '  ' + line])
  }

  aboutToAppear(): void {
    const cached: string | undefined = AppStorage.get<string>(STORAGE_KEY)
    this.stored = cached !== undefined ? cached : '(none)'
  }

  private async pop(): Promise<void> {
    try {
      const link: string = await deferredLink.popDeferredLink()
      if (link.length === 0) {
        this.status = 'no deferred link in system cache'
        this.appendLog('pop returned empty string')
        return
      }
      this.raw = link
      // Persist immediately: the second pop returns nothing.
      AppStorage.setOrCreate<string>(STORAGE_KEY, link)
      this.stored = link
      const result: Ch63LinkResult = parseLink(link)
      this.target = result.target.length > 0 ? result.target : '(rejected)'
      this.source = result.source
      this.status = 'popped once and persisted'
      this.appendLog('pop ok source=' + result.source + ' target=' + result.target)
    } catch (error) {
      const err: BusinessError = error as BusinessError
      this.status = 'pop failed: code=' + err.code + ' ' + err.message
      this.appendLog('pop failed code=' + err.code)
    }
  }

  build() {
    Scroll() {
      Column() {
        Text('延迟链接：popDeferredLink')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 4 })

        Text('SDK 里没有 AppLinkingManager，也没有 buildLink / parseLink。唯一端侧 API 是 deferredLink.popDeferredLink()。')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')

        Button('取回延迟链接（仅一次）')
          .width('92%')
          .backgroundColor('#2E7D32')
          .margin({ top: 14 })
          .onClick(() => this.pop())

        Text(this.status)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#C62828')
          .width('92%')
          .margin({ top: 12 })

        Column({ space: 4 }) {
          Text('raw：' + this.raw).fontSize(12).fontColor('#666')
          Text('target：' + this.target).fontSize(13)
          Text('source：' + this.source).fontSize(13)
          Text('persisted：' + this.stored).fontSize(12).fontColor('#666')
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .margin({ top: 6 })

        Text('时序要点：用户点过 AppLinking → 系统缓存 10 分钟 → 安装后首次打开 → onCreate 里 pop → 立刻落盘。第二次调用拿不到同一条链接，进程被杀也拿不到。')
          .fontSize(12)
          .fontColor('#317af7')
          .width('92%')
          .margin({ top: 12 })

        Text('事件日志').fontSize(14).fontWeight(FontWeight.Medium).margin({ top: 12 })
        Column({ space: 4 }) {
          ForEach(this.logs, (item: string) => {
            Text(item).fontSize(12).fontColor('#444')
          }, (item: string) => item)
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .margin({ top: 6 })

        Button('返回')
          .width('92%')
          .margin({ top: 14 })
          .onClick(() => router.back())
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
  }
}
