import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { avSession } from '@kit.AVSessionKit'
import { BusinessError } from '@kit.BasicServicesKit'

// Chapter 56 §2: position + updateTime.
//
// AVPlaybackState.position is NOT a live playhead. It is a snapshot:
//   elapsedTime = where the playhead was
//   updateTime  = the system clock (Date.now()) when that snapshot was taken
// The media center interpolates from there using speed. Report updateTime: 0
// and the system extrapolates from 1970 — the progress bar jumps to the end
// and stays there. This page proves it with getRealPlaybackPositionSync().
@Entry
@Component
struct Ch56Position {
  @State status: string = 'idle'
  @State baseElapsed: number = 0
  @State baseUpdate: number = 0
  @State reportedState: number = -1
  @State realPos: number = 0
  @State statePos: number = 0
  @State sampleCount: number = 0
  @State sinceText: string = '尚未上报'
  @State hasReported: boolean = false
  @State logs: string[] = []

  private session?: avSession.AVSession
  private controller?: avSession.AVSessionController
  private timer: number = -1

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
    this.logs = this.logs.concat([line])
    if (this.logs.length > 6) {
      this.logs = this.logs.slice(this.logs.length - 6, this.logs.length)
    }
  }

  private async setup(): Promise<void> {
    try {
      const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
      const s: avSession.AVSession = await avSession.createAVSession(ctx, 'Ch56Position', 'audio')
      this.session = s
      await s.setAVMetadata({
        assetId: 'ch56-position',
        title: 'position / updateTime 实验',
        artist: 'cc',
        duration: 180000
      })
      this.controller = await s.getController()
      await s.activate()
      this.status = 'active，点下面的按钮开始实验'
      this.log('session ready, duration=180000ms')

      // Sample what the system believes every 500 ms. This is the number the
      // progress bar in the control center is drawn from.
      this.timer = setInterval(() => {
        this.sample()
      }, 500)
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.status = 'setup failed ' + e.code + ': ' + e.message
      this.log(this.status)
    }
  }

  private sample(): void {
    if (!this.controller) {
      return
    }
    try {
      this.realPos = this.controller.getRealPlaybackPositionSync()
      const st: avSession.AVPlaybackState = this.controller.getAVPlaybackStateSync()
      this.statePos = st.position ? st.position.elapsedTime : -1
      this.reportedState = st.state === undefined ? -1 : st.state
      this.sampleCount = this.sampleCount + 1
      // Keep this string as state: the build pass only re-evaluates Text nodes
      // whose bound state actually changed, so a getter would freeze at 0.0s.
      if (!this.hasReported) {
        this.sinceText = '尚未上报'
      } else if (this.baseUpdate === 0) {
        this.sinceText = 'updateTime=0，系统判定快照无效'
      } else {
        this.sinceText = ((Date.now() - this.baseUpdate) / 1000).toFixed(1) + ' s 前上报'
      }
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('sample failed ' + e.code + ': ' + e.message)
    }
  }

  // The correct report: snapshot + real system clock.
  private async reportCorrect(): Promise<void> {
    if (!this.session) {
      return
    }
    const now: number = Date.now()
    try {
      await this.session.setAVPlaybackState({
        state: avSession.PlaybackState.PLAYBACK_STATE_PLAY,
        speed: 1,
        position: { elapsedTime: 30000, updateTime: now }
      })
      this.baseElapsed = 30000
      this.baseUpdate = now
      this.hasReported = true
      this.status = '正确上报：30s + Date.now()'
      this.log('report elapsed=30000 updateTime=' + now + ' (now)')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('report failed ' + e.code + ': ' + e.message)
    }
  }

  // The wrong report: same elapsedTime, zero timestamp.
  private async reportWrong(): Promise<void> {
    if (!this.session) {
      return
    }
    try {
      await this.session.setAVPlaybackState({
        state: avSession.PlaybackState.PLAYBACK_STATE_PLAY,
        speed: 1,
        position: { elapsedTime: 30000, updateTime: 0 }
      })
      this.baseElapsed = 30000
      this.baseUpdate = 0
      this.hasReported = true
      this.status = '错误上报：30s + updateTime=0'
      this.log('report elapsed=30000 updateTime=0')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('report failed ' + e.code + ': ' + e.message)
    }
  }

  // Pause at the position the system currently believes, then freeze it.
  private async pauseHere(): Promise<void> {
    if (!this.session) {
      return
    }
    const frozen: number = this.realPos
    try {
      await this.session.setAVPlaybackState({
        state: avSession.PlaybackState.PLAYBACK_STATE_PAUSE,
        speed: 1,
        position: { elapsedTime: frozen, updateTime: Date.now() }
      })
      this.baseElapsed = frozen
      this.baseUpdate = Date.now()
      this.hasReported = true
      this.status = '已暂停在 ' + this.formatMs(frozen)
      this.log('pause at ' + frozen + 'ms')
    } catch (err) {
      const e: BusinessError = err as BusinessError
      this.log('pause failed ' + e.code + ': ' + e.message)
    }
  }

  private stateName(): string {
    if (!this.hasReported) {
      return '尚未上报'
    }
    switch (this.reportedState) {
      case avSession.PlaybackState.PLAYBACK_STATE_PLAY:
        return 'PLAY'
      case avSession.PlaybackState.PLAYBACK_STATE_PAUSE:
        return 'PAUSE'
      case avSession.PlaybackState.PLAYBACK_STATE_STOP:
        return 'STOP'
      case avSession.PlaybackState.PLAYBACK_STATE_PREPARE:
        return 'PREPARE'
      case avSession.PlaybackState.PLAYBACK_STATE_INITIAL:
        return 'INITIAL'
      default:
        return 'state=' + this.reportedState
    }
  }

  private formatMs(ms: number): string {
    if (ms < 0) {
      return '-'
    }
    const totalSec: number = Math.floor(ms / 1000)
    const h: number = Math.floor(totalSec / 3600)
    const m: number = Math.floor((totalSec % 3600) / 60)
    const s: number = totalSec % 60
    const mm: string = m < 10 ? '0' + m : '' + m
    const ss: string = s < 10 ? '0' + s : '' + s
    return h > 0 ? h + 'h ' + mm + 'm ' + ss + 's' : mm + 'm ' + ss + 's'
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
        Text('② position 与 updateTime')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 8, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#F5F5F5')

      Scroll() {
        Column({ space: 10 }) {
          Text(this.status)
            .fontSize(13)
            .fontColor('#1565C0')
            .width('100%')
            .textAlign(TextAlign.Start)

          // The two numbers side by side — this is the whole point.
          Column({ space: 6 }) {
            Text('系统认为的播放位置（进度条画的就是它）')
              .fontSize(12)
              .fontColor('#666')
              .width('100%')
            Text(this.formatMs(this.realPos))
              .fontSize(30)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.hasReported && this.baseUpdate === 0 ? '#C62828' : '#2E7D32')
              .width('100%')
            Text('原始值：' + this.realPos + ' ms')
              .fontSize(11)
              .fontColor('#999')
              .width('100%')
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#F7F7F7')
          .borderRadius(8)

          Row() {
            Text('我们上报的基准')
              .fontSize(12)
              .fontColor('#666')
              .width(100)
            Text(this.formatMs(this.baseElapsed) + '  @ ' + (this.baseUpdate === 0 ? 'updateTime=0' : 'Date.now()=' + this.baseUpdate))
              .fontSize(12)
              .layoutWeight(1)
          }
          .width('100%')

          Row() {
            Text('距上次上报')
              .fontSize(12)
              .fontColor('#666')
              .width(100)
            Text(this.sinceText)
              .fontSize(12)
              .layoutWeight(1)
          }
          .width('100%')

          Row() {
            Text('会话状态')
              .fontSize(12)
              .fontColor('#666')
              .width(100)
            Text(this.stateName() + ' · 采样 ' + this.sampleCount + ' 次')
              .fontSize(12)
              .layoutWeight(1)
          }
          .width('100%')

          Row({ space: 8 }) {
            Button('正确上报')
              .fontSize(12)
              .layoutWeight(1)
              .backgroundColor('#2E7D32')
              .onClick(() => this.reportCorrect())
            Button('错误上报')
              .fontSize(12)
              .layoutWeight(1)
              .backgroundColor('#C62828')
              .onClick(() => this.reportWrong())
            Button('就地暂停')
              .fontSize(12)
              .layoutWeight(1)
              .backgroundColor('#EF6C00')
              .onClick(() => this.pauseHere())
          }
          .width('100%')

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

          Text('实测（API 24 模拟器）：正确上报 30s 后约 4 秒读到 33889ms；把 updateTime 改成 0，同一份 elapsedTime 立刻读回 0ms——系统判定快照无效，进度条归零。再点一次正确上报，数字立刻回到 30 秒并继续走。暂停时把当前推算值写回 elapsedTime，进度就停住了。')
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
