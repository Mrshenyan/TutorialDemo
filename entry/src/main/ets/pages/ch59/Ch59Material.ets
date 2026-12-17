import { router } from '@kit.ArkUI'
import {
  Scene, SphereGeometry, MaterialType, MetallicRoughnessMaterial,
  MaterialProperty, LightType, SceneResourceFactory, Node, Geometry, Camera, Light
} from '@kit.ArkGraphics3D'

// Three spheres with PBR materials. Metallic / roughness factors are
// changed at runtime and pushed to the render thread via renderFrame().
@Entry
@Component
struct Ch59Material {
  @State private scene: Scene | null = null
  @State private info: string = 'building scene...'
  @State private selected: number = 0
  @State private metallic: number = 0.1
  @State private roughness: number = 0.65
  private mats: MetallicRoughnessMaterial[] = []
  private camera: Camera | null = null
  private keyLight: Light | null = null
  private fillLight: Light | null = null

  private async makeMaterial(factory: SceneResourceFactory, name: string,
    r: number, g: number, b: number, metallic: number, roughness: number): Promise<MetallicRoughnessMaterial> {
    const mat: MetallicRoughnessMaterial = await factory.createMaterial(
      { name: name }, MaterialType.METALLIC_ROUGHNESS) as MetallicRoughnessMaterial
    const base: MaterialProperty = { image: null, factor: { x: r, y: g, z: b, w: 1 } }
    mat.baseColor = base
    const pbr: MaterialProperty = {
      image: null,
      factor: { x: 0, y: roughness, z: metallic, w: 0.5 }
    }
    mat.material = pbr
    return mat
  }

  private async buildScene(): Promise<void> {
    try {
      const s: Scene = await Scene.load()
      const factory: SceneResourceFactory = s.getResourceFactory()
      const colors: number[][] = [[0.95, 0.3, 0.25], [0.25, 0.75, 0.9], [0.95, 0.8, 0.3]]
      const presets: number[][] = [[0.9, 0.12], [0.0, 0.85], [0.35, 0.4]]

      for (let i = 0; i < 3; i++) {
        const geom: SphereGeometry = new SphereGeometry()
        geom.radius = 0.75
        geom.segmentCount = 48
        const mesh = await factory.createMesh({ name: 'mesh' + i }, geom)
        const node: Geometry = await factory.createGeometry({ name: 'sphere' + i }, mesh)
        const mat = await this.makeMaterial(factory, 'mat' + i,
          colors[i][0], colors[i][1], colors[i][2], presets[i][0], presets[i][1])
        node.mesh.materialOverride = mat
        node.position = { x: (i - 1) * 1.9, y: 0, z: 0 }
        this.mats.push(mat)
        if (i === 0) {
          this.camera = await this.createCamera(factory)
          this.keyLight = await this.createLight(factory, 'key', 5, 0.3)
          this.fillLight = await this.createLight(factory, 'fill', 2, -0.6)
        }
        const root: Node | null = s.root
        if (root !== null) {
          root.children.append(node)
        }
      }

      const root: Node | null = s.root
      if (root === null || this.camera === null || this.keyLight === null || this.fillLight === null) {
        this.info = 'scene incomplete'
        return
      }
      root.children.append(this.camera)
      root.children.append(this.keyLight)
      root.children.append(this.fillLight)
      this.scene = s
      this.metallic = presets[0][0]
      this.roughness = presets[0][1]
      this.info = '3 PBR spheres · drag sliders to compare'
    } catch (e) {
      this.info = 'error: ' + String(e)
    }
  }

  private async createCamera(factory: SceneResourceFactory): Promise<Camera> {
    const cam: Camera = await factory.createCamera({ name: 'camera' })
    cam.position = { x: 0, y: 0.5, z: 6.5 }
    cam.fov = 45
    cam.nearPlane = 0.1
    cam.farPlane = 100
    cam.enabled = true
    return cam
  }

  private async createLight(factory: SceneResourceFactory, name: string,
    intensity: number, yaw: number): Promise<Light> {
    const light: Light = await factory.createLight({ name: name }, LightType.DIRECTIONAL)
    light.intensity = intensity
    light.rotation = { x: 0.25, y: yaw, z: 0, w: 1 }
    light.enabled = true
    return light
  }

  private refresh(): void {
    if (this.scene !== null) {
      this.scene.renderFrame({ alwaysRender: true })
    }
  }

  private applyPbr(): void {
    if (this.selected < this.mats.length) {
      const pbr: MaterialProperty = {
        image: null,
        factor: { x: 0, y: this.roughness, z: this.metallic, w: 0.5 }
      }
      this.mats[this.selected].material = pbr
      this.refresh()
    }
  }

  private select(index: number): void {
    this.selected = index
    if (index < this.mats.length) {
      const factor = this.mats[index].material.factor
      this.roughness = factor.y
      this.metallic = factor.z
    }
  }

  aboutToAppear(): void {
    void this.buildScene()
  }

  aboutToDisappear(): void {
    if (this.scene !== null) {
      this.scene.destroy()
      this.scene = null
    }
  }

  build() {
    Column() {
      Text('PBR 材质：metallic / roughness')
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 16, bottom: 4 })

      Text(this.info)
        .fontSize(12)
        .fontColor('#666')
        .margin({ bottom: 8 })

      if (this.scene !== null) {
        Component3D({ scene: this.scene, modelType: ModelType.TEXTURE })
          .width('100%')
          .height(320)
          .backgroundColor('#20222B')
      } else {
        Column() {
          Text('scene loading...')
            .fontColor('#999')
        }
        .width('100%')
        .height(320)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#20222B')
      }

      Row({ space: 8 }) {
        Button('红球').opacity(this.selected === 0 ? 1 : 0.55).onClick(() => this.select(0))
        Button('蓝球').opacity(this.selected === 1 ? 1 : 0.55).onClick(() => this.select(1))
        Button('金球').opacity(this.selected === 2 ? 1 : 0.55).onClick(() => this.select(2))
      }
      .width('92%')
      .margin({ top: 12 })

      Text('选中球体 ' + this.selected + ' · metallic = ' + this.metallic.toFixed(2))
        .fontSize(13)
        .margin({ top: 10 })
      Slider({ min: 0, max: 1, value: this.metallic, step: 0.01 })
        .width('92%')
        .onChange((v: number) => {
          this.metallic = v
          this.applyPbr()
        })

      Text('roughness = ' + this.roughness.toFixed(2))
        .fontSize(13)
        .margin({ top: 8 })
      Slider({ min: 0, max: 1, value: this.roughness, step: 0.01 })
        .width('92%')
        .onChange((v: number) => {
          this.roughness = v
          this.applyPbr()
        })

      Text('factor.y = roughness，factor.z = metallic；高金属度 + 低粗糙度能看到明显高光。')
        .fontSize(12)
        .fontColor('#888')
        .width('92%')
        .margin({ top: 10 })

      Button('返回')
        .width('92%')
        .margin({ top: 10 })
        .onClick(() => router.back())
    }
    .width('100%')
    .height('100%')
    .padding(16)
  }
}
