// Chapter 51 §C: "I assigned a brand new data source and nothing happened."
//
// LazyForEach registers its listener on the object it was given at build time.
// A plain (non-state) member pointing at a new object changes nothing on
// screen: the old object is still the one being asked for totalCount/getData.
// The readout keeps both objects on screen so the split is visible.
import { router } from '@kit.ArkUI'
import { RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

@Component
struct Ch51ReplaceRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`)
        .fontSize(11)
        .fontColor('#999')
        .width(30)
      Text(this.item.title)
        .fontSize(12)
        .layoutWeight(1)
        .maxLines(1)
      Text(this.item.group)
        .fontSize(9)
        .fontColor('#7986CB')
    }
    .width('100%')
    .height(32)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#F7F8FC')
    .borderRadius(5)
  }
}

@Entry
@Component
struct Ch51Replace {
  // What LazyForEach was handed the first time it built.
  private bound: RowSource = new RowSource(buildRows(300))
  // What the page code currently points at. These two can drift apart.
  private src: RowSource = new RowSource([])
  private scroller: Scroller = new Scroller()
  @State version: number = 0
  // Readouts must be state, otherwise the numbers on screen never change:
  // ArkUI only re-runs the closures that depend on a state variable.
  @State srcSize: number = 0
  @State boundSize: number = 0
  @State status: string = '点下面第一个按钮，然后盯住两个数字和列表条数。'

  aboutToAppear(): void {
    this.src = this.bound
    this.syncSizes()
  }

  private syncSizes(): void {
    this.srcSize = this.src.size()
    this.boundSize = this.bound.size()
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Text('C · 换了数据源实例')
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

      Row({ space: 6 }) {
        Column() {
          Text('src 指向').fontSize(9).fontColor('#777')
          Text(`${this.srcSize}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1565C0')
        }
        .layoutWeight(1)
        .padding(6)
        .backgroundColor('#E3F2FD')
        .borderRadius(8)

        Column() {
          Text('bound 指向').fontSize(9).fontColor('#777')
          Text(`${this.boundSize}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#6A1B9A')
        }
        .layoutWeight(1)
        .padding(6)
        .backgroundColor('#F3E5F5')
        .borderRadius(8)
      }
      .width('92%')

      Text(this.status)
        .fontSize(10)
        .fontColor('#666')
        .width('92%')
        .padding(6)
        .backgroundColor('#FFFDE7')
        .borderRadius(6)

      List({ space: 3, scroller: this.scroller }) {
        LazyForEach(this.src, (item: RowItem) => {
          ListItem() {
            Ch51ReplaceRow({ item: item })
          }
        }, (item: RowItem) => `r_${item.id}`)
      }
      .cachedCount(2)
      .width('92%')
      .height(240)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Button('滚到第100条')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#607D8B')
          .onClick(() => {
            this.scroller.scrollToIndex(99)
          })
        Button('[✗]换实例')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#C62828')
          .onClick(() => {
            this.src = new RowSource(buildRows(20))
            this.version++
            this.syncSizes()
            this.status = '代码里这个字段已经指向新对象了，右边 bound 还是 300 —— 列表读的仍然是旧对象。'
          })
      }
      .width('92%')

      Row({ space: 6 }) {
        Button('[△]原地重载')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#EF6C00')
          .onClick(() => {
            this.src.replaceAllAndReload(buildRows(20))
            this.version++
            this.syncSizes()
            this.status = '同一个实例换内容 + onDataReloaded：条数从 300 变 20，列表跟着换了，滚动位置被夹到新的末尾。'
          })
        Button('[✓]原地改一条')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#2E7D32')
          .onClick(() => {
            this.src.renameAndNotify(0, `顶部这条被改过 ${this.version}`)
            this.version++
            this.syncSizes()
            this.status = '同一个实例、只通知一条：内容变了，滚动位置没丢。'
          })
        Button('重置')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#455A64')
          .onClick(() => {
            this.src = this.bound
            this.bound.replaceAllAndReload(buildRows(300))
            this.version++
            this.syncSizes()
            this.status = '恢复到 300 条、src 与 bound 重新对齐。'
          })
      }
      .width('92%')

      Text('看点在中间那行提示：先点红色的「换实例」，再点橙色的「原地重载」——你会发现橙色那句描述根本不成立，因为此刻 src 和 bound 已经不是同一个对象了。这种 bug 最难查，因为代码读起来全是对的。')
        .fontSize(10)
        .fontColor('#888')
        .width('92%')
        .margin({ bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
