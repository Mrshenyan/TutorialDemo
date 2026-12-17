import { router } from '@kit.ArkUI'

// Chapter 59 landing page: ArkGraphics3D scene graph.
// Scene.load() with no uri gives an empty scene; nodes are created through
// SceneResourceFactory and mounted with the Component3D ArkUI component.
@Entry
@Component
struct Ch59Index {
  build() {
    Scroll() {
      Column({ space: 12 }) {
        Text('第59篇：3D 场景图 ArkGraphics3D')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 24, bottom: 4 })

        Text('不加载任何 glTF 模型，直接用 Scene API 搭一棵场景图：几何体节点、相机、灯光，再用 Component3D 挂到 ArkUI 上。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')
          .margin({ bottom: 6 })

        Text('① 最小闭环：空场景 + 立方体 + 相机 + 灯光')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)

        Button('进基础场景页：三种几何体 + 相机灯光')
          .width('92%')
          .backgroundColor('#1565C0')
          .onClick(() => router.pushUrl({ url: 'pages/ch59/Ch59Basic' } as router.RouterOptions))

        Text('② PBR 材质：metallic / roughness')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进材质页：滑块实时改高光')
          .width('92%')
          .backgroundColor('#7B1FA2')
          .onClick(() => router.pushUrl({ url: 'pages/ch59/Ch59Material' } as router.RouterOptions))

        Text('③ 场景图进阶：动画 / 节点树 / 射线拾取')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Button('进进阶页：点亮哪个立方体？')
          .width('92%')
          .backgroundColor('#2E7D32')
          .onClick(() => router.pushUrl({ url: 'pages/ch59/Ch59Anim' } as router.RouterOptions))

        Button('返回首页')
          .width('92%')
          .margin({ top: 16 })
          .onClick(() => router.back())
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
  }
}
