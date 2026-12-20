import { router } from '@kit.ArkUI'

// Chapter 62 §4: color alone must never carry state.
// The page shows live WCAG contrast ratios for the current (or previewed) color mode.
@Entry
@Component
struct Ch62Contrast {
  @StorageProp('sys.colorMode') colorMode: number = 1
  @State previewDark: boolean = false

  private isDark(): boolean {
    return this.previewDark || this.colorMode === 0
  }

  private pageBg(): string {
    return this.isDark() ? '#121212' : '#FFFFFF'
  }

  private goodFg(): string {
    return this.isDark() ? '#ECEFF1' : '#212121'
  }

  private badFg(): string {
    return this.isDark() ? '#37474F' : '#B0BEC5'
  }

  private channels(hex: string): number[] {
    const h: string = hex.replace('#', '')
    const out: number[] = []
    out.push(parseInt(h.slice(0, 2), 16))
    out.push(parseInt(h.slice(2, 4), 16))
    out.push(parseInt(h.slice(4, 6), 16))
    return out
  }

  // WCAG 2.1 relative luminance.
  private luminance(hex: string): number {
    const c: number[] = this.channels(hex)
    const linear: number[] = []
    for (let i = 0; i < 3; i++) {
      const v: number = c[i] / 255
      linear.push(v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4))
    }
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
  }

  // Named 'ratio' because 'contrast' is a reserved CommonAttribute method on CustomComponent.
  private ratio(fg: string, bg: string): number {
    const a: number = this.luminance(fg)
    const b: number = this.luminance(bg)
    return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('④ 对比度：颜色不能是唯一信息载体')
          .fontSize(19).fontWeight(FontWeight.Bold).margin({ top: 16 })

        Text('系统 colorMode=' + this.colorMode + '（0 深色 / 1 浅色）· 本页预览：' +
          (this.isDark() ? '深色' : '浅色'))
          .fontSize(13).fontColor('#666').width('92%')

        Button('切换本页深浅色预览（不改系统）')
          .width('92%').fontSize(14).backgroundColor('#1565C0')
          .onClick(() => { this.previewDark = !this.previewDark })

        Text('A · 只用颜色区分状态：坏写法')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Column({ space: 6 }) {
          Text('坏：两个圆点，去掉颜色后完全一样').fontSize(12).fontColor('#C62828')
          Row({ space: 20 }) {
            Text('●').fontSize(28).fontColor('#2E7D32')
            Text('●').fontSize(28).fontColor('#C62828')
          }
          Text('模拟读屏 / 黑白打印：圆点 · 圆点，没有任何状态信息')
            .fontSize(12).fontColor('#C62828')
        }
        .width('92%').padding(12).backgroundColor('#FFF3F3').borderRadius(8)

        Text('B · 形状 + 文字 + 颜色：好写法')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Column({ space: 6 }) {
          Text('好：即使看不见颜色，也能读出状态').fontSize(12).fontColor('#2E7D32')
          Row({ space: 20 }) {
            Text('✓ 成功').fontSize(16).fontColor('#2E7D32')
            Text('✕ 失败').fontSize(16).fontColor('#C62828')
          }
          Text('模拟读屏：成功 / 失败，形状、图标和文字互相补位')
            .fontSize(12).fontColor('#2E7D32')
        }
        .width('92%').padding(12).backgroundColor('#F1F8E9').borderRadius(8)

        Text('C · 对比度实测（WCAG 2.1，正文需 ≥ 4.5:1）')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Column({ space: 6 }) {
          Text('好写法 ' + this.goodFg() + ' on ' + this.pageBg() +
            ' = ' + this.ratio(this.goodFg(), this.pageBg()).toFixed(2) + ':1  ✓ 通过 AA')
            .fontSize(13).fontColor(this.goodFg())
          Text('坏写法 ' + this.badFg() + ' on ' + this.pageBg() +
            ' = ' + this.ratio(this.badFg(), this.pageBg()).toFixed(2) + ':1  ✗ 低于 4.5:1')
            .fontSize(13).fontColor('#C62828')
          Text('切换上面的预览按钮，两组数值会跟着背景重算；深浅色都要单独验，不能只测浅色。')
            .fontSize(12).fontColor('#666')
        }
        .width('92%').padding(12)
        .backgroundColor(this.pageBg())
        .borderRadius(8)
        .border({ width: 1, color: this.isDark() ? '#444' : '#DDD' })

        Text('大字（≥18pt 或 14pt 粗体）门槛是 3:1；图标、输入框边框等非文本元素也是 3:1。颜色仍可用，但只能是辅助，不能是唯一载体。')
          .fontSize(12).fontColor('#888').width('92%')

        Button('返回').width('92%').margin({ top: 12 }).onClick(() => router.back())
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }
}
