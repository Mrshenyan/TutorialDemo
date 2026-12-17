import { router } from '@kit.ArkUI'
import { emitter } from '@kit.BasicServicesKit'
import { Ch50Trace } from './ch50data/Ch50Trace'
import { CH63_OPEN_EVENT, Ch63LinkResult } from './ch63/Ch63LinkParser'

// All tutorial chapters. Append a new entry here whenever a chapter sub-package is added.
interface Chapter {
  title: string
  desc: string
  url: string
}

@Entry
@Component
struct Index {
  // ch63: warm-start App Linking events are received here even while this page is
  // still on the router stack beneath a chapter page, so the stack is not reset.
  private linkHandler: (ev: emitter.GenericEventData<Ch63LinkResult>) => void = (ev) => {
    const result: Ch63LinkResult | undefined = ev.data
    if (result && result.target.length > 0) {
      router.pushUrl({ url: result.target } as router.RouterOptions)
    }
  }

  // The main project is a list of tutorials; each item jumps to that tutorial's page.
  private chapters: Chapter[] = [
    {
      title: '第1篇：Hello World 与工程结构',
      desc: 'Empty Ability + Stage 模型，跑通第一个 Hello World',
      url: 'pages/ch01/Index'
    },
    {
      title: '第2篇：工程结构速览',
      desc: 'AppScope / entry / main_pages / module.json5 职责',
      url: 'pages/ch02/Index'
    },
    {
      title: '第3篇：Stage 模型核心概念',
      desc: 'AbilityStage / UIAbility / WindowStage / Context 与生命周期',
      url: 'pages/ch03/Index'
    },
    {
      title: '第4篇：ArkTS 语言与声明式 UI',
      desc: '声明式描述 UI：组件创建、属性方法、事件方法',
      url: 'pages/ch04/Index'
    },
    {
      title: '第5篇：自定义组件与基础语法',
      desc: '@Component / @Entry / 生命周期 / 条件渲染',
      url: 'pages/ch05/Index'
    },
    {
      title: '第6篇：@Builder 自定义构建函数',
      desc: '成员 Builder / 全局 Builder / 值传递 vs 引用传递',
      url: 'pages/ch06/Index'
    },
    {
      title: '第7篇：@BuilderParam 构建参数',
      desc: '把构建函数当参数传入子组件（插槽 / 尾随闭包）',
      url: 'pages/ch07/Index'
    },
    {
      title: '第8篇：@Styles 样式复用',
      desc: '全局 / 组件内样式，组件内优先级更高',
      url: 'pages/ch08/Index'
    },
    {
      title: '第9篇：stateStyles 动态样式',
      desc: '按 focused / pressed / normal / disabled 切换样式',
      url: 'pages/ch09/Index'
    },
    {
      title: '第10篇：@Extend 扩展组件样式',
      desc: '仅全局、针对具体组件类型、可封装私有属性与事件',
      url: 'pages/ch10/Index'
    },
    {
      title: '第11篇：状态管理入门',
      desc: '@State 状态变量变化驱动 UI 刷新；普通变量不会',
      url: 'pages/ch11/Index'
    },
    {
      title: '第12篇：@State 装饰器',
      desc: '私有数据源、简单类型直接观察、对象属性亦可',
      url: 'pages/ch12/Index'
    },
    {
      title: '第13篇：@Prop 与 @Link',
      desc: 'Prop 父子单向 / Link 父子双向（传 $ 引用）',
      url: 'pages/ch13/Index'
    },
    {
      title: '第14篇：@Provide 与 @Consume',
      desc: '跨层级双向同步，按变量名 / 别名自动配对',
      url: 'pages/ch14/Index'
    },
    {
      title: '第15篇：Observed 与 ObjectLink',
      desc: '嵌套对象的深层属性如何驱动 UI 刷新',
      url: 'pages/ch15/Index'
    },
    {
      title: '第16篇：ForEach 与 LazyForEach',
      desc: '列表渲染：中小列表与长列表懒加载',
      url: 'pages/ch16/Index'
    },
    {
      title: '第17篇：Navigation 页面导航',
      desc: 'NavPathStack + NavDestination 取代老 Router',
      url: 'pages/ch17/Index'
    },
    {
      title: '第18篇：Tabs 底部导航栏',
      desc: 'App 外壳：图标 / 角标 / 独立栈',
      url: 'pages/ch18/Index'
    },
    {
      title: '第19篇：弹窗与菜单',
      desc: 'AlertDialog / CustomDialog / 菜单浮层',
      url: 'pages/ch19/Index'
    },
    {
      title: '第20篇：动画与转场',
      desc: 'animation / transition / 共享元素 / 页面转场',
      url: 'pages/ch20/Index'
    },
    {
      title: '第21篇：网络数据请求',
      desc: 'http 模块 与 RCP 两套请求方式',
      url: 'pages/ch21/Index'
    },
    {
      title: '第22篇：数据持久化 Preferences',
      desc: '轻量级 KV 存储：增删改查与变更订阅',
      url: 'pages/ch22/Index'
    },
    {
      title: '第23篇：性能调优 Profiler（工具+实战）',
      desc: '6 个可复现场景：Launch/Frame/ArkUI/Time/Allocation/Snapshot',
      url: 'pages/ch23/Index'
    },
    {
      title: '第24篇：本地数据库 RelationalStore',
      desc: '关系型数据库：建库建表 / 增删改查 / 谓词 / 事务（记账本实战）',
      url: 'pages/ch24/Index'
    },
    {
      title: '第25篇：应用级状态管理',
      desc: 'AppStorage 全局 / LocalStorage 页面级 / Environment 设备环境',
      url: 'pages/ch25/Index'
    },
    {
      title: '第26篇：分布式 KV Store',
      desc: '单设备 KV 三步走 + 跨设备自动同步（鸿蒙分布式特色）',
      url: 'pages/ch26/Index'
    },
    {
      title: '第27篇：手势识别与 Canvas 绘图',
      desc: 'Canvas 画板 + 手指签名：onTouch / PanGesture + 保存到相册（免权限/权限双方案）',
      url: 'pages/ch27/Index'
    },
    {
      title: '第28篇：手势识别的高级用法',
      desc: '组合手势（顺序/并行/互斥）、手势优先级、缩放手势实战',
      url: 'pages/ch28/Index'
    },
    {
      title: '第29篇：手势与动画联动',
      desc: 'animateTo 显式动画 / animation 属性动画 / 手势松手回弹与双击缩放',
      url: 'pages/ch29/Index'
    },
    {
      title: '第30篇：Web 组件与混合开发',
      desc: '本地 H5 加载 / 双向通信 javaScriptProxy + runJavaScript / 请求拦截 / 深色模式与 UA',
      url: 'pages/ch30/Index'
    },
    {
      title: '第31篇：AVPlayer 多媒体播放',
      desc: '声明式 Video 组件 / AVPlayer 状态机 / XComponent 渲染视频 / 纯音频 / 进度·音量·倍速',
      url: 'pages/ch31/Index'
    },
    {
      title: '第32篇：AVRecorder 音视频录制（从基础到进阶）',
      desc: '麦克风录音+回放 / 相机录像 / 参数精调 / 实时麦克风音量条 / 录制后转码——AVRecorder 全家桶',
      url: 'pages/ch32/Index'
    },
    {
      title: '第33篇：媒体闭环三连击（媒体库·权限·状态管理）',
      desc: '相册挑选/截图存库 + user_grant 权限全链路 + @Watch/PersistentStorage/Environment 状态收尾——把 ch31/32 产物真正落地',
      url: 'pages/ch33/Index'
    },
    {
      title: '第34篇：后台任务与代理提醒',
      desc: '长时任务保活 / 延时任务省电 / 代理提醒免后台——三种后台能力一次讲清',
      url: 'pages/ch34/Index'
    },
    {
      title: '第35篇：后台音频播放与后台下载',
      desc: '长时任务 + AVSession 锁屏控制 + 音频焦点打断；后台下载完成发代理提醒',
      url: 'pages/ch35/Index'
    },
    {
      title: '第36篇：网络 RCP 进阶',
      desc: 'Session 复用 / 拦截器链（鉴权·日志·重试）/ 超时·断点续传·证书锁定',
      url: 'pages/ch36/Index'
    },
    {
      title: '第37篇：并发编程 TaskPool/Worker 与文件批量处理',
      desc: '主线程不能卡 → TaskPool 跑一次性任务；Worker 长驻通信；以沙箱文件批量校验（CPU 密集）为实战',
      url: 'pages/ch37/Index'
    },
    {
      title: '第38篇：应用间跳转 Want',
      desc: '显式精确点名 / 隐式交给系统匹配；Want 带参 + startAbilityForResult 回执——打通 Ability 级跳转',
      url: 'pages/ch38/Index'
    },
    {
      title: '第39篇：系统通知 Notification',
      desc: '基础通知 / 进度通知（下载模板）/ WantAgent 点击意图——后台干完活主动"喊"用户，点通知跳回页面',
      url: 'pages/ch39/Index'
    },
    {
      title: '第40篇：传感器 Sensor Kit（硬件互动开篇）',
      desc: '加速度计小球/摇一摇 + 陀螺仪角速度 + 环境光 lux——订阅硬件传感器实时数据',
      url: 'pages/ch40/Index'
    },
    {
      title: '第41篇：定位 Location Kit',
      desc: '一次性定位 + 连续追踪画轨迹 + 逆地理编码查地址 + 地理围栏进出提醒',
      url: 'pages/ch41/Index'
    },
    {
      title: '第42篇：扫码与相机',
      desc: '系统扫码/码制与相册识码/生成二维码 + 零权限系统相机拍照',
      url: 'pages/ch42/Index'
    },
    {
      title: '第43篇：服务卡片（桌面小组件）',
      desc: 'FormExtensionAbility 生命周期 + 桌面卡片交互 + 三种刷新机制',
      url: 'pages/ch43/Index'
    },
    {
      title: '第44篇：系统分享与剪贴板',
      desc: 'ShareKit 分享文本/链接/图片 + pasteboard 读写与零权限复制',
      url: 'pages/ch44/Index'
    },
    {
      title: '第45篇：日志与线上问题定位',
      desc: 'hilog 分级打印与脱敏 + 私有目录落盘 + hiAppEvent 打点与系统故障订阅',
      url: 'pages/ch45/Index'
    },
    {
      title: '第46篇：HUKS 密钥管理',
      desc: '密钥生成/使用/删除全走安全硬件 + AES-256-CBC 加解密实操',
      url: 'pages/ch46/Index'
    },
    {
      title: '第47篇：状态管理 V2',
      desc: 'V1 三大痛点复现 + @Local/@Param/@Once/@Event/@Monitor/@Computed/@Trace 全家桶',
      url: 'pages/ch47/Index'
    },
    {
      title: '第48篇：Sendable 跨线程对象',
      desc: '普通对象拷贝 vs @Sendable 共享 + collections.Map + 拷贝耗时实测',
      url: 'pages/ch48/Index'
    },
    {
      title: '第49篇：长列表性能与组件复用',
      desc: '300 条列表构造次数实测 + @Reusable 状态残留 + 增删时的 key 规矩',
      url: 'pages/ch49/Index'
    },
    {
      title: '第50篇：应用启动优化 AppStartup',
      desc: 'startup_config 依赖调度 + 六个启动时间点实测 + 主线程阻塞的代价',
      url: 'pages/ch50/Index'
    },
    {
      title: '第51篇：LazyForEach 的失效清单',
      desc: '五种「列表不动」+ 三种「白干」：没通知 / 换实例 / key 错 / 容器错 / 高度不给 / 整屏重建 / 退化成 forEach',
      url: 'pages/ch51/Index'
    },
    {
      title: '第52篇：NAPI 原生互通',
      desc: 'ArkTS↔C++ 类型往返 + AsyncWork 异步 + 500 万数求和性能对比',
      url: 'pages/ch52/Index'
    },
    {
      title: '第53篇：转场动画进阶',
      desc: 'geometryTransition 一镜到底 / bindContentCover 自定义模态 / motionPath 路径动画 / @AnimatableExtend',
      url: 'pages/ch53/Index'
    },
    {
      title: '第54篇：WebMessagePort 与同层渲染',
      desc: '双向端口通道 + 批量吞吐实测 / native embed 生命周期与 surfaceId',
      url: 'pages/ch54/Index'
    },
    {
      title: '第55篇：HMRouter 路由实战',
      desc: '注解式路由 + 登录拦截器 + 参数传递 + HMNavigation 容器',
      url: 'pages/ch55/Index'
    },
    {
      title: '第56篇：AVSession 媒体会话',
      desc: '元数据与激活 / position.updateTime 外推实测 / 有效指令与 401 / 队列与播控闭环',
      url: 'pages/ch56/Index'
    },
    {
      title: '第57篇：XComponent + EGL 原生渲染',
      desc: 'libraryname 注入回调 / EGL 上下文与 GLES 三角形 / 独立渲染线程 / 触摸与帧率实测',
      url: 'pages/ch57/Index'
    },
    {
      title: '第58篇：GPU 绘制引擎 drawing',
      desc: 'Pen/Brush/Path 基础 / ShaderEffect 渐变 / PathEffect 虚线 / drawing 与 Canvas2D 性能实测',
      url: 'pages/ch58/Index'
    },
    {
      title: '第59篇：3D 场景图 ArkGraphics3D',
      desc: 'Scene.load 空场景 / SceneResourceFactory 建节点 / Component3D 挂载 / 相机灯光材质',
      url: 'pages/ch59/Index'
    },
    {
      title: '第60篇：性能追踪 hiTraceMeter',
      desc: '同步打点 / 异步 taskId 并发 / traceByValue 计数 / API22 采集状态监听',
      url: 'pages/ch60/Index'
    },
    {
      title: '第61篇：响应式布局与折叠屏',
      desc: 'GridRow 断点 / WindowSize 与 ComponentSize / 窗口尺寸监听 / 折叠态降级',
      url: 'pages/ch61/Index'
    },
    {
      title: '第62篇：无障碍与适老化',
      desc: '语义树 / accessibilityGroup / 焦点顺序 / fp 与 vp 字号缩放 / 对比度',
      url: 'pages/ch62/Index'
    },
    {
      title: '第63篇：AppLinking 深度链接',
      desc: 'deferredLink / Want 冷启动与热启动 / 白名单与参数校验 / emitter 路由',
      url: 'pages/ch63/Index'
    }
  ]

  aboutToAppear(): void {
    // ch50: the first frame of the whole app. Only the very first call counts —
    // coming back here from a sub-page must not overwrite the cold-start number.
    if (Ch50Trace.tPageAppear === 0) {
      Ch50Trace.tPageAppear = Date.now()
    }
    // ch63: subscribe once; the handler stays alive while this page is on the stack.
    emitter.on<Ch63LinkResult>(CH63_OPEN_EVENT, this.linkHandler)
  }

  aboutToDisappear(): void {
    emitter.off<Ch63LinkResult>(CH63_OPEN_EVENT, this.linkHandler)
  }

  build() {
    Column() {
      Text('鸿蒙零基础教程 · Demo 合集')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24, bottom: 16 })

      List({ space: 12 }) {
        ForEach(this.chapters, (c: Chapter) => {
          ListItem() {
            Row() {
              Column({ space: 4 }) {
                Text(c.title).fontSize(18).fontWeight(FontWeight.Medium)
                Text(c.desc).fontSize(13).fontColor('#666')
              }
              Blank()
              Text('>').fontSize(18).fontColor('#999')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .onClick(() => router.pushUrl({ url: c.url }))
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .height('100%')
  }
}
