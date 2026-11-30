import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { avSession } from '@kit.AVSessionKit'
import { BusinessError } from '@kit.BasicServicesKit'

// Chapter 56 §1: the minimal AVSession loop.
//
// Three calls decide whether the system media center knows you exist:
//   setAVMetadata      -> what is shown (title / artist / cover)
//   setAVPlaybackState -> what the system believes you are doing (state / position)
//   activate           -> register the session with the media center
// Skip any one of them and the control center card either never appears or
// shows a shell with no text.
@Entry
@Component
struct Ch56Basic {
  @State sessionId: string = '(未创建)'
  @State active: boolean = false
  @State title: string = '夜航西飞'
  @State artist: string = 'cc'
  @State status: string = 'idle'
  @State validCommands: string = '(未查询)'
  @State logs: string[] = []

  private session?: avSession.AVSession
  private controller?: avSession.AVSessionController
  private readonly titles: string[] = ['夜航西飞', '旧唱片', '第七个夏天']

  aboutToAppear(): void {
    this.createSession()
  }

  aboutToDisappear(): void {
    // A UIAbility owns at most one AVSession. Leaving the page without
    // destroying it means the next page's createAVSession() will fail with
    // 6600101 — the session service still holds the old tag.
    this.controller?.destroy().catch(() => {})
    this.controller = undefined
    this.session?.destroy().catch(() => {})
    this.session = undefined
  }

  private log(line: string): void {
    this.logs = this.logs.concat(['[' + this.now() + '] ' + line])
    if (this.logs.length > 8) {
      this.logs = this.logs.slice(this.logs.length - 8, this.logs.length)
    }
  }

  private now(): string {
    const d: Date = new Date()
    const mm: string = d.getMinutes() < 10 ? '0' + d.getMinutes() : '' + d.getMinutes()
    const ss: string = d.getSeconds() < 10 ? '0' + d.getSeconds() : '' + d.getSeconds()
    return mm + ':' + ss
  }

  private async createSession(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
      const s: avSession.AVSession = await avSession.createAVSession(ctx, 'Ch56Basic', 'audio')
      this.session = s
      this.sessionId = s.sessionId
      this.log('createAVSession ok, sessionId=' + s.sessionId)

      // 1) Metadata. assetId is mandatory; everything else is optional but the
      //    control center will render empty lines for whatever you omit.
      const meta: avSession.AVMetadata = {
        assetId: 'ch56-track-001',
        title: this.title,
        artist: this.artist,
        album: '跟着cc一起学鸿蒙开发',
        duration: 214000
      }
      await s.setAVMetadata(meta)
      this.log('setAVMetadata ok (title/artist/album/duration)')

      // 2) Playback state. Note updateTime: Date.now() — §2 explains why.
      const state: avSession.AVPlaybackState = {
        state: avSession.PlaybackState.PLAYBACK_STATE_PAUSE,
        position: { elapsedTime: 0, updateTime: Date.now() },
        speed: 1,
        loopMode: avSession.LoopMode.LOOP_MODE_SEQUENCE
      }
      await s.setAVPlaybackState(state)
      this.log('setAVPlaybackState ok (PAUSE @ 0ms)')

      // 3) Activate. Before this line the session exists but is invisible.
      await s.activate()
      this.active = true
      this.status = 'active'
      this.log('activate ok — 下拉控制中心应出现卡片')

      // A session's own controller needs no system permission (unlike
      // avSession.createController, which requires MANAGE_MEDIA_RESOURCES).
      this.controller = await s.getController()
      this.log('getController ok, controller.sessionId=' + this.controller.sessionId)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.status = 'create failed'
      this.log('失败 ' + e.code + ': ' + e.message)
    }
  }

  private async setTitle(value: string): Promise<void> {
    this.title = value
    if (!this.session) {
      return
    }
    try {
      const meta: avSession.AVMetadata = {
        assetId: 'ch56-track-001',
        title: value,
        artist: this.artist,
        album: '跟着cc一起学鸿蒙开发',
        duration: 214000
      }
      await this.session.setAVMetadata(meta)
      this.log('setAVMetadata 更新标题 -> ' + value)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('更新失败 ' + e.code + ': ' + e.message)
    }
  }

  // The valid command list is derived from what the session has registered.
  // Register nothing -> empty list -> the media center greys out every button.
  private async queryValidCommands(): Promise<void> {
    if (!this.controller) {
      this.validCommands = '(controller 未就绪)'
      return
    }
    try {
      const cmds: Array<avSession.AVControlCommandType> = await this.controller.getValidCommands()
      this.validCommands = cmds.length === 0 ? '(空 — 一个回调都没注册)' : cmds.join(' / ')
      this.log('getValidCommands -> [' + cmds.join(',') + ']')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('getValidCommands 失败 ' + e.code + ': ' + e.message)
    }
  }

  private async reactivate(): Promise<void> {
    if (!this.session) {
      this.log('会话已销毁，无法重新激活')
      return
    }
    try {
      await this.session.activate()
      this.active = true
      this.status = 'active'
      this.log('activate ok — 卡片重新可控')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('activate 失败 ' + e.code + ': ' + e.message)
    }
  }

  private async deactivate(): Promise<void> {
    try {
      await this.session?.deactivate()
      this.active = false
      this.status = 'inactive'
      this.log('deactivate ok — 卡片仍在，但状态变成不可控')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('deactivate 失败 ' + e.code + ': ' + e.message)
    }
  }

  private async destroySession(): Promise<void> {
    try {
      await this.controller?.destroy()
      this.controller = undefined
      await this.session?.destroy()
      this.session = undefined
      this.active = false
      this.status = 'destroyed'
      this.sessionId = '(已销毁)'
      this.log('destroy ok — 控制中心卡片消失')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('destroy 失败 ' + e.code + ': ' + e.message)
    }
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
        Text('① 最小闭环')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 8, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#F5F5F5')

      Scroll() {
        Column({ space: 10 }) {
          Row() {
            Text('状态')
              .fontSize(13)
              .fontColor('#666')
              .width(70)
            Text(this.status + (this.active ? ' · 已激活' : ' · 未激活'))
              .fontSize(13)
              .fontColor(this.active ? '#2E7D32' : '#999')
              .layoutWeight(1)
          }
          .width('100%')

          Text('sessionId: ' + this.sessionId)
            .fontSize(11)
            .fontColor('#888')
            .width('100%')
            .maxLines(2)

          Text('有效指令: ' + this.validCommands)
            .fontSize(12)
            .fontColor('#6A1B9A')
            .width('100%')

          Row({ space: 8 }) {
            Button('查询有效指令')
              .fontSize(12)
              .layoutWeight(1)
              .onClick(() => this.queryValidCommands())
            Button(this.active ? '反激活' : '重新激活')
              .fontSize(12)
              .layoutWeight(1)
              .backgroundColor('#EF6C00')
              .onClick(() => {
                if (this.active) {
                  this.deactivate()
                } else {
                  this.reactivate()
                }
              })
            Button('销毁')
              .fontSize(12)
              .layoutWeight(1)
              .backgroundColor('#C62828')
              .onClick(() => this.destroySession())
          }
          .width('100%')

          Divider().margin({ top: 4, bottom: 4 })

          Text('元数据（改标题，控制中心同步变）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .textAlign(TextAlign.Start)

          Row({ space: 8 }) {
            Text('标题')
              .fontSize(12)
              .width(40)
            ForEach(this.titles, (t: string) => {
              Button(t)
                .fontSize(11)
                .layoutWeight(1)
                .backgroundColor(this.title === t ? '#1565C0' : '#E8E8E8')
                .fontColor(this.title === t ? '#FFFFFF' : '#333333')
                .onClick(() => this.setTitle(t))
            }, (t: string) => t)
          }
          .width('100%')

          Row() {
            Text('歌手')
              .fontSize(12)
              .fontColor('#666')
              .width(70)
            Text(this.artist)
              .fontSize(12)
              .layoutWeight(1)
            Text('专辑')
              .fontSize(12)
              .fontColor('#666')
              .width(40)
            Text('跟着cc一起学鸿蒙开发')
              .fontSize(12)
              .layoutWeight(1)
          }
          .width('100%')

          Text('日志')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ top: 6 })
            .textAlign(TextAlign.Start)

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

          Text('试一下：先"查询有效指令"，会得到空列表——因为本页一个 on(\'play\') 都没注册。指令注册在 §3 讲。')
            .fontSize(11)
            .fontColor('#888')
            .width('100%')
            .margin({ top: 4 })
        }
        .width('100%')
        .padding(12)
      }
      .layoutWeight(1)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
  }
}
