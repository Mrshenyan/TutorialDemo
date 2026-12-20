import { router } from '@kit.ArkUI'
import { emitter } from '@kit.BasicServicesKit'
import { CH63_OPEN_EVENT, Ch63LinkResult, parseLink, safeQuery } from './Ch63LinkParser'

// Verify page: whitelist, query validation and idempotency token checks.
// A production link should also carry a signature verified with a HUKS key;
// the key stays in HUKS and is never written to disk (see ch46).
@Entry
@Component
struct Ch63Verify {
  @State private raw: string = 'https://cc.example.com/chapter/63?issue=63&from=external&token=abc123'
  @State private verdict: string = 'not checked yet'
  @State private detail: string = ''
  @State private logs: string[] = []
  private seenTokens: Set<string> = new Set<string>()

  private stamp(): string {
    return new Date().toLocaleTimeString()
  }

  private appendLog(line: string): void {
    this.logs = this.logs.concat([this.stamp() + '  ' + line])
  }

  private checkWhiteList(): void {
    const result: Ch63LinkResult = parseLink(this.raw)
    if (result.target.length === 0) {
      this.verdict = 'REJECTED: target is not in whitelist'
      this.detail = 'source=' + result.source + ' raw=' + result.raw
      this.appendLog('whitelist rejected source=' + result.source)
      return
    }
    this.verdict = 'ACCEPTED target=' + result.target
    this.detail = 'source=' + result.source + ' params=' + JSON.stringify(result.params)
    this.appendLog('whitelist ok ' + result.target)
    const payload: emitter.GenericEventData<Ch63LinkResult> = { data: result }
    emitter.emit<Ch63LinkResult>(CH63_OPEN_EVENT, payload)
  }

  private checkParams(): void {
    const issue: string = safeQuery(this.raw, 'issue')
    const from: string = safeQuery(this.raw, 'from')
    const token: string = safeQuery(this.raw, 'token')
    if (issue.length === 0 || from.length === 0 || token.length === 0) {
      this.verdict = 'REJECTED: length or charset check failed'
      this.detail = 'issue=' + issue + ' from=' + from + ' token=' + token
      this.appendLog('param check rejected')
      return
    }
    this.verdict = 'ACCEPTED: issue/from/token passed'
    this.detail = 'issue=' + issue + ' from=' + from + ' token=' + token
    this.appendLog('param check ok')
  }

  private checkReplay(): void {
    const token: string = safeQuery(this.raw, 'token')
    if (token.length === 0) {
      this.verdict = 'REJECTED: no usable token'
      this.detail = 'token must be 1-64 chars of [A-Za-z0-9_.:-]'
      return
    }
    if (this.seenTokens.has(token)) {
      this.verdict = 'REJECTED: replayed token'
      this.detail = 'token=' + token + ' was already consumed'
      this.appendLog('replay rejected token=' + token)
      return
    }
    this.seenTokens.add(token)
    this.verdict = 'ACCEPTED: first use of token'
    this.detail = 'token=' + token + ' consumed once'
    this.appendLog('token consumed ' + token)
  }

  build() {
    Scroll() {
      Column() {
        Text('安全校验：白名单 / 参数 / 幂等')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 4 })

        Text('外部链接完全可控。target 必须白名单映射，query 必须限长限字符集，敏感操作还要签名与一次性 token。')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')

        TextInput({ text: this.raw })
          .width('92%')
          .fontSize(13)
          .margin({ top: 12 })
          .onChange((value: string) => {
            this.raw = value
          })

        Column({ space: 8 }) {
          Button('解析 + 白名单')
            .width('92%')
            .backgroundColor('#1565C0')
            .onClick(() => this.checkWhiteList())
          Button('参数长度 / 字符集')
            .width('92%')
            .backgroundColor('#EF6C00')
            .onClick(() => this.checkParams())
          Button('一次性 token（连点两次）')
            .width('92%')
            .backgroundColor('#7B1FA2')
            .onClick(() => this.checkReplay())
        }
        .margin({ top: 10 })

        Text(this.verdict)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#C62828')
          .width('92%')
          .margin({ top: 12 })

        Text(this.detail)
          .fontSize(12)
          .fontColor('#666')
          .width('92%')

        Text('签名方案：链接带 nonce + timestamp + sign，端侧用 HMAC-SHA256 校验；密钥放 HUKS，签名串随 Want.parameters 传入，不落盘、不进日志（串 ch46）。')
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
