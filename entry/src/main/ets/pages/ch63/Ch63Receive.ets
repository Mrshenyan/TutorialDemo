import { router } from '@kit.ArkUI'
import { emitter } from '@kit.BasicServicesKit'
import { CH63_OPEN_EVENT, Ch63LinkResult, parseLink } from './Ch63LinkParser'

// Receive page: simulates the two UIAbility entry paths.
// Cold start -> onCreate: loadContent once, then publish the parsed link.
// Hot start  -> onNewWant: never loadContent; only emit an event to the page.
@Entry
@Component
struct Ch63Receive {
  @State private rawLink: string = 'tutorial://cc.dev/chapter/61?issue=61&from=test'
  @State private phase: string = 'no event yet'
  @State private target: string = ''
  @State private source: string = ''
  @State private paramText: string = ''
  @State private logs: string[] = []
  private listener: (event: emitter.GenericEventData<Ch63LinkResult>) => void =
    (event: emitter.GenericEventData<Ch63LinkResult>) => {}

  private stamp(): string {
    return new Date().toLocaleTimeString()
  }

  private appendLog(line: string): void {
    this.logs = this.logs.concat([this.stamp() + '  ' + line])
  }

  aboutToAppear(): void {
    this.listener = (event: emitter.GenericEventData<Ch63LinkResult>) => {
      const result: Ch63LinkResult | undefined = event.data
      if (result === undefined) {
        this.appendLog('event received without data')
        return
      }
      this.target = result.target.length > 0 ? result.target : '(rejected)'
      this.source = result.source
      this.paramText = JSON.stringify(result.params)
      this.appendLog('event target=' + result.target + ' source=' + result.source)
    }
    emitter.on<Ch63LinkResult>(CH63_OPEN_EVENT, this.listener)
    this.appendLog('subscribed ' + CH63_OPEN_EVENT)

    // Real cold start: EntryAbility published the parsed link to AppStorage BEFORE
    // loadContent, so this page reads it here instead of waiting for an event.
    const storedTarget: string = AppStorage.get<string>('ch63.link.target') ?? ''
    if (storedTarget.length > 0) {
      this.target = storedTarget
      this.source = AppStorage.get<string>('ch63.link.source') ?? ''
      const storedRaw: string = AppStorage.get<string>('ch63.link.raw') ?? ''
      if (storedRaw.length > 0) {
        this.rawLink = storedRaw
      }
      const storedParams: Object | undefined = AppStorage.get<Object>('ch63.link.params')
      this.paramText = storedParams === undefined ? '' : JSON.stringify(storedParams)
      this.phase = 'onCreate: loadContent -> AppStorage (real cold start)'
      this.appendLog('cold start read AppStorage target=' + storedTarget)
    }
  }

  aboutToDisappear(): void {
    emitter.off<Ch63LinkResult>(CH63_OPEN_EVENT, this.listener)
  }

  private publish(raw: string, isCold: boolean): void {
    // Local simulation only: avoid constructing Want here. The real Want is
    // delivered by the framework to onCreate / onNewWant on the Ability side.
    const params: Record<string, Object> = {}
    params['issue'] = 61
    params['from'] = 'ch63receive'
    const result: Ch63LinkResult = parseLink(raw)
    const payload: emitter.GenericEventData<Ch63LinkResult> = { data: result }
    emitter.emit<Ch63LinkResult>(CH63_OPEN_EVENT, payload)

    this.phase = isCold
      ? 'onCreate: loadContent once, then emit'
      : 'onNewWant: no loadContent, emit only'
    this.appendLog((isCold ? 'cold' : 'hot') + ' uri=' + raw + ' params=' + JSON.stringify(params))
  }

  build() {
    Scroll() {
      Column() {
        Text('接收：want.uri + 冷/热启动')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 4 })

        Text('EntryAbility 的真实 onCreate / onNewWant 会把解析结果发到 CH63_OPEN_EVENT；本页也提供两个按钮本地模拟两条分支，便于观察页面栈是否重置。')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')

        TextInput({ text: this.rawLink })
          .width('92%')
          .fontSize(13)
          .margin({ top: 12 })
          .onChange((value: string) => {
            this.rawLink = value
          })

        Row({ space: 8 }) {
          Button('模拟冷启动 onCreate')
            .fontSize(14)
            .backgroundColor('#1565C0')
            .onClick(() => this.publish(this.rawLink, true))
          Button('模拟热启动 onNewWant')
            .fontSize(14)
            .backgroundColor('#7B1FA2')
            .onClick(() => this.publish(this.rawLink, false))
        }
        .width('92%')
        .margin({ top: 8 })

        Text(this.phase)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#C62828')
          .width('92%')
          .margin({ top: 12 })

        Column({ space: 4 }) {
          Text('target：' + this.target).fontSize(13)
          Text('source：' + this.source).fontSize(13)
          Text('params：' + this.paramText).fontSize(12).fontColor('#666')
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .margin({ top: 6 })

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

        Text('热启动千万别再 loadContent：那会重建 WindowStage 上的页面栈，用户当前填的内容全丢。')
          .fontSize(12)
          .fontColor('#317af7')
          .width('92%')
          .margin({ top: 12 })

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
