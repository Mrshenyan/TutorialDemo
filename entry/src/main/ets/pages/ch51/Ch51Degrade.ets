// Chapter 51 §F: the degradation that looks like a fix.
//
// "Just put a version number in the key" is the shortcut everybody reaches for,
// and it does make the list refresh. It also throws away every reused node --
// one row edited, the whole screen rebuilt. The same goes for a cache window
// wide enough to hold everything: laziness is still there on paper, the work is
// not. Both numbers below are counted inside aboutToAppear().
import { router } from '@kit.ArkUI'
import { Ch51Stats, RowItem, RowSource, buildRows } from '../ch51data/Ch51Models'

// Counts the two questions the framework is allowed to ask.
class DegSource extends RowSource {
  totalCount(): number {
    Ch51Stats.degTotal++
    return super.totalCount()
  }

  getData(index: number): RowItem {
    Ch51Stats.degGet++
    return super.getData(index)
  }
}

@Component
struct Ch51DegKeyRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.degKeyBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(28)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FFF8E1')
    .borderRadius(5)
  }
}

@Component
struct Ch51DegCacheRow {
  @Prop item: RowItem = new RowItem(0, '', '')

  aboutToAppear(): void {
    Ch51Stats.degCacheBuild++
  }

  build() {
    Row({ space: 8 }) {
      Text(`${this.item.id + 1}`).fontSize(11).fontColor('#999').width(28)
      Text(this.item.title).fontSize(12).layoutWeight(1).maxLines(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#E1F5FE')
    .borderRadius(5)
  }
}

@Entry
@Component
struct Ch51Degrade {
  private keySrc: DegSource = new DegSource(buildRows(60))
  private cacheSrc: RowSource = new RowSource(buildRows(60))
  private timer: number = -1
  // 0: key = id + title (only the edited row changes key)
  // 1: key = id + version (every row changes key at once)
  @State keyMode: number = 0
  @State keyVersion: number = 1
  // 0: cachedCount(1)   1: cachedCount(60) -- the whole data set
  @State cacheMode: number = 0
  @State readKeyBuild: number = 0
  @State readCacheBuild: number = 0
  @State readTotal: number = 0
  @State readGet: number = 0
  @State note: string = '先点「改第 1 条」，记下构造数；切到「id+版本号」，再点一次。'

  aboutToAppear(): void {
    Ch51Stats.resetDegKey()
    Ch51Stats.resetDegCache()
    this.timer = setInterval(() => {
      if (this.readKeyBuild !== Ch51Stats.degKeyBuild) {
        this.readKeyBuild = Ch51Stats.degKeyBuild
      }
      if (this.readCacheBuild !== Ch51Stats.degCacheBuild) {
        this.readCacheBuild = Ch51Stats.degCacheBuild
      }
      if (this.readTotal !== Ch51Stats.degTotal) {
        this.readTotal = Ch51Stats.degTotal
      }
      if (this.readGet !== Ch51Stats.degGet) {
        this.readGet = Ch51Stats.degGet
      }
    }, 150)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  private pickKey(next: number): void {
    if (this.keyMode === next) {
      return
    }
    this.keyMode = next
    Ch51Stats.resetDegKey()
    this.readKeyBuild = 0
    this.readTotal = 0
    this.readGet = 0
    this.note = next === 0
      ? 'key = id + 标题，改一条只通知一条：只有被改的那一行重建。'
      : 'key = id + 版本号，改一条就整片重载：每一行的 key 都跟着版本变。'
  }

  private pickCache(next: number): void {
    if (this.cacheMode === next) {
      return
    }
    this.cacheMode = next
    Ch51Stats.resetDegCache()
    this.readCacheBuild = 0
  }

  private editFirst(): void {
    Ch51Stats.resetDegKey()
    this.readKeyBuild = 0
    this.readTotal = 0
    this.readGet = 0
    const tag: string = `第 1 条消息 · 改过 ${this.keyVersion + 1}`
    if (this.keyMode === 0) {
      // One index notified, key = id + title: the framework re-keys that single
      // row and only that row is built again.
      this.keySrc.renameAndNotify(0, tag)
      this.note = '只改了 1 条：key 里带内容，第 1 行 key 变、其余不动。'
    } else {
      // The shortcut: bump the version, put it in the key, reload everything so
      // the keys are re-read. Every key differs -> every built row is thrown away.
      this.keySrc.renameSilently(0, tag)
      this.keyVersion++
      this.keySrc.notifyDataReload()
      this.note = '还是只改 1 条：版本号进了 key 再整片重载，整屏每一行的 key 都变了。'
    }
  }

  build() {
    Column({ space: 5 }) {
      Row() {
        Text('F · 退化：省事写法的代价')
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

      Text('两种写法都能刷新，代价差一个数量级。60 条数据，同样的 LazyForEach。')
        .fontSize(10)
        .fontColor('#888')
        .width('92%')

      Row({ space: 6 }) {
        Text('整屏构造').fontSize(9).fontColor('#555')
        Text(`${this.readKeyBuild} 个`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#EF6C00')
        Text('问 totalCount').fontSize(9).fontColor('#555')
        Text(`${this.readTotal} 次`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#EF6C00')
        Text('取数据').fontSize(9).fontColor('#555')
        Text(`${this.readGet} 条`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#EF6C00')
      }
      .width('92%')
      .padding(5)
      .backgroundColor('#FFF8E1')
      .borderRadius(6)

      if (this.keyMode === 0) {
        List({ space: 2 }) {
          LazyForEach(this.keySrc, (item: RowItem) => {
            ListItem() {
              Ch51DegKeyRow({ item: item })
            }
          }, (item: RowItem) => `k0_${item.id}_${item.title}`)
        }
        .cachedCount(2)
        .width('92%')
        .height(180)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
      } else {
        List({ space: 2 }) {
          LazyForEach(this.keySrc, (item: RowItem) => {
            ListItem() {
              Ch51DegKeyRow({ item: item })
            }
          }, (item: RowItem) => `k1_${item.id}_${this.keyVersion}`)
        }
        .cachedCount(2)
        .width('92%')
        .height(180)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
      }

      Row({ space: 6 }) {
        Button('id + 内容')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.keyMode === 0 ? '#2E7D32' : '#CFD8DC')
          .onClick(() => this.pickKey(0))
        Button('版本号 key')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.keyMode === 1 ? '#EF6C00' : '#CFD8DC')
          .onClick(() => this.pickKey(1))
        Button('改第 1 条')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor('#455A64')
          .onClick(() => this.editFirst())
      }
      .width('92%')

      Divider().width('92%').margin({ top: 4, bottom: 2 })

      Row({ space: 6 }) {
        Text('缓存区构造').fontSize(9).fontColor('#555')
        Text(`${this.readCacheBuild} 个`).fontSize(11).fontWeight(FontWeight.Bold).fontColor('#1565C0')
        Text('60 条数据，cachedCount 就是「提前造多少」').fontSize(9).fontColor('#555').layoutWeight(1)
      }
      .width('92%')
      .padding(5)
      .backgroundColor('#E1F5FE')
      .borderRadius(6)

      if (this.cacheMode === 0) {
        List({ space: 2 }) {
          LazyForEach(this.cacheSrc, (item: RowItem) => {
            ListItem() {
              Ch51DegCacheRow({ item: item })
            }
          }, (item: RowItem) => `c0_${item.id}`)
        }
        .cachedCount(1)
        .width('92%')
        .height(150)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
      } else {
        List({ space: 2 }) {
          LazyForEach(this.cacheSrc, (item: RowItem) => {
            ListItem() {
              Ch51DegCacheRow({ item: item })
            }
          }, (item: RowItem) => `c0_${item.id}`)
        }
        .cachedCount(60)
        .width('92%')
        .height(150)
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
      }

      Row({ space: 6 }) {
        Button('cachedCount 1')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.cacheMode === 0 ? '#1565C0' : '#CFD8DC')
          .onClick(() => this.pickCache(0))
        Button('cachedCount 60')
          .fontSize(11)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.cacheMode === 1 ? '#C62828' : '#CFD8DC')
          .onClick(() => this.pickCache(1))
      }
      .width('92%')

      Text(this.note)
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
