// Chapter 53 §D: @AnimatableExtend — the difference only exists on
// NON-animatable properties.
//
// fontSize, width, backgroundColor and the like are already animatable: an
// ordinary @Extend wrapping them interpolates under .animation() just as well.
// Polyline.points is NOT animatable, so the same @Extend body snaps while
// @AnimatableExtend gets a frame-by-frame callback and deforms smoothly.
//
// The parameter of an @AnimatableExtend function must be number (or a custom
// type implementing AnimatableArithmetic). Here a single number drives several
// vertices at once: the framework interpolates it and calls the function again
// on every frame, so the points array is rebuilt with intermediate values.

// Same body as snapPeak below — only the decorator differs.
@AnimatableExtend(Polyline)
function animatablePeak(peak: number) {
  .points([[10, 70], [55, peak], [100, 140 - peak], [145, peak], [190, 70]])
}

@Extend(Polyline)
function snapPeak(peak: number) {
  .points([[10, 70], [55, peak], [100, 140 - peak], [145, peak], [190, 70]])
}

@Entry
@Component
struct Ch53AnimExtendPage {
  // 70 = flat line, 10 = spike. One number drives all four moving vertices.
  @State peak: number = 70
  @State note: string = '点一次按钮，两条线同时换目标形状：上面逐帧变形，下面瞬间跳变。'

  build() {
    Column({ space: 10 }) {
      Text('D · @AnimatableExtend：让不可动画属性也能插值')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20 })

      Text('fontSize 本来就是可动画属性，普通 @Extend 包它挂 .animation() 一样会平滑——拿它做对照组是错的。真正的差别要看系统不插值的 Polyline.points。')
        .fontSize(13)
        .fontColor('#666')
        .width('92%')

      Text('对比一：@AnimatableExtend(Polyline)')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1565C0')
        .width('92%')

      Polyline()
        .animatablePeak(this.peak)
        .animation({ duration: 900, curve: Curve.EaseInOut })
        .size({ width: 200, height: 140 })
        .stroke(Color.Blue)
        .strokeWidth(3)
        .backgroundColor('#E3F2FD')

      Text('对比二：普通 @Extend(Polyline)，函数体完全相同')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#C62828')
        .width('92%')
        .margin({ top: 8 })

      Polyline()
        .snapPeak(this.peak)
        .animation({ duration: 900, curve: Curve.EaseInOut })
        .size({ width: 200, height: 140 })
        .stroke(Color.Red)
        .strokeWidth(3)
        .backgroundColor('#FFEBEE')

      Button('点我：两条线同时换目标形状')
        .width('92%')
        .backgroundColor('#6A1B9A')
        .onClick(() => {
          this.peak = this.peak === 70 ? 10 : 70
          this.note = '同一个 peak、同一个 .animation(900ms)：蓝线逐帧插值，红线一步跳到位。'
        })

      Text(this.note)
        .fontSize(13)
        .fontColor('#317af7')
        .width('92%')
        .padding(10)
        .borderRadius(8)
        .backgroundColor('#F5F5F5')

      Text('踩坑：函数体里只能写属性方法；参数必须是 number 或实现 AnimatableArithmetic 的自定义类型；驱动仍然是 animation() / animateTo()。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')
    }
    .width('100%')
    .height('100%')
  }
}
