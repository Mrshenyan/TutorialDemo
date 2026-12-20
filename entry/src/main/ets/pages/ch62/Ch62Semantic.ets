import { accessibility } from '@kit.AccessibilityKit'
import { common } from '@kit.AbilityKit'
import { router } from '@kit.ArkUI'

// Chapter 62 §1: the screen reader reads the semantic tree, not the raw UI tree.
// Every attribute here changes only the accessible node, never the visible layout.
@Entry
@Component
struct Ch62Semantic {
  @State selected: boolean = false
  @State semanticHint: string = '点下方任意卡片，这里显示对应的语义节点说明'
  @State announceStatus: string = '尚未发送朗读事件'

  // 3-arg EventInfo ctor (API 11): event type / bundle name / trigger action.
  // Sending an event never turns a screen reader on; it only posts to an active service.
  private announce(): void {
    try {
      const ctx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext
      const evt: accessibility.EventInfo = new accessibility.EventInfo(
        'announceForAccessibility', ctx.abilityInfo.bundleName, 'click'
      )
      accessibility.sendAccessibilityEvent(evt).then(() => {
        this.announceStatus = '事件已提交：announceForAccessibility（读屏开启时才会播报）'
      }).catch((err: Error) => {
        this.announceStatus = '提交失败：' + err.message
      })
    } catch (e) {
      this.announceStatus = '构造或发送异常，事件未提交'
    }
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('① 语义树：读屏看到的不是 UI 树')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16 })

        Text('三层模型：UI 组件树 → ArkUI 语义树 → AccessibilityExtension → 读屏。读屏只遍历语义树；一个节点即使画出来了，没进语义树就等于不存在。')
          .fontSize(13)
          .fontColor('#666')
          .width('92%')

        Text('A · 图标按钮：没有语义文本 vs 补上语义文本')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#317af7')
          .width('92%')
          .margin({ top: 4 })

        Column({ space: 6 }) {
          Text('坏：只有图形，读屏读不出含义').fontSize(12).fontColor('#C62828')
          Row({ space: 24 }) {
            Text('★').fontSize(28)
            Text('☆').fontSize(28)
            Text('✕').fontSize(28)
          }
          Text('模拟读屏：按钮 / 按钮 / 按钮 —— 分不出收藏、取消和关闭')
            .fontSize(12).fontColor('#C62828')
        }
        .width('92%').padding(12).backgroundColor('#FFF3F3').borderRadius(8)
        .onClick(() => {
          this.semanticHint = 'A 坏写法：三个图标只有可见字符，没有 accessibilityText'
        })

        Column({ space: 6 }) {
          Text('好：accessibilityText + accessibilityDescription').fontSize(12).fontColor('#2E7D32')
          Row({ space: 24 }) {
            Text('★').fontSize(28).accessibilityText('收藏')
            Text('☆').fontSize(28).accessibilityText('取消收藏')
            Text('✕').fontSize(28).accessibilityText('关闭')
              .accessibilityDescription('双击关闭当前页面')
          }
          Text('模拟读屏：收藏 / 取消收藏 / 关闭，双击关闭当前页面')
            .fontSize(12).fontColor('#2E7D32')
        }
        .width('92%').padding(12).backgroundColor('#F1F8E9').borderRadius(8)
        .onClick(() => {
          this.semanticHint = 'A 好写法：语义节点有名称，还有双击后的行为提示'
        })

        Text('B · accessibilityGroup：把多个子节点合并成一个语义节点')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Row({ space: 8 }) {
          Column({ space: 6 }) {
            Text('坏：逐节点朗读').fontSize(12).fontColor('#C62828')
            Row({ space: 6 }) {
              Text('12').fontSize(16)
              Text('条未读').fontSize(16)
            }
            Text('读屏：12 → 条未读').fontSize(11).fontColor('#C62828')
          }.layoutWeight(1)

          Column({ space: 6 }) {
            Text('好：合并成一个节点').fontSize(12).fontColor('#2E7D32')
            Row({ space: 6 }) {
              Text('12').fontSize(16)
              Text('条未读').fontSize(16)
            }
            .accessibilityGroup(true, { accessibilityPreferred: true })
            .accessibilityText('12 条未读消息')
            Text('读屏：12 条未读消息').fontSize(11).fontColor('#2E7D32')
          }.layoutWeight(1)
        }
        .width('92%').padding(12).backgroundColor('#F5F5F5').borderRadius(8)
        .onClick(() => {
          this.semanticHint = 'B 组：accessibilityGroup(true) 让子节点不再单独成为焦点，accessibilityPreferred 决定拼接时优先取子节点的 accessibilityText'
        })

        Text('C · no-hide-descendants：视觉还在，语义被整块抹掉')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Column({ space: 4 }) {
          Text('坏：这两行看得见，但读屏整块跳过').fontSize(12).fontColor('#C62828')
          Column({ space: 4 }) {
            Text('余额 128 元').fontSize(16)
            Text('今日到期').fontSize(14).fontColor('#666')
          }
          .accessibilityLevel('no-hide-descendants')
          Text('模拟读屏：什么也读不到（子节点也被隐藏）').fontSize(12).fontColor('#C62828')
        }
        .width('92%').padding(12).backgroundColor('#FFF3F3').borderRadius(8)
        .onClick(() => {
          this.semanticHint = 'C 坑：no-hide-descendants 不只隐藏自己，还隐藏所有后代；装饰性单节点才用 no'
        })

        Text('D · accessibilitySelected：状态要进语义树，不能只靠颜色')
          .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#317af7')
          .width('92%').margin({ top: 6 })

        Row() {
          Text('会员套餐 · ' + (this.selected ? '已选中' : '未选中'))
            .fontSize(15).layoutWeight(1)
            .fontColor(this.selected ? '#2E7D32' : '#333')
          Button('切换选中').fontSize(13)
            .onClick(() => {
              this.selected = !this.selected
              this.semanticHint = 'D 状态：accessibilitySelected(' + this.selected + ')，读屏会播报选中/未选中'
            })
        }
        .width('92%').padding(12).backgroundColor('#F5F5F5').borderRadius(8)
        .accessibilitySelected(this.selected)
        .accessibilityText('会员套餐，' + (this.selected ? '已选中' : '未选中'))

        Text('语义提示：' + this.semanticHint)
          .fontSize(13).fontColor('#1565C0').width('92%').margin({ top: 8 })

        Button('发送朗读事件 announceForAccessibility')
          .width('92%').fontSize(14).backgroundColor('#1565C0')
          .margin({ top: 8 })
          .onClick(() => this.announce())

        Text('事件状态：' + this.announceStatus)
          .fontSize(12).fontColor('#666').width('92%')

        Text('能力边界：应用只能向已开启的读屏服务提交事件，不能在 App 内强行打开读屏；开关永远在系统设置里。')
          .fontSize(12).fontColor('#888').width('92%')

        Button('返回').width('92%').margin({ top: 12 })
          .onClick(() => router.back())
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }
}
