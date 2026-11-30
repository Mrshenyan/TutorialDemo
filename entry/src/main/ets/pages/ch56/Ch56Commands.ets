import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { avSession } from '@kit.AVSessionKit'
import { BusinessError } from '@kit.BasicServicesKit'

// Chapter 56 §3: the command loop.
//
// The media center does not call your player. It sends an AVControlCommand to
// the session; the session forwards it to whichever callback you registered.
// No callback -> the command is not in getValidCommands() -> the button is
// greyed out, and a controller that sends it anyway is rejected at parameter
// check with 401 "invalid command" (measured on API 24).
//
// This page plays a fake player (a timer, not AVPlayer) so every command is
// observable, then drives it with the session's own controller.
@Entry
@Component
struct Ch56Commands {
  @State playing: boolean = false
  @State positionMs: number = 0
  @State durationMs: number = 180000
  @State speed: number = 1
  @State trackIndex: number = 0
  @State loopMode: number = 0
  @State validCommands: string = '(查询中)'
  @State logs: string[] = []
  @State syncCount: number = 0

  private session?: avSession.AVSession
  private controller?: avSession.AVSessionController
  private timer: number = -1
  private tick: number = 0

  private readonly titles: string[] = ['夜航西飞', '雨落在旧唱片上', '第七个夏天']
  private readonly durations: number[] = [180000, 200000, 165000]

  aboutToAppear(): void {
    this.setup()
  }

  aboutToDisappear(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer)
      this.timer = -1
    }
    this.controller?.destroy().catch(() => {})
    this.controller = undefined
    this.session?.destroy().catch(() => {})
    this.session = undefined
  }

  private log(line: string): void {
    this.logs = this.logs.concat([this.stamp() + ' ' + line])
    if (this.logs.length > 12) {
      this.logs = this.logs.slice(this.logs.length - 12, this.logs.length)
    }
  }

  private stamp(): string {
    const d: Date = new Date()
    const mm: string = d.getMinutes() < 10 ? '0' + d.getMinutes() : '' + d.getMinutes()
    const ss: string = d.getSeconds() < 10 ? '0' + d.getSeconds() : '' + d.getSeconds()
    const raw: number = d.getMilliseconds()
    const ms: string = raw < 10 ? '00' + raw : (raw < 100 ? '0' + raw : '' + raw)
    return mm + ':' + ss + '.' + ms
  }

  private async setup(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
      const s: avSession.AVSession = await avSession.createAVSession(ctx, 'Ch56Commands', 'audio')
      this.session = s

      // Queue: the media center's "next / previous" reads from here.
      const items: Array<avSession.AVQueueItem> = [
        { itemId: 0, description: { assetId: 't0', title: this.titles[0], artist: 'cc', duration: this.durations[0] } },
        { itemId: 1, description: { assetId: 't1', title: this.titles[1], artist: 'cc', duration: this.durations[1] } },
        { itemId: 2, description: { assetId: 't2', title: this.titles[2], artist: 'cc', duration: this.durations[2] } }
      ]
      await s.setAVQueueItems(items)
      await s.setAVQueueTitle('跟着cc一起学鸿蒙开发 · 示例歌单')
      this.log('setAVQueueItems ok (3 tracks)')

      await this.pushMetadata()

      // Register the command handlers. Every on() below adds a command to the
      // valid list; anything not registered here will be rejected upstream.
      s.on('play', () => {
        this.playing = true
        this.log('session <- play')
        this.syncState('PLAY')
      })
      s.on('pause', () => {
        this.playing = false
        this.log('session <- pause')
        this.syncState('PAUSE')
      })
      s.on('stop', () => {
        this.playing = false
        this.positionMs = 0
        this.log('session <- stop')
        this.syncState('STOP')
      })
      s.on('playNext', () => {
        this.log('session <- playNext')
        this.switchTrack(1)
      })
      s.on('playPrevious', () => {
        this.log('session <- playPrevious')
        this.switchTrack(-1)
      })
      s.on('seek', (time: number) => {
        this.positionMs = time
        this.log('session <- seek ' + time + 'ms')
        this.syncState(this.playing ? 'PLAY' : 'PAUSE')
      })
      s.on('setSpeed', (value: number) => {
        this.speed = value
        this.log('session <- setSpeed ' + value + 'x')
        this.syncState(this.playing ? 'PLAY' : 'PAUSE')
      })
      s.on('setLoopMode', (mode: avSession.LoopMode) => {
        this.loopMode = mode
        this.log('session <- setLoopMode ' + mode)
        this.syncState(this.playing ? 'PLAY' : 'PAUSE')
      })

      this.controller = await s.getController()
      await s.activate()
      this.log('session active, id=' + s.sessionId)
      await this.refreshValidCommands()

      // Fake playhead: the real app would read AVPlayer's timeUpdate instead.
      this.timer = setInterval(() => {
        this.advance()
      }, 200)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('setup failed ' + e.code + ': ' + e.message)
    }
  }

  private async pushMetadata(): Promise<void> {
    if (!this.session) {
      return
    }
    try {
      await this.session.setAVMetadata({
        assetId: 't' + this.trackIndex,
        title: this.titles[this.trackIndex],
        artist: 'cc',
        album: '跟着cc一起学鸿蒙开发',
        duration: this.durations[this.trackIndex]
      })
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('setAVMetadata failed ' + e.code + ': ' + e.message)
    }
  }

  private async syncState(name: string): Promise<void> {
    if (!this.session) {
      return
    }
    this.durationMs = this.durations[this.trackIndex]
    let st: avSession.PlaybackState = avSession.PlaybackState.PLAYBACK_STATE_PAUSE
    if (name === 'PLAY') {
      st = avSession.PlaybackState.PLAYBACK_STATE_PLAY
    } else if (name === 'STOP') {
      st = avSession.PlaybackState.PLAYBACK_STATE_STOP
    }
    try {
      await this.session.setAVPlaybackState({
        state: st,
        speed: this.speed,
        loopMode: this.loopMode,
        activeItemId: this.trackIndex,
        position: { elapsedTime: this.positionMs, updateTime: Date.now() }
      })
      this.syncCount = this.syncCount + 1
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('sync failed ' + e.code + ': ' + e.message)
    }
  }

  private advance(): void {
    if (!this.playing) {
      return
    }
    this.positionMs = this.positionMs + 200 * this.speed
    if (this.positionMs >= this.durations[this.trackIndex]) {
      if (this.loopMode === avSession.LoopMode.LOOP_MODE_SINGLE) {
        this.positionMs = 0
      } else {
        this.switchTrack(1)
        return
      }
    }
    // Reporting every 200 ms would be silly; the system interpolates between
    // snapshots, so once per second is plenty.
    this.tick = this.tick + 1
    if (this.tick % 5 === 0) {
      this.syncState('PLAY')
    }
  }

  private async switchTrack(step: number): Promise<void> {
    const count: number = this.titles.length
    this.trackIndex = (this.trackIndex + step + count) % count
    this.positionMs = 0
    this.durationMs = this.durations[this.trackIndex]
    await this.pushMetadata()
    this.syncState(this.playing ? 'PLAY' : 'PAUSE')
    this.log('track -> [' + this.trackIndex + '] ' + this.titles[this.trackIndex])
  }

  private async refreshValidCommands(): Promise<void> {
    if (!this.controller) {
      return
    }
    try {
      const cmds: Array<avSession.AVControlCommandType> = await this.controller.getValidCommands()
      this.validCommands = cmds.join(' / ')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.validCommands = 'query failed ' + e.code
    }
  }

  // Send a command *as the media center would*. The session's own controller
  // is the only way to do this without MANAGE_MEDIA_RESOURCES (system only).
  private async send(cmd: avSession.AVControlCommandType, param?: number): Promise<void> {
    if (!this.controller) {
      return
    }
    try {
      const command: avSession.AVControlCommand = { command: cmd }
      if (param !== undefined) {
        command.parameter = param
      }
      this.log('controller -> ' + cmd + (param === undefined ? '' : ' ' + param))
      await this.controller.sendControlCommand(command)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('controller -> ' + cmd + ' REJECTED ' + e.code + ': ' + e.message)
    }
  }

  private formatMs(ms: number): string {
    const totalSec: number = Math.floor(ms / 1000)
    const m: number = Math.floor(totalSec / 60)
    const s: number = totalSec % 60
    const mm: string = m < 10 ? '0' + m : '' + m
    const ss: string = s < 10 ? '0' + s : '' + s
    return mm + ':' + ss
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
        Text('③ 指令闭环')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
        Text(this.playing ? '▶' : 'Ⅱ')
          .fontSize(14)
          .fontColor('#2E7D32')
      }
      .width('100%')
      .padding({ left: 8, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#F5F5F5')

      Scroll() {
        Column({ space: 10 }) {
          Column({ space: 4 }) {
            Text('[' + this.trackIndex + '] ' + this.titles[this.trackIndex])
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .width('100%')
            Text(this.formatMs(this.positionMs) + ' / ' + this.formatMs(this.durationMs) + '   ' + this.speed + 'x   loop=' + this.loopMode)
              .fontSize(12)
              .fontColor('#666')
              .width('100%')
          }
          .width('100%')
          .padding(10)
          .backgroundColor('#F7F7F7')
          .borderRadius(8)

          Text('有效指令：' + this.validCommands)
            .fontSize(11)
            .fontColor('#6A1B9A')
            .width('100%')

          Text('控制端（模拟媒体中心下发）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .textAlign(TextAlign.Start)

          Row({ space: 6 }) {
            Button('play')
              .fontSize(11)
              .layoutWeight(1)
              .onClick(() => this.send('play'))
            Button('pause')
              .fontSize(11)
              .layoutWeight(1)
              .onClick(() => this.send('pause'))
            Button('stop')
              .fontSize(11)
              .layoutWeight(1)
              .onClick(() => this.send('stop'))
            Button('next')
              .fontSize(11)
              .layoutWeight(1)
              .onClick(() => this.send('playNext'))
          }
          .width('100%')

          Row({ space: 6 }) {
            Button('prev')
              .fontSize(11)
              .layoutWeight(1)
              .onClick(() => this.send('playPrevious'))
            Button('seek 60s')
              .fontSize(11)
              .layoutWeight(1)
              .onClick(() => this.send('seek', 60000))
            Button('2x')
              .fontSize(11)
              .layoutWeight(1)
              .onClick(() => this.send('setSpeed', 2))
            Button('未注册')
              .fontSize(11)
              .layoutWeight(1)
              .backgroundColor('#C62828')
              .onClick(() => this.send('toggleFavorite', 0))
          }
          .width('100%')

          Row({ space: 8 }) {
            Button('刷新有效指令')
              .fontSize(12)
              .layoutWeight(1)
              .backgroundColor('#6A1B9A')
              .onClick(() => this.refreshValidCommands())
            Text('已同步 ' + this.syncCount + ' 次')
              .fontSize(11)
              .fontColor('#999')
              .layoutWeight(1)
          }
          .width('100%')

          Text('日志（左=控制端，右=会话回调）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .width('100%')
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

          Text('点"未注册"实测：toggleFavorite 没写回调，它就不在有效指令里，控制端发过去在参数校验就被拒（401 invalid command）。这就是"锁屏按钮为什么是灰的"的标准答案。')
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
