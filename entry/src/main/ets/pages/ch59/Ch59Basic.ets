import { router } from '@kit.ArkUI'
import {
  Scene, CubeGeometry, SphereGeometry, PlaneGeometry, MaterialType,
  MetallicRoughnessMaterial, MaterialProperty, LightType, SceneResourceFactory,
  Node, Geometry, Camera, Light, CullMode
} from '@kit.ArkGraphics3D'

// Empty scene + three primitive geometries + camera + directional light.
// Sliders mutate scene nodes directly; renderFrame() pushes the change to GPU.
@Entry
@Component
struct Ch59Basic {
  @State private scene: Scene | null = null
  @State private info: string = 'building scene...'
  @State private camZ: number = 6
  @State private lightIntensity: number = 6
  @State private sphereVisible: boolean = true
  private camera: Camera | null = null
  private sun: Light | null = null
  private sphere: Geometry | null = null

  private async makeMaterial(factory: SceneResourceFactory, name: string,
    r: number, g: number, b: number): Promise<MetallicRoughnessMaterial> {
    const mat: MetallicRoughnessMaterial = await factory.createMaterial(
      { name: name }, MaterialType.METALLIC_ROUGHNESS) as MetallicRoughnessMaterial
    const base: MaterialProperty = { image: null, factor: { x: r, y: g, z: b, w: 1 } }
    mat.baseColor = base
    const pbr: MaterialProperty = { image: null, factor: { x: 0, y: 0.45, z: 0.1, w: 0.5 } }
    mat.material = pbr
    mat.cullMode = CullMode.NONE
    return mat
  }

  private async buildScene(): Promise<void> {
    try {
      const s: Scene = await Scene.load()
      const factory: SceneResourceFactory = s.getResourceFactory()

      const cubeGeom: CubeGeometry = new CubeGeometry()
      cubeGeom.size = { x: 1.3, y: 1.3, z: 1.3 }
      const cubeMesh = await factory.createMesh({ name: 'cubeMesh' }, cubeGeom)
      const cube: Geometry = await factory.createGeometry({ name: 'cube' }, cubeMesh)
      cube.mesh.materialOverride = await this.makeMaterial(factory, 'cubeMat', 0.95, 0.35, 0.12)
      cube.position = { x: -1.6, y: 0, z: 0 }

      const sphereGeom: SphereGeometry = new SphereGeometry()
      sphereGeom.radius = 0.8
      sphereGeom.segmentCount = 32
      const sphereMesh = await factory.createMesh({ name: 'sphereMesh' }, sphereGeom)
      const sphere: Geometry = await factory.createGeometry({ name: 'sphere' }, sphereMesh)
      sphere.mesh.materialOverride = await this.makeMaterial(factory, 'sphereMat', 0.2, 0.6, 0.95)
      sphere.position = { x: 0, y: 0, z: 0 }
      this.sphere = sphere

      const planeGeom: PlaneGeometry = new PlaneGeometry()
      planeGeom.size = { x: 1.4, y: 1.4 }
      const planeMesh = await factory.createMesh({ name: 'planeMesh' }, planeGeom)
      const plane: Geometry = await factory.createGeometry({ name: 'plane' }, planeMesh)
      plane.mesh.materialOverride = await this.makeMaterial(factory, 'planeMat', 0.3, 0.85, 0.45)
      plane.position = { x: 1.6, y: 0, z: 0 }
      // PlaneGeometry lies in XZ by default; rotate 90deg around X to face the camera.
      plane.rotation = { x: 0.7071, y: 0, z: 0, w: 0.7071 }

      const camera: Camera = await factory.createCamera({ name: 'camera' })
      camera.position = { x: 0, y: 0.6, z: this.camZ }
      camera.fov = 45
      camera.nearPlane = 0.1
      camera.farPlane = 100
      camera.enabled = true
      this.camera = camera

      const sun: Light = await factory.createLight({ name: 'sun' }, LightType.DIRECTIONAL)
      sun.intensity = this.lightIntensity
      sun.rotation = { x: 0.25, y: 0.4, z: 0, w: 1 }
      sun.enabled = true
      this.sun = sun

      const root: Node | null = s.root
      if (root === null) {
        this.info = 'root is null'
        return
      }
      root.children.append(camera)
      root.children.append(sun)
      root.children.append(cube)
      root.children.append(sphere)
      root.children.append(plane)
      this.scene = s
      this.info = 'scene ok · root children = ' + root.children.count()
    } catch (e) {
      this.info = 'error: ' + String(e)
    }
  }

  private refresh(): void {
    if (this.scene !== null) {
      this.scene.renderFrame({ alwaysRender: true })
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
      Text('基础几何体：Cube / Sphere / Plane')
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

      Text('相机距离 z = ' + this.camZ.toFixed(1))
        .fontSize(13)
        .margin({ top: 12 })
      Slider({ min: 3, max: 12, value: this.camZ, step: 0.5 })
        .width('92%')
        .onChange((v: number) => {
          this.camZ = v
          if (this.camera !== null) {
            this.camera.position = { x: 0, y: 0.6, z: v }
          }
          this.refresh()
        })

      Text('灯光强度 = ' + this.lightIntensity.toFixed(1))
        .fontSize(13)
        .margin({ top: 8 })
      Slider({ min: 0, max: 12, value: this.lightIntensity, step: 0.5 })
        .width('92%')
        .onChange((v: number) => {
          this.lightIntensity = v
          if (this.sun !== null) {
            this.sun.intensity = v
          }
          this.refresh()
        })

      Row({ space: 10 }) {
        Button(this.sphereVisible ? '隐藏球体' : '显示球体')
          .fontSize(14)
          .onClick(() => {
            this.sphereVisible = !this.sphereVisible
            if (this.sphere !== null) {
              this.sphere.visible = this.sphereVisible
            }
            this.refresh()
          })
        Button('重置相机')
          .fontSize(14)
          .onClick(() => {
            this.camZ = 6
            if (this.camera !== null) {
              this.camera.position = { x: 0, y: 0.6, z: 6 }
            }
            this.refresh()
          })
      }
      .margin({ top: 12 })

      Text('改动节点属性后必须 renderFrame()，否则 GPU 侧看不到变化。')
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
