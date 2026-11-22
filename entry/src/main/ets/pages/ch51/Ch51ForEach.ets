// Chapter 51 §H: where exactly does LazyForEach stop being lazy?
//
// Five lists, same 200 rows, same row height, same page -- so all five start
// from the same clock. Only the thing that decides "how many children do I
// need right now" differs:
//   A  List + LazyForEach, bounded height           -> a screenful
//   B  List + ForEach, bounded height               -> measured, not assumed
//   C  Scroll + Column + ForEach                    -> all 200 (real forEach)
//   D  LazyForEach in an unbounded List in a Scroll -> all 200 (A became C)
//   E  List + LazyForEach, cachedCount = total      -> all 200 (A became C)
// The cost readout is milliseconds from page start to row 200 being built. A
// healthy lazy list never builds row 200 at all, so it reports a dash -- that
// dash is the whole difference, measured rather than assumed.
import { router } from '@kit.ArkUI'
import { Ch51Stats, RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

@Component
struct Ch51FeRow {
  @Prop item: RowItem = new RowItem(0, '', '')
  @Prop kind: number = 0

  aboutToAppear(): void {
    Ch51Stats.feBump(this.kind, this.item.id)
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(10).fontColor('#999').width(26)
      Text(this.item.title).fontSize(11).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 8, right: 8 })
    .backgroundColor(Ch51Stats.feColor(this.kind))
    .borderRadius(5)
  }
}

@Entry
@Component
struct Ch51ForEach {
  private srcA: RowSource = new RowSource(buildRows(200))
  private plainB: RowItem[] = buildRows(200)
  private plainC: RowItem[] = buildRows(200)
  private srcD: RowSource = new RowSource(buildRows(200))
  private srcE: RowSource = new RowSource(buildRows(200))
  private timer: number = -1
  @State rCount: number[] = [0, 0, 0, 0, 0]
  @State rCost: number[] = [-1, -1, -1, -1, -1]

  aboutToAppear(): void {
    Ch51Stats.resetForEach()
    this.timer = setInterval(() => {
      this.sync()
    }, 150)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  private sync(): void {
    for (let i = 0; i < 5; i++) {
      if (this.rCount[i] !== Ch51Stats.feCount[i] || this.rCost[i] !== Ch51Stats.feCost[i]) {
        this.rCount = Ch51Stats.feCount.slice()
        this.rCost = Ch51Stats.feCost.slice()
        return
      }
    }
  }

  private costText(kind: number): string {
    const c: number = this.rCost[kind]
    if (c < 0) {
      return '没建到尾部'
    }
    return `${c}ms 建完`
  }

  build() {
    Scroll() {
      Column({ space: 4 }) {
        Row() {
          Text('H · 退化成 forEach 了吗')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .layoutWeight(1)
          Button('返回')
            .fontSize(11)
            .height(28)
            .backgroundColor('#90A4AE')
            .onClick(() => router.back())
        }
        .width('92%')
        .margin({ top: 8 })

        Text('同一份 200 条、同一个行高、同一个页面，五组同时开工。右边是该组自己从第一行建到第 200 行花了多久。')
          .fontSize(10)
          .fontColor('#888')
          .width('92%')

        Row({ space: 6 }) {
          Text('A · List + LazyForEach，有高度').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[0]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#2E7D32')
          Text(this.costText(0)).fontSize(9).fontColor('#777')
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#E8F5E9')
        .borderRadius(6)

        List({ space: 2 }) {
          LazyForEach(this.srcA, (item: RowItem) => {
            ListItem() {
              Ch51FeRow({ item: item, kind: 0 })
            }
          }, (item: RowItem) => `fea_${item.id}`)
        }
        .cachedCount(2)
        .width('92%')
        .height(88)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('B · List + ForEach（你以为它全量）').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[1]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#EF6C00')
          Text(this.costText(1)).fontSize(9).fontColor('#777')
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#FFF3E0')
        .borderRadius(6)

        List({ space: 2 }) {
          ForEach(this.plainB, (item: RowItem) => {
            ListItem() {
              Ch51FeRow({ item: item, kind: 1 })
            }
          }, (item: RowItem) => `feb_${item.id}`)
        }
        .width('92%')
        .height(88)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('C · Column + ForEach（真全量）').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[2]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#F57F17')
          Text(this.costText(2)).fontSize(9).fontColor('#777')
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#FFF8E1')
        .borderRadius(6)

        Scroll() {
          Column({ space: 2 }) {
            ForEach(this.plainC, (item: RowItem) => {
              Ch51FeRow({ item: item, kind: 2 })
            }, (item: RowItem) => `fec_${item.id}`)
          }
          .width('100%')
        }
        .width('92%')
        .height(88)
        .scrollBar(BarState.Off)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('D · LazyForEach 塞进 Scroll，不给高度').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[3]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#C62828')
          Text(this.costText(3)).fontSize(9).fontColor('#777')
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#FFEBEE')
        .borderRadius(6)

        Scroll() {
          List({ space: 2 }) {
            LazyForEach(this.srcD, (item: RowItem) => {
              ListItem() {
                Ch51FeRow({ item: item, kind: 3 })
              }
            }, (item: RowItem) => `fed_${item.id}`)
          }
          .cachedCount(2)
          .width('100%')
          .backgroundColor('#FFFFFF')
        }
        .width('92%')
        .height(88)
        .scrollBar(BarState.Off)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('E · LazyForEach，cachedCount = 200').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[4]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#6A1B9A')
          Text(this.costText(4)).fontSize(9).fontColor('#777')
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#F3E5F5')
        .borderRadius(6)

        List({ space: 2 }) {
          LazyForEach(this.srcE, (item: RowItem) => {
            ListItem() {
              Ch51FeRow({ item: item, kind: 4 })
            }
          }, (item: RowItem) => `fee_${item.id}`)
        }
        .cachedCount(200)
        .width('92%')
        .height(88)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Button('重测（重建本页）')
          .fontSize(11)
          .height(28)
          .width('92%')
          .backgroundColor('#455A64')
          .margin({ top: 4 })
          .onClick(() => {
            router.replaceUrl({ url: 'pages/ch51/Ch51ForEach' } as router.RouterOptions)
          })

        Text('「没建到尾部」= 它压根没碰过第 200 条。C 是 forEach 在只能全量的容器里的代价；D 和 E 一落地就顶到 200，耗时就往 C 那边靠。')
          .fontSize(10)
          .fontColor('#888')
          .width('92%')
          .margin({ bottom: 12 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
