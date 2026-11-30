import { router } from '@kit.ArkUI'
import { webview } from '@kit.ArkWeb'
import { BuilderNode, NodeController, NodeRenderType, RenderOptions, FrameNode } from '@kit.ArkUI'

// Chapter 54 §2: same-layer rendering, the official way.
//
// The surfaceId reported by onNativeEmbedLifecycleChange is a TEXTURE, not a
// pixel buffer. The supported way to fill it is NodeContainer + BuilderNode
// with NodeRenderType.RENDER_TYPE_TEXTURE: the BuilderNode's ArkUI tree gets
// rendered into that texture by the render service, and touches are forwarded
// back with postTouchEvent.
//
// An earlier attempt wrapped the surfaceId in OHNativeWindow and memcpy'd
// pixels; create/flush all returned 0 but nothing showed up, because the
// consumer is a texture node, not a normal buffer queue.

class EmbedBus {
  static tap(): void {
    const cur: number = AppStorage.get<number>('ch54_taps') ?? 0
    AppStorage.setOrCreate('ch54_taps', cur + 1)
  }
}

// The native content that lives inside the hole. Keep it visually distinct from
// the page so it is obvious who drew what.
@Builder
function nativeEmbedCard() {
  Column({ space: 6 }) {
    Text('原生 ArkUI 卡片')
      .fontSize(17)
      .fontWeight(FontWeight.Bold)
      .fontColor('#FFFFFF')
    Text('这块内容由 BuilderNode 渲染')
      .fontSize(11)
      .fontColor('#BBDEFB')
    Button('点我 +1')
      .fontSize(12)
      .height(30)
      .backgroundColor('#FFC107')
      .fontColor('#1A1A1A')
      .onClick(() => {
        EmbedBus.tap()
      })
  }
  .width('100%')
  .height('100%')
  .justifyContent(FlexAlign.Center)
  .backgroundColor('#0D47A1')
}

class EmbedNodeController extends NodeController {
  private surfaceId: string = ''
  private sizeW: number = 0
  private sizeH: number = 0
  private node: BuilderNode<[]> | null = null

  setSurface(surfaceId: string, widthVp: number, heightVp: number): void {
    this.surfaceId = surfaceId
    this.sizeW = widthVp
    this.sizeH = heightVp
  }

  makeNode(uiContext: UIContext): FrameNode | null {
    if (this.surfaceId.length === 0 || this.sizeW <= 0 || this.sizeH <= 0) {
      return null
    }
    const options: RenderOptions = {
      selfIdealSize: { width: this.sizeW, height: this.sizeH },
      type: NodeRenderType.RENDER_TYPE_TEXTURE,
      surfaceId: this.surfaceId
    }
    this.node = new BuilderNode(uiContext, options)
    this.node.build(wrapBuilder(nativeEmbedCard))
    return this.node.getFrameNode()
  }

  forwardTouch(event: TouchEvent): void {
    this.node?.postTouchEvent(event)
  }
}

@Entry
@Component
struct Ch54Embed {
  @State events: string[] = []
  @State createCount: number = 0
  @State updateCount: number = 0
  @State mounted: boolean = false
  @StorageLink('ch54_taps') taps: number = 0

  private controller: webview.WebviewController = new webview.WebviewController()
  private embedController: EmbedNodeController = new EmbedNodeController()

  private statusName(status: NativeEmbedStatus | undefined): string {
    if (status === undefined) {
      return 'UNKNOWN'
    }
    switch (status) {
      case NativeEmbedStatus.CREATE:
        return 'CREATE'
      case NativeEmbedStatus.UPDATE:
        return 'UPDATE'
      case NativeEmbedStatus.DESTROY:
        return 'DESTROY'
      case NativeEmbedStatus.ENTER_BFCACHE:
        return 'ENTER_BFCACHE'
      case NativeEmbedStatus.LEAVE_BFCACHE:
        return 'LEAVE_BFCACHE'
      default:
        return 'status=' + status
    }
  }

  private onEmbed(event: NativeEmbedDataInfo): void {
    const name: string = this.statusName(event.status)
    if (name === 'CREATE') {
      this.createCount = this.createCount + 1
    } else if (name === 'UPDATE') {
      this.updateCount = this.updateCount + 1
    }

    const id: string = event.embedId === undefined ? '(none)' : event.embedId
    const surface: string = event.surfaceId === undefined ? '' : event.surfaceId
    const info: NativeEmbedInfo | undefined = event.info
    const wPx: number = info === undefined || info.width === undefined ? 0 : info.width
    const hPx: number = info === undefined || info.height === undefined ? 0 : info.height

    this.events = this.events.concat([
      name + '  id=' + id + '  ' + wPx.toFixed(0) + 'x' + hPx.toFixed(0) + 'px  surface=' + (surface.length > 0 ? surface : '(none)')
    ])
    if (this.events.length > 12) {
      this.events = this.events.slice(this.events.length - 12, this.events.length)
    }

    if (surface.length > 0 && (name === 'CREATE' || name === 'UPDATE')) {
      // The framework reports px; ArkUI lays out in vp.
      const wVp: number = this.getUIContext().px2vp(wPx)
      const hVp: number = this.getUIContext().px2vp(hPx)
      this.embedController.setSurface(surface, wVp, hVp)
      this.mounted = true
      this.events = this.events.concat(['NODE  mount vp=' + wVp.toFixed(0) + 'x' + hVp.toFixed(0)])
    }
    // rebuild() re-runs makeNode(); returning null takes the node off the tree.
    this.embedController.rebuild()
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
        Text('② 同层渲染 · 原生组件')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
        Text('C' + this.createCount + ' / U' + this.updateCount + ' / 点击 ' + this.taps)
          .fontSize(11)
          .fontColor('#2E7D32')
      }
      .width('100%')
      .padding({ left: 8, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#F5F5F5')

      Scroll() {
        Column({ space: 10 }) {
          Text('网页里只有一个空的 <embed>。里面这张深蓝色卡片是 ArkUI 组件，通过 BuilderNode 以纹理形式渲染进 embed 的 surface——不是 CSS，也不是叠在 Web 上面的浮层。')
            .fontSize(12)
            .fontColor('#666')
            .width('100%')
            .textAlign(TextAlign.Start)

          Stack() {
            Web({ src: $rawfile('ch54_embed.html'), controller: this.controller })
              .enableNativeEmbedMode(true)
              .registerNativeEmbedRule('embed', 'native/button')
              .onNativeEmbedLifecycleChange((event: NativeEmbedDataInfo) => {
                this.onEmbed(event)
              })
              .onNativeEmbedGestureEvent((event: NativeEmbedTouchInfo) => {
                const ev: TouchEvent | undefined = event.touchEvent
                if (ev !== undefined) {
                  this.embedController.forwardTouch(ev)
                }
              })
              .width('100%')
              .height(300)
              .borderRadius(8)

            // Give the container a real size so the node actually gets laid out.
            // If the texture path works, nothing shows here; if it does, the
            // content is being drawn as a normal node instead of into the embed.
            NodeContainer(this.embedController)
              .width(180)
              .height(72)
              .backgroundColor('#FFCC00')
          }
          .width('100%')
          .height(300)
          .border({ width: 1, color: '#D0D5DD' })
          .borderRadius(8)

          Row({ space: 8 }) {
            Button('刷新页面')
              .fontSize(12)
              .layoutWeight(1)
              .onClick(() => this.controller.refresh())
            Button('清空日志')
              .fontSize(12)
              .layoutWeight(1)
              .backgroundColor('#6A1B9A')
              .onClick(() => {
                this.events = []
                this.createCount = 0
                this.updateCount = 0
              })
          }
          .width('100%')

          Text('组件挂载：' + (this.mounted ? '已挂载到 surface' : '等待 CREATE') + ' · 卡片点击次数 ' + this.taps)
            .fontSize(12)
            .fontColor(this.mounted ? '#2E7D32' : '#999')
            .width('100%')

          Text('生命周期日志')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .textAlign(TextAlign.Start)

          Column({ space: 2 }) {
            ForEach(this.events, (line: string) => {
              Text(line)
                .fontSize(10)
                .fontColor('#333')
                .width('100%')
                .textAlign(TextAlign.Start)
            }, (line: string, index: number) => index + line)
          }
          .width('100%')
          .padding(8)
          .backgroundColor('#F2F2F2')
          .borderRadius(6)

          Text('两个单位要换算：回调给的是 px（CSS 180x72 在这里是 630x252），BuilderNode 的 selfIdealSize 用 vp，所以 px2vp 不能省。点卡片上的按钮，触摸事件靠 onNativeEmbedGestureEvent → postTouchEvent 转进去。')
            .fontSize(11)
            .fontColor('#888')
            .width('100%')

          Text('另一条路走不通：把 surfaceId 包成 OHNativeWindow 直接 memcpy 像素，create/flush 全返回 0，画面却是空白——这个 surface 的消费方是纹理节点，不是普通 buffer 队列。')
            .fontSize(11)
            .fontColor('#888')
            .width('100%')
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
