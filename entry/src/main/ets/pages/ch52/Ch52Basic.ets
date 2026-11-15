// Chapter 52 §A: basic ArkTS <-> native round trips.
//
// The import target is a SHARED LIB named libentry.so; the typings come from
// cpp/types/libentry/index.d.ts, so ArkTS sees fully typed functions even
// though the implementation is plain C.
import testNapi from 'libentry.so'

@Entry
@Component
struct Ch52BasicPage {
  @State addResult: string = '还没调'
  @State revResult: string = '还没调'
  @State callCount: number = 0

  private callAdd(): void {
    // JS number -> C double -> C addition -> JS number. One round trip.
    const r: number = testNapi.add(3.5, 1.25)
    this.addResult = `testNapi.add(3.5, 1.25) = ${r}`
    this.callCount++
  }

  private callReverse(): void {
    // JS string -> UTF-8 bytes in C -> reversed -> JS string.
    const r: string = testNapi.reverseString('Hello NAPI')
    this.revResult = `testNapi.reverseString('Hello NAPI') = '${r}'`
    this.callCount++
  }

  build() {
    Column({ space: 12 }) {
      Text('A · 基础类型往返')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20 })

      Text('ArkTS 侧只写了一行 import testNapi from \'libentry.so\'——.so 的名字来自 CMake 的 add_library(entry ...)，模块注册名来自 C++ 里 nm_modname: "entry"。两边对不上，运行时直接找不到函数。')
        .fontSize(13)
        .fontColor('#666')
        .width('92%')

      Button('调 add(3.5, 1.25)')
        .width('92%')
        .backgroundColor('#1565C0')
        .onClick(() => this.callAdd())

      Text(this.addResult)
        .fontSize(14)
        .fontColor('#1565C0')
        .width('92%')
        .padding(10)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')

      Button("调 reverseString('Hello NAPI')")
        .width('92%')
        .backgroundColor('#2E7D32')
        .onClick(() => this.callReverse())

      Text(this.revResult)
        .fontSize(14)
        .fontColor('#2E7D32')
        .width('92%')
        .padding(10)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')

      Text(`本页已跨语言调用 ${this.callCount} 次`)
        .fontSize(13)
        .fontColor('#888')
        .width('92%')

      Text('数字走 napi_get_value_double / napi_create_double；字符串走 UTF-8，C 侧要先探长度再开缓冲区，两次 napi_get_value_string_utf8。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')
    }
    .width('100%')
    .height('100%')
  }
}
