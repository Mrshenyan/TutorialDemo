import { router } from '@kit.ArkUI'

// Demo card data. ArkTS strict mode requires a declared shape for object literals.
interface BpCard {
  id: number,
  color: string
}

// Breakpoint grid demo: WindowSize measures the window, ComponentSize measures
// the component itself. A narrow parent makes the two references diverge.
@Entry
@Component
struct Ch61Breakpoint {
  @State private bpWindow: string = '-'
  @State private bpComponent: string = '-'
  @State private windowAreaW: number = 0
  @State private innerAreaW: number = 0
  private cards: BpCard[] = [
    { id: 1, color: '#1565C0' },
    { id: 2, color: '#2E7D32' },
    { id: 3, color: '#7B1FA2' },
    { id: 4, color: '#EF6C00' },
    { id: 5, color: '#00838F' },
    { id: 6, color: '#C62828' }
  ]

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('断点栅格：阈值按内容，不按设备')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16, bottom: 2 })

        Text('阈值 320 / 600 / 840vp 描述的是"内容能排几列"，不是"手机 / 平板 / 桌面"。同一个 600vp 容器，在手机分屏和平板抽屉里都应得到 sm。')
          .fontSize(12)
          .fontColor('#666')
          .width('92%')

        Row({ space: 16 }) {
          Text('WindowSize → ' + this.bpWindow)
            .fontSize(14)
            .fontColor('#1565C0')
            .fontWeight(FontWeight.Medium)
          Text('ComponentSize → ' + this.bpComponent)
            .fontSize(14)
            .fontColor('#EF6C00')
            .fontWeight(FontWeight.Medium)
        }
        .width('92%')
        .margin({ top: 4 })

        Text('外层 GridRow（reference: WindowSize），实测宽度 ' + Math.round(this.windowAreaW) + 'vp')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')

        // Full-width grid: columns grow from 2 to 12 as the window grows.
        GridRow({
          columns: { xs: 2, sm: 4, md: 8, lg: 12 },
          breakpoints: {
            value: ['320vp', '600vp', '840vp'],
            reference: BreakpointsReference.WindowSize
          },
          gutter: 12
        }) {
          ForEach(this.cards, (item: BpCard) => {
            GridCol({ span: { xs: 2, sm: 2, md: 4, lg: 6 } }) {
              Column() {
                Text('卡片 ' + item.id)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                Text('span xs2 sm2 md4 lg6')
                  .fontSize(10)
                  .fontColor('#E0E0E0')
              }
              .width('100%')
              .height(60)
              .justifyContent(FlexAlign.Center)
              .backgroundColor(item.color)
              .borderRadius(6)
            }
          }, (item: BpCard) => item.id.toString())
        }
        .width('100%')
        .padding({ left: 12, right: 12 })
        .onBreakpointChange((b: string) => {
          this.bpWindow = b
        })
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.windowAreaW = Number(newValue.width)
        })

        Text('gutter/padding 算法：可用宽 = 容器宽 - 2×padding，每栏 = (可用宽 - (列数-1)×gutter) / 列数。注意 GridRowOptions 没有 margin 字段，外边距用 padding。左右 padding 12 + gutter 12 + 12 栏时，840vp 容器可用宽 816vp，每栏 = 57vp。')
          .fontSize(12)
          .fontColor('#666')
          .width('92%')
          .margin({ top: 6 })

        Text('内层窄容器（60% 宽）：同一个 GridRow 换成 ComponentSize，断点只看自己 ' + Math.round(this.innerAreaW) + 'vp')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')
          .margin({ top: 8 })

        // Same thresholds, but the reference is the parent component width.
        Column() {
          GridRow({
            columns: { xs: 2, sm: 4, md: 8, lg: 12 },
            breakpoints: {
              value: ['320vp', '600vp', '840vp'],
              reference: BreakpointsReference.ComponentSize
            },
            gutter: 12
          }) {
            ForEach(this.cards, (item: BpCard) => {
              GridCol({ span: { xs: 2, sm: 2, md: 4, lg: 6 } }) {
                Text('Inner ' + item.id)
                  .fontSize(11)
                  .fontColor('#FFFFFF')
                  .width('100%')
                  .height(40)
                  .textAlign(TextAlign.Center)
                  .backgroundColor(item.color)
                  .borderRadius(4)
              }
            }, (item: BpCard) => item.id.toString())
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
          .onBreakpointChange((b: string) => {
            this.bpComponent = b
          })
          .onAreaChange((oldValue: Area, newValue: Area) => {
            this.innerAreaW = Number(newValue.width)
          })
        }
        .width('60%')
        .padding(8)
        .backgroundColor('#FAFAFA')
        .border({ width: 1, color: '#DDD' })
        .borderRadius(8)

        Text('分屏 / 抽屉场景里，窗口可能还是 840vp（lg），但内容容器被挤到 500vp。此时 WindowSize 给 lg、ComponentSize 给 sm：抽屉内部的列表必须按 sm 排，否则一行的卡片会被挤成条。')
          .fontSize(12)
          .fontColor('#317af7')
          .width('92%')
          .margin({ top: 8 })

        Text('offset 演示：md 档第二列整体右移 1 栏')
          .fontSize(12)
          .fontColor('#888')
          .width('92%')
          .margin({ top: 8 })

        GridRow({
          columns: { xs: 2, sm: 4, md: 8, lg: 12 },
          breakpoints: {
            value: ['320vp', '600vp', '840vp'],
            reference: BreakpointsReference.WindowSize
          },
          gutter: 12
        }) {
          GridCol({ span: { xs: 1, sm: 2, md: 3, lg: 4 } }) {
            Text('A').fontSize(12).fontColor('#FFF').width('100%').height(36)
              .textAlign(TextAlign.Center).backgroundColor('#1565C0').borderRadius(4)
          }
          GridCol({ span: { xs: 1, sm: 2, md: 3, lg: 4 }, offset: { md: 1 } }) {
            Text('B (md offset 1)').fontSize(12).fontColor('#FFF').width('100%').height(36)
              .textAlign(TextAlign.Center).backgroundColor('#EF6C00').borderRadius(4)
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12 })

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
