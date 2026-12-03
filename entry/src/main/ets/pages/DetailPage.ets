import { Item } from "./ItemModel"

@Component  // 标记这是一个组件
export struct DetailPage{
  item:Item = new Item('', '', '', 0, " ")  // 用来收参数的

  build(){
    NavDestination(){
      Column() {
        // 顶部导航栏
        Row() {
          Text('物品详情').fontSize(18).fontWeight(FontWeight.Bold)
          Blank()
          Text('编辑').fontSize(16).fontColor('#007DFF')
        }
        .width('90%').padding({ top: 15, bottom: 15 }).alignItems(VerticalAlign.Center)

        Divider().width('100%')

        // 物品信息卡片
        Column() {
          // 物品名称 + 类别
          Row() {
            Text(this.item.name)
              .fontSize(24).fontWeight(FontWeight.Bold)
            Text(this.item.category)
              .fontSize(12).fontColor(Color.White).backgroundColor(Color.Pink).padding({ top: 4, bottom: 4, left: 10, right: 10 }).borderRadius(12)
          }
          .width('100%').justifyContent(FlexAlign.SpaceBetween).alignItems(VerticalAlign.Center).margin({ bottom: 20 })

          // 位置
          Row() {
            Text('📍 存放位置: ')
              .fontSize(14).fontColor(Color.Gray)
            Text(this.item.location)
              .fontSize(16)
          }
          .width('100%')
          .margin({ bottom: 12 })

          // 数量
          Row() {
            Text('📦 数量: ')
              .fontSize(14).fontColor(Color.Gray)
            Text(String(this.item.count))
              .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#FF9500')
          }
          .width('100%')
          .margin({ bottom: 12 })

          // 备注
          if (this.item.note) {
            Row(){
              Text('备注: ')
                .fontSize(14).fontColor(Color.Gray)
              Text(this.item.note)
                .fontSize(16)
            }
            .width('100%')
            .margin({ bottom: 12 })
          }
        }
        .width('85%').padding(20).backgroundColor(Color.White).borderRadius(12).shadow({ radius: 6, color: '#1A000000', offsetY: 2 }).margin({ top: 20 })
      }
    }
      //.hideTitleBar(true)
      .width('100%').height('100%').backgroundColor('#F1F3F5')
  }
}