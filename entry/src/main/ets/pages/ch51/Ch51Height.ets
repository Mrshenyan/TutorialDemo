// Chapter 51 §G: the same lazy source, three heights.
//
// LazyForEach does not decide anything. The container does: it needs a viewport
// to know what "visible" means. This page isolates one variable -- whether the
// List itself is given a height -- while everything else stays identical:
//   A  List, height 150vp                      -> a screenful
//   B  List inside a 150vp Scroll, no height   -> everything
//   C  List inside a 150vp Scroll, height 150  -> a screenful again
// If C lands on the same number as A, the culprit is the height, not the
// nesting.
import { router } from '@kit.ArkUI'
import { Ch51Stats, RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

@Component
struct Ch51FixRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.hFixedBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(28)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#E8F5E9')
    .borderRadius(5)
  }
}

@Component
struct Ch51FreeRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.hFreeBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(28)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FFEBEE')
    .borderRadius(5)
  }
}

@Component
struct Ch51SizedRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.hSizedBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(28)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#E3F2FD')
    .borderRadius(5)
  }
}

@Entry
@Component
struct Ch51Height {
  private fixedSrc: RowSource = new RowSource(buildRows(60))
  private freeSrc: RowSource = new RowSource(buildRows(60))
  private sizedSrc: RowSource = new RowSource(buildRows(60))
  private timer: number = -1
  @State readFixed: number = 0
  @State readFree: number = 0
  @State readSized: number = 0

  aboutToAppear(): void {
    Ch51Stats.resetHeight()
    this.timer = setInterval(() => {
      if (this.readFixed !== Ch51Stats.hFixedBuild) {
        this.readFixed = Ch51Stats.hFixedBuild
      }
      if (this.readFree !== Ch51Stats.hFreeBuild) {
        this.readFree = Ch51Stats.hFreeBuild
      }
      if (this.readSized !== Ch51Stats.hSizedBuild) {
        this.readSized = Ch51Stats.hSizedBuild
      }
    }, 150)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  build() {
    Column({ space: 4 }) {
      Row() {
        Text('G · 高度不给，懒加载作废')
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
      .margin({ top: 10 })

      Text('三段都是 LazyForEach + 60 条数据 + 150vp 窗口。A 给高度；B 塞进 Scroll、不给高度；C 塞进 Scroll 但给高度。')
        .fontSize(10)
        .fontColor('#888')
        .width('92%')

      Row({ space: 6 }) {
        Text('A · List 固定 150vp').fontSize(9).fontColor('#555').layoutWeight(1)
        Text(`${this.readFixed} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#2E7D32')
      }
      .width('92%')
      .padding(4)
      .backgroundColor('#E8F5E9')
      .borderRadius(6)

      List({ space: 2 }) {
        LazyForEach(this.fixedSrc, (item: RowItem) => {
          ListItem() {
            Ch51FixRow({ item: item })
          }
        }, (item: RowItem) => `hf_${item.id}`)
      }
      .cachedCount(1)
      .width('92%')
      .height(150)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Text('B · Scroll 里的 List，不给高度').fontSize(9).fontColor('#555').layoutWeight(1)
        Text(`${this.readFree} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#C62828')
      }
      .width('92%')
      .padding(4)
      .backgroundColor('#FFEBEE')
      .borderRadius(6)

      Scroll() {
        List({ space: 2 }) {
          LazyForEach(this.freeSrc, (item: RowItem) => {
            ListItem() {
              Ch51FreeRow({ item: item })
            }
          }, (item: RowItem) => `hx_${item.id}`)
        }
        .cachedCount(1)
        .width('100%')
        .backgroundColor('#FFFFFF')
      }
      .width('92%')
      .height(150)
      .scrollBar(BarState.Off)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Text('C · Scroll 里的 List，给 150vp').fontSize(9).fontColor('#555').layoutWeight(1)
        Text(`${this.readSized} 行`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#1565C0')
      }
      .width('92%')
      .padding(4)
      .backgroundColor('#E3F2FD')
      .borderRadius(6)

      Scroll() {
        List({ space: 2 }) {
          LazyForEach(this.sizedSrc, (item: RowItem) => {
            ListItem() {
              Ch51SizedRow({ item: item })
            }
          }, (item: RowItem) => `hs_${item.id}`)
        }
        .cachedCount(1)
        .width('100%')
        .height(150)
        .backgroundColor('#FFFFFF')
      }
      .width('92%')
      .height(150)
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
            Ch51Stats.resetHeight()
            this.readFixed = 0
            this.readFree = 0
            this.readSized = 0
          })
      }
      .width('92%')

      Text('只有 B 变了。给不给高度是唯一变量——嵌套本身不背这个锅。')
        .fontSize(10)
        .fontColor('#888')
        .width('92%')
        .margin({ bottom: 8 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
