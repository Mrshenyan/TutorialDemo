// Chapter 51 §A: how often does the framework actually talk to your data source?
//
// 300 rows behind a LazyForEach. The data source bumps a counter every time
// totalCount() or getData() is called, and the row component bumps one in
// aboutToAppear. Scroll, jump, change cachedCount -- the three numbers below
// tell you exactly what the framework is doing.
import { router } from '@kit.ArkUI'
import { Ch51Stats, RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

// Counted subclass: keeps RowSource itself clean while making every call
// visible. super.totalCount() still does the real work.
class ProbeSource extends RowSource {
  totalCount(): number {
    Ch51Stats.probeTotal++
    return super.totalCount()
  }

  getData(index: number): RowItem {
    Ch51Stats.probeGet++
    return super.getData(index)
  }
}

@Component
struct Ch51ProbeRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.probeBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`)
        .fontSize(12)
        .fontColor('#999')
        .width(36)

      Text(this.item.title)
        .fontSize(14)
        .layoutWeight(1)
        .maxLines(1)

      Text(this.item.group)
        .fontSize(10)
        .fontColor('#5C6BC0')
    }
    .width('100%')
    .height(44)
    .padding({ left: 10, right: 10 })
    .backgroundColor('#F5F6FA')
    .borderRadius(6)
  }
}

@Entry
@Component
struct Ch51Probe {
  private src: ProbeSource = new ProbeSource(buildRows(300))
  private scroller: Scroller = new Scroller()
  private timer: number = -1
  @State readTotal: number = 0
  @State readGet: number = 0
  @State readBuild: number = 0
  @State cached: number = 2

  aboutToAppear(): void {
    Ch51Stats.resetProbe()
    // The counters live outside state, so poll them instead of writing @State
    // from inside build() (that would be a "state changed while building").
    this.timer = setInterval(() => {
      if (this.readTotal !== Ch51Stats.probeTotal) {
        this.readTotal = Ch51Stats.probeTotal
      }
      if (this.readGet !== Ch51Stats.probeGet) {
        this.readGet = Ch51Stats.probeGet
      }
      if (this.readBuild !== Ch51Stats.probeBuild) {
        this.readBuild = Ch51Stats.probeBuild
      }
    }, 150)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Text('A · 框架到底问了几次')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
        Button('返回')
          .fontSize(11)
          .height(28)
          .backgroundColor('#90A4AE')
          .onClick(() => router.back())
      }
      .width('92%')
      .margin({ top: 12 })

      Text('300 条数据，一个 LazyForEach。下面三个数字由数据源自己累加：容器问我要总条数几次、取了几条、真正构造了几个行组件。滚一滚，看它们怎么涨。')
        .fontSize(10)
        .fontColor('#888')
        .width('92%')

      Row({ space: 6 }) {
        Column() {
          Text('totalCount').fontSize(9).fontColor('#777')
          Text(`${this.readTotal}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1565C0')
        }
        .layoutWeight(1)
        .padding(6)
        .backgroundColor('#E3F2FD')
        .borderRadius(8)

        Column() {
          Text('getData').fontSize(9).fontColor('#777')
          Text(`${this.readGet}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#2E7D32')
        }
        .layoutWeight(1)
        .padding(6)
        .backgroundColor('#E8F5E9')
        .borderRadius(8)

        Column() {
          Text('行组件构造').fontSize(9).fontColor('#777')
          Text(`${this.readBuild}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#C62828')
        }
        .layoutWeight(1)
        .padding(6)
        .backgroundColor('#FFEBEE')
        .borderRadius(8)
      }
      .width('92%')

      Row({ space: 6 }) {
        Text('cachedCount').fontSize(11).fontColor('#555')
        Blank()
        Button('0')
          .fontSize(11)
          .height(26)
          .backgroundColor(this.cached === 0 ? '#1565C0' : '#CFD8DC')
          .onClick(() => {
            this.cached = 0
          })
        Button('2')
          .fontSize(11)
          .height(26)
          .backgroundColor(this.cached === 2 ? '#1565C0' : '#CFD8DC')
          .onClick(() => {
            this.cached = 2
          })
        Button('6')
          .fontSize(11)
          .height(26)
          .backgroundColor(this.cached === 6 ? '#1565C0' : '#CFD8DC')
          .onClick(() => {
            this.cached = 6
          })
      }
      .width('92%')

      List({ space: 4, scroller: this.scroller }) {
        LazyForEach(this.src, (item: RowItem) => {
          ListItem() {
            Ch51ProbeRow({ item: item })
          }
        }, (item: RowItem) => `probe_${item.id}`)
      }
      .cachedCount(this.cached)
      .width('92%')
      .height(320)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Button('跳到第150条')
          .fontSize(11)
          .height(30)
          .layoutWeight(1)
          .backgroundColor('#5C6BC0')
          .onClick(() => {
            this.scroller.scrollToIndex(149)
          })
        Button('回顶部')
          .fontSize(11)
          .height(30)
          .layoutWeight(1)
          .backgroundColor('#607D8B')
          .onClick(() => {
            this.scroller.scrollToIndex(0)
          })
        Button('清零重数')
          .fontSize(11)
          .height(30)
          .layoutWeight(1)
          .backgroundColor('#455A64')
          .onClick(() => {
            Ch51Stats.resetProbe()
            this.readTotal = 0
            this.readGet = 0
            this.readBuild = 0
          })
      }
      .width('92%')

      Text('提示：清零之后先别动，数字停在那里；点「跳到第150条」再看，getData 一下涨了一大截，行组件构造只多几个——这就是「只建可见的」。')
        .fontSize(10)
        .fontColor('#666')
        .width('92%')
        .margin({ bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
