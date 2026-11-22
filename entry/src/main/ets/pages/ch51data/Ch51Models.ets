// Chapter 51: shared models for the LazyForEach chapter.
//
// LazyForEach never looks inside an array. It calls exactly two methods on the
// data source -- totalCount() and getData(i) -- and then waits to be told that
// something changed. Every experiment in this chapter is built to expose that
// contract: the counters below are bumped from inside those two methods, so a
// readout is literally "how many times did the framework ask me".
// A plain class on purpose: nothing observes its fields. A row that holds one
// through @Prop gets a deep copy and will not notice an in-place edit.
export class RowItem {
  id: number = 0
  title: string = ''
  group: string = ''

  constructor(id: number, title: string, group: string) {
    this.id = id
    this.title = title
    this.group = group
  }
}

export function buildRows(count: number): RowItem[] {
  const groups: string[] = ['未读', '已读', '归档']
  const rows: RowItem[] = []
  for (let i = 0; i < count; i++) {
    rows.push(new RowItem(i, `第 ${i + 1} 条消息`, groups[i % groups.length]))
  }
  return rows
}

// Plain static counters -- they are not state, so the pages poll them on a
// timer and copy the numbers into @State. Reading them during build() and
// writing @State there would be a "state changed while building" error.
export class Ch51Stats {
  static probeTotal: number = 0
  static probeGet: number = 0
  static probeBuild: number = 0
  static silentNotify: number = 0
  static listTotal: number = 0
  static listBuild: number = 0
  static columnTotal: number = 0
  static columnBuild: number = 0
  static keyBuild: number = 0
  // Section F: cost of the "easy" key strategy, and of a large cache window.
  static degKeyBuild: number = 0
  static degCacheBuild: number = 0
  static degTotal: number = 0
  static degGet: number = 0
  // Section G: the same lazy source in a sized List vs in an unbounded List.
  static hFixedBuild: number = 0
  static hFreeBuild: number = 0
  // Third control: nested in the same Scroll, but with an explicit height.
  static hSizedBuild: number = 0
  // Section H: is a degraded LazyForEach any different from a plain ForEach?
  // count[k] = rows built; cost[k] = ms from page start to the LAST row being
  // built, or -1 if that row never got built at all. That -1 is the answer for
  // a healthy lazy list: it never reaches the bottom row.
  //   0 List+Lazy  1 List+ForEach  2 Column+ForEach  3 lazy w/o height  4 cache=max
  static feCount: number[] = [0, 0, 0, 0, 0]
  static feCost: number[] = [-1, -1, -1, -1, -1]
  static feFirst: number[] = [-1, -1, -1, -1, -1]
  static feT0: number = 0
  static feLast: number = 199

  static resetProbe(): void {
    Ch51Stats.probeTotal = 0
    Ch51Stats.probeGet = 0
    Ch51Stats.probeBuild = 0
  }

  static resetContainer(): void {
    Ch51Stats.listTotal = 0
    Ch51Stats.listBuild = 0
    Ch51Stats.columnTotal = 0
    Ch51Stats.columnBuild = 0
  }

  static resetKey(): void {
    Ch51Stats.keyBuild = 0
  }

  static resetDegKey(): void {
    Ch51Stats.degKeyBuild = 0
    Ch51Stats.degTotal = 0
    Ch51Stats.degGet = 0
  }

  static resetDegCache(): void {
    Ch51Stats.degCacheBuild = 0
  }

  static resetHeight(): void {
    Ch51Stats.hFixedBuild = 0
    Ch51Stats.hFreeBuild = 0
    Ch51Stats.hSizedBuild = 0
  }

  static resetForEach(): void {
    Ch51Stats.feCount = [0, 0, 0, 0, 0]
    Ch51Stats.feCost = [-1, -1, -1, -1, -1]
    Ch51Stats.feFirst = [-1, -1, -1, -1, -1]
    Ch51Stats.feT0 = Date.now()
  }

  // Called from every row's aboutToAppear. The cost is measured per group --
  // from that group's own first row to its last -- so a group that finishes
  // early is not credited with the time another group spent on the main thread.
  static feBump(kind: number, id: number): void {
    const now: number = Date.now()
    Ch51Stats.feCount[kind] = Ch51Stats.feCount[kind] + 1
    if (Ch51Stats.feFirst[kind] < 0) {
      Ch51Stats.feFirst[kind] = now
    }
    if (id === Ch51Stats.feLast && Ch51Stats.feCost[kind] < 0) {
      Ch51Stats.feCost[kind] = now - Ch51Stats.feFirst[kind]
    }
  }

  static feColor(kind: number): string {
    if (kind === 0) {
      return '#E8F5E9'
    }
    if (kind === 1) {
      return '#FFF3E0'
    }
    if (kind === 2) {
      return '#FFF8E1'
    }
    if (kind === 3) {
      return '#FFEBEE'
    }
    return '#F3E5F5'
  }

  // Section I: five more disguises of "no viewport".
  //   0 percentage height in a Scroll  1 Column without weight
  //   2 Column with layoutWeight       3 Grid without template  4 Grid with template
  //   5 Scroll > Column > LazyForEach, no List anywhere
  //   6 LazyForEach hung straight on a sized Scroll, no container in between
  static vpCount: number[] = [0, 0, 0, 0, 0, 0, 0]

  static resetViewport(): void {
    Ch51Stats.vpCount = [0, 0, 0, 0, 0, 0, 0]
  }

  static vpBump(kind: number): void {
    Ch51Stats.vpCount[kind] = Ch51Stats.vpCount[kind] + 1
  }

  static vpColor(kind: number): string {
    if (kind === 0) {
      return '#FCE4EC'
    }
    if (kind === 1) {
      return '#FFEBEE'
    }
    if (kind === 2) {
      return '#E8F5E9'
    }
    if (kind === 3) {
      return '#EDE7F6'
    }
    if (kind === 5) {
      return '#FFF8E1'
    }
    if (kind === 6) {
      return '#EFEBE9'
    }
    return '#E0F7FA'
  }
}

// A deliberately ordinary IDataSource: no magic, no observers. If no listener
// gets called, nothing on screen moves -- that is the whole point.
export class RowSource implements IDataSource {
  private listeners: DataChangeListener[] = []
  private rows: RowItem[] = []

  constructor(rows: RowItem[]) {
    this.rows = rows
  }

  totalCount(): number {
    return this.rows.length
  }

  getData(index: number): RowItem {
    return this.rows[index]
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

  // ---- notifications: the only way the list learns about a change ----
  notifyDataChange(index: number): void {
    this.listeners.forEach((l: DataChangeListener) => {
      l.onDataChange(index)
    })
  }

  notifyDataAdd(index: number): void {
    this.listeners.forEach((l: DataChangeListener) => {
      l.onDataAdd(index)
    })
  }

  notifyDataDelete(index: number): void {
    this.listeners.forEach((l: DataChangeListener) => {
      l.onDataDelete(index)
    })
  }

  notifyDataReload(): void {
    this.listeners.forEach((l: DataChangeListener) => {
      l.onDataReloaded()
    })
  }

  // ---- mutation helpers ----
  load(rows: RowItem[]): void {
    this.rows = rows
  }

  size(): number {
    return this.rows.length
  }

  // Silent: touches the data, tells nobody. The list will not move.
  renameSilently(index: number, title: string): void {
    if (index < 0 || index >= this.rows.length) {
      return
    }
    this.rows[index].title = title
  }

  // Loud: same edit, plus the one line that makes it visible.
  renameAndNotify(index: number, title: string): void {
    if (index < 0 || index >= this.rows.length) {
      return
    }
    this.rows[index].title = title
    this.notifyDataChange(index)
  }

  // Third option: swap the row object for a new one (same id) and notify.
  // A brand new object has a different identity, so @Prop copies it again.
  replaceAndNotify(index: number, title: string): void {
    if (index < 0 || index >= this.rows.length) {
      return
    }
    const old: RowItem = this.rows[index]
    this.rows[index] = new RowItem(old.id, title, old.group)
    this.notifyDataChange(index)
  }

  // In-place replacement of the whole content, keeping the same instance.
  // The listener registered by LazyForEach still points at this object, so
  // the notification actually reaches the list.
  replaceAllAndReload(rows: RowItem[]): void {
    this.rows = rows
    this.notifyDataReload()
  }

  removeAt(index: number): void {
    if (index < 0 || index >= this.rows.length) {
      return
    }
    this.rows.splice(index, 1)
    this.notifyDataDelete(index)
  }
}
