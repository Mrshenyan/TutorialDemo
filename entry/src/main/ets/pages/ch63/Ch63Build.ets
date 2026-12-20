import { router } from '@kit.ArkUI'
import { common, OpenLinkOptions } from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { parseLink, Ch63LinkResult } from './Ch63LinkParser'

// Typed option holder: avoids inline object literals under ArkTS strict mode.
class Ch63OpenOptions implements OpenLinkOptions {
  appLinkingOnly: boolean
  parameters: Record<string, Object>

  constructor(onlyAppLinking: boolean, parameters: Record<string, Object>) {
    this.appLinkingOnly = onlyAppLinking
    this.parameters = parameters
  }
}

// Build page: launch a link with openLink, and preview the parser result.
// AGC owns App Linking URL generation; this page only sends an existing URL.
@Entry
@Component
struct Ch63Build {
  @State private customLink: string = 'tutorial://cc.dev/chapter/61?issue=61&from=test'
  @State private httpsLink: string = 'https://cc.example.com/chapter/63?issue=63&from=build&token=abc123'
  @State private status: string = 'idle'
  @State private logs: string[] = []
  @State private previewTarget: string = ''
  @State private previewSource: string = ''
  @State private previewParams: string = ''

  private stamp(): string {
    return new Date().toLocaleTimeString()
  }

  private appendLog(line: string): void {
    this.logs = this.logs.concat([this.stamp() + '  ' + line])
  }

  private showPreview(raw: string): void {
    const result: Ch63LinkResult = parseLink(raw)
    this.previewTarget = result.target.length > 0 ? result.target : '(rejected: empty target)'
    this.previewSource = result.source
    this.previewParams = JSON.stringify(result.params)
    this.appendLog('parse source=' + result.source + ' target=' + result.target)
  }

  private async launch(link: string, onlyAppLinking: boolean): Promise<void> {
    if (link.length === 0) {
      this.status = 'link is empty'
      return
    }
    const payload: Record<string, Object> = {}
    payload['from'] = 'ch63build'
    payload['issue'] = 63
    const options: OpenLinkOptions = new Ch63OpenOptions(onlyAppLinking, payload)
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext
    try {
      await context.openLink(link, options)
      this.status = 'openLink resolved: ' + link
      this.appendLog('openLink ok only=' + onlyAppLinking)
    } catch (error) {
      const err: BusinessError = error as BusinessError
      this.status = 'openLink failed: code=' + err.code + ' ' + err.message
      this.appendLog('openLink failed code=' + err.code)
    }
  }

  build() {
    Scroll() {
      Column() {
        Text('建链与发起：openLink / hdc')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 4 })

        Text('自定义 scheme 用 appLinkingOnly=false；HTTPS AppLinking 用 true。API 23+ 不允许 AppLinking 拉起自己，错误码 16000136 会在下面状态里显示。')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')

        Text('自定义 scheme 链接').fontSize(14).margin({ top: 12 })
        TextInput({ text: this.customLink })
          .width('92%')
          .fontSize(13)
          .onChange((value: string) => {
            this.customLink = value
          })

        Row({ space: 8 }) {
          Button('发起 scheme')
            .fontSize(14)
            .backgroundColor('#1565C0')
            .onClick(() => this.launch(this.customLink, false))
          Button('预览解析')
            .fontSize(14)
            .backgroundColor('#607D8B')
            .onClick(() => this.showPreview(this.customLink))
        }
        .width('92%')
        .margin({ top: 8 })

        Text('HTTPS AppLinking 链接').fontSize(14).margin({ top: 14 })
        TextInput({ text: this.httpsLink })
          .width('92%')
          .fontSize(13)
          .onChange((value: string) => {
            this.httpsLink = value
          })

        Row({ space: 8 }) {
          Button('发起 AppLinking')
            .fontSize(14)
            .backgroundColor('#2E7D32')
            .onClick(() => this.launch(this.httpsLink, true))
          Button('预览解析')
            .fontSize(14)
            .backgroundColor('#607D8B')
            .onClick(() => this.showPreview(this.httpsLink))
        }
        .width('92%')
        .margin({ top: 8 })

        Text(this.status)
          .fontSize(13)
          .fontColor('#C62828')
          .width('92%')
          .margin({ top: 10 })

        Column({ space: 4 }) {
          Text('target：' + this.previewTarget).fontSize(13)
          Text('source：' + this.previewSource).fontSize(13)
          Text('params：' + this.previewParams).fontSize(12).fontColor('#666')
        }
        .width('92%')
        .padding(12)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .margin({ top: 8 })

        Text('模拟器可用命令：hdc shell aa start -b com.cc.tutorialdemo -a EntryAbility -U "tutorial://cc.dev/chapter/61?issue=61"')
          .fontSize(12)
          .fontColor('#317af7')
          .width('92%')
          .margin({ top: 12 })

        Text('事件记录').fontSize(14).fontWeight(FontWeight.Medium).margin({ top: 12 })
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
