import { router } from '@kit.ArkUI'
import {
  Scene, CubeGeometry, SphereGeometry, MaterialType, MetallicRoughnessMaterial,
  MaterialProperty, LightType, SceneResourceFactory, Node, Geometry, Camera, Light,
  RaycastResult, RaycastParameters, Quaternion
} from '@kit.ArkGraphics3D'

// Animation + scene-graph mutation + raycast picking.
// Rotation is a quaternion: Y-axis spin => (0, sin(a/2), 0, cos(a/2)).
@Entry
@Component
struct Ch59Anim {
  @State private scene: Scene | null = null
  @State private info: string = 'building scene...'
  @State private picked: string = 'tap the 3D view to pick a node'
  @State private playing: boolean = true
  @State private extraNode: boolean = false
  @State private viewW: number = 340
  @State private viewH: number = 320
  private camera: Camera | null = null
  private spinners: Geometry[] = []
  private root: Node | null = null
  private timer: number = -1
  private angle: number = 0
  private factory: SceneResourceFactory | null = null

  private async makeCube(factory: SceneResourceFactory, name: string,
    x: number, r: number, g: number, b: number): Promise<Geometry> {
    const geom: CubeGeometry = new CubeGeometry()
    geom.size = { x: 1, y: 1, z: 1 }
    const mesh = await factory.createMesh({ name: name + 'Mesh' }, geom)
    const node: Geometry = await factory.createGeometry({ name: name }, mesh)
    const mat: MetallicRoughnessMaterial = await factory.createMaterial(
      { name: name + 'Mat' }, MaterialType.METALLIC_ROUGHNESS) as MetallicRoughnessMaterial
    const base: MaterialProperty = { image: null, factor: { x: r, y: g, z: b, w: 1 } }
    mat.baseColor = base
    const pbr: MaterialProperty = { image: null, factor: { x: 0, y: 0.4, z: 0.15, w: 0.5 } }
    mat.material = pbr
    node.mesh.materialOverride = mat
    node.position = { x: x, y: 0, z: 0 }
    return node
  }

  private async buildScene(): Promise<void> {
    try {
      const s: Scene = await Scene.load()
      const factory: SceneResourceFactory = s.getResourceFactory()
      this.factory = factory

      const left: Geometry = await this.makeCube(factory, 'left', -2, 0.95, 0.3, 0.3)
      const mid: Geometry = await this.makeCube(factory, 'middle', 0, 0.3, 0.75, 0.95)
      const right: Geometry = await this.makeCube(factory, 'right', 2, 0.95, 0.8, 0.25)
      this.spinners.push(left, mid, right)

      const cam: Camera = await factory.createCamera({ name: 'camera' })
      cam.position = { x: 0, y: 1.1, z: 7.5 }
      cam.fov = 45
      cam.nearPlane = 0.1
      cam.farPlane = 100
      cam.enabled = true
      this.camera = cam

      const light: Light = await factory.createLight({ name: 'sun' }, LightType.DIRECTIONAL)
      light.intensity = 6
      light.rotation = { x: 0.3, y: 0.5, z: 0, w: 1 }
      light.enabled = true

      const root: Node | null = s.root
      if (root === null) {
        this.info = 'root is null'
        return
      }
      this.root = root
      root.children.append(cam)
      root.children.append(light)
      for (const node of this.spinners) {
        root.children.append(node)
      }
      this.scene = s
      this.info = 'nodes = ' + root.children.count() + ' · quaternion spin'
      this.timer = setInterval(() => this.tick(), 16)
    } catch (e) {
      this.info = 'error: ' + String(e)
    }
  }

  private tick(): void {
    if (!this.playing) {
      return
    }
    this.angle += 0.025
    const q: Quaternion = {
      x: 0, y: Math.sin(this.angle / 2), z: 0, w: Math.cos(this.angle / 2)
    }
    for (const node of this.spinners) {
      node.rotation = q
    }
    if (this.scene !== null) {
      this.scene.renderFrame({ alwaysRender: true })
    }
  }

  private async pick(x: number, y: number): Promise<void> {
    if (this.camera === null) {
      return
    }
    try {
      const params: RaycastParameters = {}
      const hits: RaycastResult[] = await this.camera.raycast({ x: x, y: y }, params)
      if (hits.length > 0) {
        this.picked = 'hit: ' + hits[0].node.name +
          ' · dist ' + hits[0].centerDistance.toFixed(2)
      } else {
        this.picked = 'no hit at (' + x.toFixed(2) + ',' + y.toFixed(2) + ')'
      }
    } catch (e) {
      this.picked = 'raycast error: ' + String(e)
    }
  }

  private async toggleExtra(): Promise<void> {
    if (this.root === null || this.factory === null) {
      return
    }
    if (this.extraNode) {
      const target: Node | null = this.root.getNodeByPath('extraSphere')
      if (target !== null) {
        this.root.children.remove(target)
        target.destroy()
      }
      this.extraNode = false
    } else {
      const geom: SphereGeometry = new SphereGeometry()
      geom.radius = 0.65
      geom.segmentCount = 24
      const mesh = await this.factory.createMesh({ name: 'extraMesh' }, geom)
      const node: Geometry = await this.factory.createGeometry({ name: 'extraSphere' }, mesh)
      const mat: MetallicRoughnessMaterial = await this.factory.createMaterial(
        { name: 'extraMat' }, MaterialType.METALLIC_ROUGHNESS) as MetallicRoughnessMaterial
      const base: MaterialProperty = { image: null, factor: { x: 0.6, y: 0.3, z: 0.95, w: 1 } }
      mat.baseColor = base
      node.mesh.materialOverride = mat
      node.position = { x: 0, y: 1.8, z: 0 }
      this.root.children.append(node)
      this.extraNode = true
    }
    this.info = 'nodes = ' + this.root.children.count() + ' · quaternion spin'
    if (this.scene !== null) {
      this.scene.renderFrame({ alwaysRender: true })
    }
  }

  aboutToAppear(): void {
    void this.buildScene()
  }

  aboutToDisappear(): void {
    if (this.timer >= 0) {
      clearInterval(this.timer)
      this.timer = -1
    }
    if (this.scene !== null) {
      this.scene.destroy()
      this.scene = null
    }
  }

  build() {
    Column() {
      Text('动画 · 节点树 · 射线拾取')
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
          .onAreaChange((_old: Area, area: Area) => {
            this.viewW = Number(area.width)
            this.viewH = Number(area.height)
          })
          .onTouch((event: TouchEvent) => {
            if (event.type === TouchType.Up && event.touches.length > 0 &&
              this.viewW > 0 && this.viewH > 0) {
              // raycast needs normalized [0,1] coords relative to Component3D.
              const nx: number = event.touches[0].x / this.viewW
              const ny: number = event.touches[0].y / this.viewH
              void this.pick(nx, ny)
            }
          })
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

      Text(this.picked)
        .fontSize(13)
        .fontColor('#317af7')
        .margin({ top: 10 })

      Row({ space: 8 }) {
        Button(this.playing ? '暂停旋转' : '继续旋转')
          .fontSize(14)
          .onClick(() => {
            this.playing = !this.playing
          })
        Button(this.extraNode ? '删除紫球' : '添加紫球')
          .fontSize(14)
          .onClick(() => void this.toggleExtra())
      }
      .margin({ top: 10 })

      Text('旋转用四元数：Y 轴转 a 度即 (0, sin(a/2), 0, cos(a/2))；raycast 要的是归一化坐标 [0,1]，(0,0) 是 Component3D 左上角。')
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
