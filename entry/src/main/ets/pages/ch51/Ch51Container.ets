// Chapter 51 §E: LazyForEach is only lazy where the container allows it.
//
// Same data, same lazy data source, two containers. List mounts what fits;
// Column has to measure every child, so it asks for all of them. The two
// counters are separate so the comparison is not a guess.
import { router } from '@kit.ArkUI'
import { Ch51Stats, RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

class ListSideSource extends RowSource {
  totalCount(): number {
    Ch51Stats.listTotal++
    return super.totalCount()
  }
}

class ColumnSideSource extends RowSource {
  totalCount(): number {
    Ch51Stats.columnTotal++
    return super.totalCount()
  }
}

@Component
struct Ch51ListRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.listBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(30)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(32)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#F1F8E9')
    .borderRadius(5)
  }
}

@Component
struct Ch51ColumnRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.columnBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(30)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(32)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FFF3E0')
    .borderRadius(5)
  }
}

@Entry
@Component
struct Ch51Container {
  private listSrc: ListSideSource = new ListSideSource(buildRows(120))
  private columnSrc: ColumnSideSource = new ColumnSideSource(buildRows(120))
  private timer: number = -1
  @State readListTotal: number = 0
  @State readListBuild: number = 0
  @State readColTotal: number = 0
  @State readColBuild: number = 0

  aboutToAppear(): void {
    Ch51Stats.resetContainer()
    this.timer = setInterval(() => {
      if (this.readListTotal !== Ch51Stats.listTotal) {
        this.readListTotal = Ch51Stats.listTotal
      }
      if (this.readListBuild !== Ch51Stats.listBuild) {
        this.readListBuild = Ch51Stats.listBuild
      }
      if (this.readColTotal !== Ch51Stats.columnTotal) {
        this.readColTotal = Ch51Stats.columnTotal
      }
      if (this.readColBuild !== Ch51Stats.columnBuild) {
        this.readColBuild = Ch51Stats.columnBuild
      }
    }, 150)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  build() {
    Column({ space: 6 }) {
      Row() {
        Text('E · 容器说了才算')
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

      Text('两边都是 LazyForEach + 120 条同一个数据源。上面在 List 里，下面在 Scroll + Column 里。')
        .fontSize(10)
        .fontColor('#888')
        .width('92%')

      Row({ space: 6 }) {
        Text('List：问 totalCount').fontSize(9).fontColor('#555').layoutWeight(1)
        Text(`${this.readListTotal} 次`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#2E7D32')
        Text('构造').fontSize(9).fontColor('#555')
        Text(`${this.readListBuild}`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#2E7D32')
      }
      .width('92%')
      .padding(5)
      .backgroundColor('#F1F8E9')
      .borderRadius(6)

      List({ space: 3 }) {
        LazyForEach(this.listSrc, (item: RowItem) => {
          ListItem() {
            Ch51ListRow({ item: item })
          }
        }, (item: RowItem) => `cl_${item.id}`)
      }
      .cachedCount(2)
      .width('92%')
      .height(170)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Text('Column：问 totalCount').fontSize(9).fontColor('#555').layoutWeight(1)
        Text(`${this.readColTotal} 次`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#C62828')
        Text('构造').fontSize(9).fontColor('#555')
        Text(`${this.readColBuild}`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#C62828')
      }
      .width('92%')
      .padding(5)
      .backgroundColor('#FFF3E0')
      .borderRadius(6)
      .margin({ top: 2 })

      Scroll() {
        Column({ space: 3 }) {
          LazyForEach(this.columnSrc, (item: RowItem) => {
            Column() {
              Ch51ColumnRow({ item: item })
            }
          }, (item: RowItem) => `cc_${item.id}`)
        }
        .width('100%')
      }
      .width('92%')
      .height(170)
      .scrollBar(BarState.Off)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Button('清零重数')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#455A64')
          .onClick(() => {
            Ch51Stats.resetContainer()
            this.readListTotal = 0
            this.readListBuild = 0
            this.readColTotal = 0
            this.readColBuild = 0
          })
      }
      .width('92%')

      Text('上面那半截 120 条里只建了够填满 170vp 的几行；下面那半截一进来就把 120 行全建了——因为 Column 要先量完每个孩子才知道整块多高。懒加载不是 LazyForEach 给的，是 List 给的。')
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
