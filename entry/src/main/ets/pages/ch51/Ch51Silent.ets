// Chapter 51 §B: "I changed the data, the list didn't move" -- and its sequel,
// "I DID notify, and it still didn't move".
//
// Top list: rows hold the item through @Prop (a deep copy taken when the row
// component was created). Four ways to edit rows 2/3/4, four different results.
// Bottom list: rows hold an @Observed item through @ObjectLink, where the field
// edit itself is the thing the framework watches -- no notification involved.
import { router } from '@kit.ArkUI'
import { RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

// Deliberately @Observed: its field edits are visible to @ObjectLink children.
@Observed
class LiveItem {
  id: number = 0
  title: string = ''

  constructor(id: number, title: string) {
    this.id = id
    this.title = title
  }
}

// A source that never notifies -- the @ObjectLink rows do not need it.
class LiveSource implements IDataSource {
  private listeners: DataChangeListener[] = []
  items: LiveItem[] = []

  constructor(count: number) {
    for (let i = 0; i < count; i++) {
      this.items.push(new LiveItem(i, `第 ${i + 1} 条消息`))
    }
  }

  totalCount(): number {
    return this.items.length
  }

  getData(index: number): LiveItem {
    return this.items[index]
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos: number = this.listeners.indexOf(listener)
    if (pos >= 0) {
      this.listeners.splice(pos, 1)
    }
  }

  rename(index: number, title: string): void {
    this.items[index].title = title
  }
}

@Component
struct Ch51PropRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(28)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(28)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FAFAFA')
    .borderRadius(5)
  }
}

@Component
struct Ch51LinkRow {
  @ObjectLink item: LiveItem

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(28)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(28)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#F1F8E9')
    .borderRadius(5)
  }
}

@Entry
@Component
struct Ch51Silent {
  private propSrc: RowSource = new RowSource(buildRows(40))
  // Third source, own instance: a bare row (no child component) so we can tell
  // "the builder re-ran" from "@Prop refused to re-sync a same reference".
  private bareSrc: RowSource = new RowSource(buildRows(40))
  private linkSrc: LiveSource = new LiveSource(40)
  private stamp: number = 0
  @State propEdits: number = 0
  @State linkEdits: number = 0
  @State note: string = '四个按钮改的都是第 2/3/4 条。先静默改，再挨个往下点，看哪一次列表真的动了。'

  private nextTag(): string {
    this.stamp++
    return `改过${this.stamp}`
  }

  build() {
    Column({ space: 6 }) {
      Row() {
        Text('B · 改了数据，列表没动')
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

      Text('上表用 @Prop 拿数据（深拷贝），下表用 @ObjectLink 拿 @Observed 对象。')
        .fontSize(10)
        .fontColor('#888')
        .width('92%')

      Row({ space: 5 }) {
        Button('静默改')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#C62828')
          .onClick(() => {
            const tag: string = this.nextTag()
            for (let i = 1; i <= 3; i++) {
              this.propSrc.renameSilently(i, tag)
              this.bareSrc.renameSilently(i, tag)
            }
            this.propEdits++
            this.note = '① 静默改：数据变了，没人通知。列表当然不动。'
          })
        Button('通知·同对象')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#EF6C00')
          .onClick(() => {
            const tag: string = this.nextTag()
            for (let i = 1; i <= 3; i++) {
              this.propSrc.renameAndNotify(i, tag)
              this.bareSrc.renameAndNotify(i, tag)
            }
            this.propEdits++
            this.note = '② onDataChange 发了，对象还是那一个：已渲染的行没有重建，界面上什么都没发生。'
          })
        Button('通知·换新对象')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#6A1B9A')
          .onClick(() => {
            const tag: string = this.nextTag()
            for (let i = 1; i <= 3; i++) {
              this.propSrc.replaceAndNotify(i, tag)
              this.bareSrc.replaceAndNotify(i, tag)
            }
            this.propEdits++
            this.note = '③ 换成新对象再通知：key 没变，行组件仍然按原 key 复用，还是不动。'
          })
      }
      .width('92%')

      Row({ space: 5 }) {
        Button('整片重载')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#2E7D32')
          .onClick(() => {
            const tag: string = this.nextTag()
            const rows: RowItem[] = buildRows(40)
            for (let i = 1; i <= 3; i++) {
              rows[i].title = tag
            }
            this.propSrc.replaceAllAndReload(rows)
            this.bareSrc.replaceAllAndReload(rows)
            this.propEdits++
            this.note = '④ onDataReloaded：条数没变、key 没变，实测同样没刷新——通知也要先过 key 那一关。'
          })
        Button('重置数据')
          .fontSize(10)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#455A64')
          .onClick(() => {
            this.propSrc.replaceAllAndReload(buildRows(40))
            this.bareSrc.replaceAllAndReload(buildRows(40))
            this.propEdits++
            this.note = '数据回到初始状态（同样是整片重载）。'
          })
      }
      .width('92%')

      Row({ space: 6 }) {
        Text('@Prop 行').fontSize(10).fontColor('#C62828')
        Blank()
        Text(`改了 ${this.propEdits} 次`).fontSize(10).fontColor('#999')
      }
      .width('92%')

      List({ space: 2 }) {
        LazyForEach(this.propSrc, (item: RowItem) => {
          ListItem() {
            Ch51PropRow({ item: item })
          }
        }, (item: RowItem) => `p_${item.id}`)
      }
      .cachedCount(2)
      .width('92%')
      .height(120)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Text('裸 Text 行（独立数据源，内容直接读 builder 参数）')
        .fontSize(9)
        .fontColor('#78909C')
        .width('92%')
        .margin({ top: 2 })

      List({ space: 2 }) {
        LazyForEach(this.bareSrc, (item: RowItem) => {
          ListItem() {
            Row({ space: 8 }) {
              Text(`${item.id + 1}`).fontSize(11).fontColor('#999').width(28)
              Text(item.title).fontSize(12).layoutWeight(1).maxLines(1)
            }
            .width('100%')
            .height(28)
            .padding({ left: 8, right: 8 })
            .backgroundColor('#ECEFF1')
            .borderRadius(5)
          }
        }, (item: RowItem) => `b_${item.id}`)
      }
      .cachedCount(2)
      .width('92%')
      .height(90)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Row({ space: 6 }) {
        Text('@ObjectLink 行（@Observed）').fontSize(10).fontColor('#2E7D32')
        Blank()
        Button('改字段·不发通知')
          .fontSize(10)
          .height(26)
          .backgroundColor('#2E7D32')
          .onClick(() => {
            const tag: string = this.nextTag()
            for (let i = 1; i <= 3; i++) {
              this.linkSrc.rename(i, tag)
            }
            this.linkEdits++
            this.note = '⑤ 同一个动作放到 @ObjectLink 行上：字段一改界面就跟，通知都不用发。'
          })
      }
      .width('92%')
      .margin({ top: 2 })

      List({ space: 2 }) {
        LazyForEach(this.linkSrc, (item: LiveItem) => {
          ListItem() {
            Ch51LinkRow({ item: item })
          }
        }, (item: LiveItem) => `k_${item.id}`)
      }
      .cachedCount(2)
      .width('92%')
      .height(120)
      .backgroundColor('#FFFFFF')
      .borderRadius(8)

      Text(this.note)
        .fontSize(10)
        .fontColor('#555')
        .width('92%')
        .padding(6)
        .backgroundColor('#FFFDE7')
        .borderRadius(6)
        .margin({ top: 2, bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
  }
}
