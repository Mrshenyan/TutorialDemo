// Chapter 51 §I: the same trap wearing four more disguises.
//
// Section G proved "no height = no viewport". These five are the versions
// people actually write in real code -- each one looks like it gave the list a
// size, or looks unrelated to sizing at all:
//   A  List.height('100%') inside a Scroll  -> 100% of what? nobody knows
//   B  List inside Column, no layoutWeight  -> Column is sized by its content
//   C  List inside Column + layoutWeight(1) -> a real viewport, stays lazy
//   D  Grid without columnsTemplate         -> measured, not assumed
//   E  Grid with columnsTemplate('1fr')     -> measured, not assumed
//   F  Scroll > Column > LazyForEach        -> no List anywhere at all
// 60 rows everywhere, 96vp window everywhere, so the only variable is which
// container decided the size.
import { router } from '@kit.ArkUI'
import { Ch51Stats, RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

const VP_TOTAL: number = 60

@Component
struct Ch51VpRow {
  @Prop item: RowItem = new RowItem(0, '', '')
  @Prop kind: number = 0

  aboutToAppear(): void {
    Ch51Stats.vpBump(this.kind)
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(10).fontColor('#999').width(26)
      Text(this.item.title).fontSize(11).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 8, right: 8 })
    .backgroundColor(Ch51Stats.vpColor(this.kind))
    .borderRadius(5)
  }
}

@Entry
@Component
struct Ch51Viewport {
  private srcA: RowSource = new RowSource(buildRows(VP_TOTAL))
  private srcB: RowSource = new RowSource(buildRows(VP_TOTAL))
  private srcC: RowSource = new RowSource(buildRows(VP_TOTAL))
  private srcD: RowSource = new RowSource(buildRows(VP_TOTAL))
  private srcE: RowSource = new RowSource(buildRows(VP_TOTAL))
  private srcF: RowSource = new RowSource(buildRows(VP_TOTAL))
  private srcG: RowSource = new RowSource(buildRows(VP_TOTAL))
  private timer: number = -1
  @State rCount: number[] = [0, 0, 0, 0, 0, 0, 0]

  aboutToAppear(): void {
    Ch51Stats.resetViewport()
    this.timer = setInterval(() => {
      this.sync()
    }, 150)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  private sync(): void {
    for (let i = 0; i < 7; i++) {
      if (this.rCount[i] !== Ch51Stats.vpCount[i]) {
        this.rCount = Ch51Stats.vpCount.slice()
        return
      }
    }
  }

  private verdict(kind: number): string {
    const c: number = this.rCount[kind]
    if (c === 0) {
      return '没渲染'
    }
    if (c >= VP_TOTAL) {
      return '全量'
    }
    return '懒'
  }

  private verdictColor(kind: number): string {
    const c: number = this.rCount[kind]
    if (c === 0) {
      return '#9E9E9E'
    }
    if (c >= VP_TOTAL) {
      return '#C62828'
    }
    return '#2E7D32'
  }

  build() {
    Scroll() {
      Column({ space: 4 }) {
        Row() {
          Text('I · 还有哪些写法拿不到视口')
            .fontSize(17)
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

        Text('七组都是 60 条、窗口都是 96vp。A~C 只差「高度怎么给」，D/E 换成 Grid，F/G 是「一个 List 都没有」和「Column 撑满也不行」。数字是构造出来的行组件个数。')
          .fontSize(10)
          .fontColor('#888')
          .width('92%')

        Row({ space: 6 }) {
          Text('A · Scroll 里 List.height(\'100%\')').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[0]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#C2185B')
          Text(this.verdict(0)).fontSize(9).fontColor(this.verdictColor(0))
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#FCE4EC')
        .borderRadius(6)

        Scroll() {
          List({ space: 2 }) {
            LazyForEach(this.srcA, (item: RowItem) => {
              ListItem() {
                Ch51VpRow({ item: item, kind: 0 })
              }
            }, (item: RowItem) => `vpa_${item.id}`)
          }
          .cachedCount(2)
          .width('100%')
          .height('100%')
          .backgroundColor('#FFFFFF')
        }
        .width('92%')
        .height(96)
        .scrollBar(BarState.Off)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('B · Column 里 List，不给 layoutWeight').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[1]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#C62828')
          Text(this.verdict(1)).fontSize(9).fontColor(this.verdictColor(1))
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#FFEBEE')
        .borderRadius(6)

        Column() {
          List({ space: 2 }) {
            LazyForEach(this.srcB, (item: RowItem) => {
              ListItem() {
                Ch51VpRow({ item: item, kind: 1 })
              }
            }, (item: RowItem) => `vpb_${item.id}`)
          }
          .cachedCount(2)
          .width('100%')
          .backgroundColor('#FFFFFF')
        }
        .width('92%')
        .height(96)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('C · Column 里 List + layoutWeight(1)').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[2]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#2E7D32')
          Text(this.verdict(2)).fontSize(9).fontColor(this.verdictColor(2))
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#E8F5E9')
        .borderRadius(6)

        Column() {
          List({ space: 2 }) {
            LazyForEach(this.srcC, (item: RowItem) => {
              ListItem() {
                Ch51VpRow({ item: item, kind: 2 })
              }
            }, (item: RowItem) => `vpc_${item.id}`)
          }
          .cachedCount(2)
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#FFFFFF')
        }
        .width('92%')
        .height(96)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('D · Grid 不设 columnsTemplate').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[3]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#5E35B1')
          Text(this.verdict(3)).fontSize(9).fontColor(this.verdictColor(3))
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#EDE7F6')
        .borderRadius(6)

        Grid() {
          LazyForEach(this.srcD, (item: RowItem) => {
            GridItem() {
              Ch51VpRow({ item: item, kind: 3 })
            }
          }, (item: RowItem) => `vpd_${item.id}`)
        }
        .rowsGap(2)
        .cachedCount(2)
        .width('92%')
        .height(96)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Row({ space: 6 }) {
          Text('E · Grid + columnsTemplate(\'1fr\')').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[4]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#00838F')
          Text(this.verdict(4)).fontSize(9).fontColor(this.verdictColor(4))
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#E0F7FA')
        .borderRadius(6)

        Grid() {
          LazyForEach(this.srcE, (item: RowItem) => {
            GridItem() {
              Ch51VpRow({ item: item, kind: 4 })
            }
          }, (item: RowItem) => `vpe_${item.id}`)
        }
        .columnsTemplate('1fr')
        .rowsGap(2)
        .cachedCount(2)
        .width('92%')
        .height(96)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Text('「懒」= 构造数远小于总数；「全量」= 一条不落。60 条里建 3~8 行是正常，建到 60 就已经退化了。')
          .fontSize(10)
          .fontColor('#888')
          .width('92%')

        Row({ space: 6 }) {
          Text('F · Scroll > Column > LazyForEach（没有 List）').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[5]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#EF6C00')
          Text(this.verdict(5)).fontSize(9).fontColor(this.verdictColor(5))
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#FFF8E1')
        .borderRadius(6)

        Scroll() {
          Column({ space: 2 }) {
            LazyForEach(this.srcF, (item: RowItem) => {
              Ch51VpRow({ item: item, kind: 5 })
            }, (item: RowItem) => `vpf_${item.id}`)
          }
          .width('100%')
        }
        .width('92%')
        .height(96)
        .scrollBar(BarState.Off)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Text('F 组一个 List 都没有：LazyForEach 自己不知道要几条，Column 又按内容定高，于是一次铺满。')
          .fontSize(10)
          .fontColor('#888')
          .width('92%')

        Row({ space: 6 }) {
          Text('G · Scroll 定高 + Column 撑满视窗，再放 LazyForEach').fontSize(9).fontColor('#555').layoutWeight(1)
          Text(`${this.rCount[6]} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#4E342E')
          Text(this.verdict(6)).fontSize(9).fontColor(this.verdictColor(6))
        }
        .width('92%')
        .padding(4)
        .backgroundColor('#EFEBE9')
        .borderRadius(6)

        Scroll() {
          Column({ space: 2 }) {
            LazyForEach(this.srcG, (item: RowItem) => {
              Ch51VpRow({ item: item, kind: 6 })
            }, (item: RowItem) => `vpg_${item.id}`)
          }
          .width('100%')
          .height('100%')
        }
        .width('92%')
        .height(96)
        .scrollBar(BarState.Off)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)

        Text('G 组：Scroll 定了高、Column 也撑满了视窗，照样全建。因为中间那层是 Column 不是 List——它没有「按视口取子节点」的能力。')
          .fontSize(10)
          .fontColor('#888')
          .width('92%')
          .margin({ top: 4, bottom: 12 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
