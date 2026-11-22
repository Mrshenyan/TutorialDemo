// Chapter 51 §D: the key generator, tested with three strategies.
//
// Same 9 rows, same list, three ways to name them:
//   id     -> stable and unique  (correct)
//   index  -> stable but shifts on delete
//   group  -> unique? no, only 3 groups for 9 rows
// The counter shows how many row components were (re)built, so the cost of a
// bad key is not a matter of opinion.
import { router } from '@kit.ArkUI'
import { Ch51Stats, RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

@Component
struct Ch51KeyRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.keyBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`id${this.item.id}`)
        .fontSize(10)
        .fontColor('#9E9E9E')
        .width(38)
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
struct Ch51Key {
  private src: RowSource = new RowSource(buildRows(9))
  private timer: number = -1
  @State mode: number = 0
  @State readBuild: number = 0
  @State rowCount: number = 9
  @State note: string = '默认按 id 做 key：删一条、改一条，构造次数几乎不动。'

  aboutToAppear(): void {
    this.timer = setInterval(() => {
      if (this.readBuild !== Ch51Stats.keyBuild) {
        this.readBuild = Ch51Stats.keyBuild
      }
    }, 150)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  private pick(next: number): void {
    this.mode = next
    Ch51Stats.resetKey()
    this.readBuild = 0
    if (next === 0) {
      this.note = 'key = id：唯一 + 稳定，增删改只动该动的那几行。'
    } else if (next === 1) {
      this.note = 'key = index：删掉第 1 条之后，第 2 条位置变成 0，key 跟着变——框架认为「新来了一行」。'
    } else if (next === 2) {
      this.note = 'key = group：9 行只有 3 个不同的 key。列表照样画得出来，但框架没法用 key 区分行——增删时谁复用谁重建就不由你定了。'
    } else {
      this.note = 'key = id + 标题：内容一变 key 就变，框架只能当新行重建——这是「改一条就刷一条」最省事的办法。'
    }
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Text('D · key 的三条路')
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
        Button('id')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.mode === 0 ? '#2E7D32' : '#CFD8DC')
          .onClick(() => {
            this.pick(0)
          })
        Button('index')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.mode === 1 ? '#EF6C00' : '#CFD8DC')
          .onClick(() => {
            this.pick(1)
          })
        Button('group')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.mode === 2 ? '#C62828' : '#CFD8DC')
          .onClick(() => {
            this.pick(2)
          })
        Button('id+标题')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.mode === 3 ? '#1565C0' : '#CFD8DC')
          .onClick(() => {
            this.pick(3)
          })
      }
      .width('92%')

      Text(this.note)
        .fontSize(10)
        .fontColor('#666')
        .width('92%')
        .padding(6)
        .backgroundColor('#FFFDE7')
        .borderRadius(6)

      Row({ space: 6 }) {
        Column() {
          Text('行组件构造').fontSize(9).fontColor('#777')
          Text(`${this.readBuild}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#C62828')
        }
        .layoutWeight(1)
        .padding(5)
        .backgroundColor('#FFEBEE')
        .borderRadius(8)

        Column() {
          Text('数据源条数').fontSize(9).fontColor('#777')
          Text(`${this.rowCount}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1565C0')
        }
        .layoutWeight(1)
        .padding(5)
        .backgroundColor('#E3F2FD')
        .borderRadius(8)
      }
      .width('92%')

      List({ space: 3 }) {
        if (this.mode === 0) {
          LazyForEach(this.src, (item: RowItem) => {
            ListItem() {
              Ch51KeyRow({ item: item })
            }
          }, (item: RowItem) => `id_${item.id}`)
        } else if (this.mode === 1) {
          LazyForEach(this.src, (item: RowItem, index: number) => {
            ListItem() {
              Ch51KeyRow({ item: item })
            }
          }, (item: RowItem, index: number) => `idx_${index}`)
        } else if (this.mode === 2) {
          LazyForEach(this.src, (item: RowItem) => {
            ListItem() {
              Ch51KeyRow({ item: item })
            }
          }, (item: RowItem) => `grp_${item.group}`)
        } else {
          LazyForEach(this.src, (item: RowItem) => {
            ListItem() {
              Ch51KeyRow({ item: item })
            }
          }, (item: RowItem) => `mix_${item.id}_${item.title}`)
        }
      }
      .width('92%')
      .height(310)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Button('删第1条')
          .fontSize(11)
          .height(30)
          .layoutWeight(1)
          .backgroundColor('#EF6C00')
          .onClick(() => {
            this.src.removeAt(0)
            this.rowCount = this.src.size()
          })
        Button('改第1条标题')
          .fontSize(11)
          .height(30)
          .layoutWeight(1)
          .backgroundColor('#1565C0')
          .onClick(() => {
            this.src.renameAndNotify(0, '改过的标题')
          })
        Button('重置9条')
          .fontSize(11)
          .height(30)
          .layoutWeight(1)
          .backgroundColor('#455A64')
          .onClick(() => {
            this.src.replaceAllAndReload(buildRows(9))
            this.rowCount = 9
            Ch51Stats.resetKey()
            this.readBuild = 0
          })
      }
      .width('92%')

      Text('四个按钮切四种 key：删一条、改一条，看构造次数和内容对不对。最后那个「id+标题」是修复方案——内容变 key 就变。')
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
