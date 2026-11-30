import { router } from '@kit.ArkUI'
import { webview } from '@kit.ArkWeb'
import { BusinessError } from '@kit.BasicServicesKit'

// Chapter 54 §1: WebMessagePort, a real two-way channel.
//
// ch30's javaScriptProxy lets JS call a native object. The other direction was
// runJavaScript('...string...') — fine for one-shot commands, bad for anything
// frequent. createWebMessagePorts() gives you a pair of ports: keep one, hand
// the other to the page, then both sides postMessage with no string escaping.
@Entry
@Component
struct Ch54Port {
  @State portReady: boolean = false
  @State txCount: number = 0
  @State rxCount: number = 0
  @State draft: string = ''
  @State logs: string[] = []
  @State lastBurstMs: number = -1

  private controller: webview.WebviewController = new webview.WebviewController()
  private ports: Array<webview.WebMessagePort> = []
  private burstStart: number = 0
  private burstSeen: number = 0

  aboutToDisappear(): void {
    this.closePorts()
  }

  private closePorts(): void {
    this.ports.forEach((p: webview.WebMessagePort) => {
      p.close()
    })
    this.ports = []
    this.portReady = false
  }

  private log(line: string): void {
    this.logs = this.logs.concat([line])
    if (this.logs.length > 10) {
      this.logs = this.logs.slice(this.logs.length - 10, this.logs.length)
    }
  }

  // Must run after the page is loaded: the page has to have registered its
  // 'message' listener before we hand it the port.
  private setupPort(): void {
    if (this.portReady) {
      return
    }
    try {
      this.ports = this.controller.createWebMessagePorts()
      // ports[0] stays native, ports[1] travels to the page.
      this.ports[0].onMessageEvent((result: webview.WebMessage) => {
        if (typeof result === 'string') {
          this.onWebText(result as string)
        } else {
          const buf: ArrayBuffer = result as ArrayBuffer
          this.rxCount = this.rxCount + 1
          this.log('web -> native: [binary ' + buf.byteLength + ' B]')
        }
      })
      this.controller.postMessage('__init_port__', [this.ports[1]], '*')
      this.portReady = true
      this.log('端口已建立，已把 ports[1] 交给网页')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('建端口失败 ' + e.code + ': ' + e.message)
    }
  }

  private onWebText(text: string): void {
    this.rxCount = this.rxCount + 1
    if (text.indexOf('burst#') === 0) {
      this.burstSeen = this.burstSeen + 1
      if (this.burstSeen === 1) {
        this.burstStart = Date.now()
      } else if (this.burstSeen === 100) {
        this.lastBurstMs = Date.now() - this.burstStart
        this.log('网页连发 100 条：原生全部收到耗时 ' + this.lastBurstMs + ' ms')
        this.burstSeen = 0
      }
      return
    }
    this.log('web -> native: ' + text)
  }

  private sendDraft(): void {
    if (!this.portReady || this.ports.length === 0) {
      this.log('端口未就绪')
      return
    }
    const text: string = this.draft.length === 0 ? '(空消息)' : this.draft
    try {
      this.ports[0].postMessageEvent(text)
      this.txCount = this.txCount + 1
      this.log('native -> web: ' + text)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('发送失败 ' + e.code + ': ' + e.message)
    }
  }

  private sendBurst(): void {
    if (!this.portReady || this.ports.length === 0) {
      this.log('端口未就绪')
      return
    }
    const start: number = Date.now()
    for (let i = 0; i < 100; i++) {
      this.ports[0].postMessageEvent('native#' + i)
      this.txCount = this.txCount + 1
    }
    const cost: number = Date.now() - start
    this.log('原生连发 100 条：投递调用耗时 ' + cost + ' ms（不含网页处理）')
  }

  build() {
    Column() {
      Row() {
        Button('<')
          .fontSize(18)
          .width(40)
          .height(32)
          .backgroundColor(Color.Transparent)
          .fontColor('#317af7')
          .onClick(() => router.back())
        Text('① WebMessagePort')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
        Text(this.portReady ? '通道已建立' : '等待页面')
          .fontSize(12)
          .fontColor(this.portReady ? '#2E7D32' : '#999')
      }
      .width('100%')
      .padding({ left: 8, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#F5F5F5')

      Row({ space: 10 }) {
        Text('发 ' + this.txCount + ' / 收 ' + this.rxCount)
          .fontSize(12)
          .fontColor('#666')
          .layoutWeight(1)
        Text(this.lastBurstMs >= 0 ? '网页批量 100 条：' + this.lastBurstMs + ' ms' : '')
          .fontSize(11)
          .fontColor('#1565C0')
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8 })

      Row({ space: 8 }) {
        TextInput({ text: this.draft, placeholder: '给网页发一条' })
          .fontSize(13)
          .layoutWeight(1)
          .onChange((value: string) => {
            this.draft = value
          })
          .onSubmit(() => this.sendDraft())
        Button('发送')
          .fontSize(12)
          .backgroundColor('#1565C0')
          .onClick(() => this.sendDraft())
        Button('连发100')
          .fontSize(12)
          .backgroundColor('#6A1B9A')
          .onClick(() => this.sendBurst())
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8 })

      Web({ src: $rawfile('ch54_port.html'), controller: this.controller })
        .width('100%')
        .height(260)
        .margin({ top: 8 })
        .darkMode(WebDarkMode.Auto)
        .onPageEnd(() => {
          this.setupPort()
        })

      Text('日志')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .width('100%')
        .padding({ left: 12, top: 10, bottom: 4 })
        .textAlign(TextAlign.Start)

      Scroll() {
        Column({ space: 2 }) {
          ForEach(this.logs, (line: string) => {
            Text(line)
              .fontSize(11)
              .fontColor('#333')
              .width('100%')
              .textAlign(TextAlign.Start)
          }, (line: string, index: number) => index + line)
        }
        .width('100%')
        .padding(8)
        .backgroundColor('#F2F2F2')
        .borderRadius(6)
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .margin({ left: 12, right: 12, bottom: 12 })

      Text('网页上点"连发 100 条"看方向二：网页 → 原生；上面的输入框走方向一：原生 → 网页。两边都不需要字符串转义。')
        .fontSize(11)
        .fontColor('#888')
        .width('100%')
        .padding({ left: 12, right: 12, bottom: 10 })
    }
    .width('100%')
    .height('100%')
  }
}
