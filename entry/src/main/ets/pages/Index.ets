import { Category, Item } from './ItemModel';
import { addDialog, editdialog } from './StorageDialogs';
import { StorageDb } from './storageDb';
import { common } from '@kit.AbilityKit';
import { DetailPage} from "./DetailPage"

@Entry
@Component
struct Index {
  // 状态变量：物品列表
  @State itemList: Item[] = [];
  private db:StorageDb = new StorageDb()

  async aboutToAppear(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext
    await this.db.init(context)
    this.itemList = await this.db.queryAll()
  }

  // 实现添加物品和编辑弹窗的
  dialogController:CustomDialogController|null = null
  editDialogController:CustomDialogController|null = null
  idRecorder:string = ""  //编辑功能要用的，用于记录ForEach传出来的参数

  @State query: string = '';  // 维护用户实时输入
  private appliedQuery:string = ""; // 确保用户真的点搜索了，才显示搜索结果：这个变量只在用户点击搜索按钮的时候被赋值
  private refreshSeqRecorder:number = -1  // 用于确保页面显示用户最后发出的请求
  @State appliedCategory:string = ""  // 用于记录用户的筛选类别
  private pathStack:NavPathStack = new NavPathStack()

  // 将itemList改为符合当前筛选条件的
  refresh = async ():Promise<void> =>
  {
    const seq = ++this.refreshSeqRecorder // 增加搜素守卫：确保以后发出的请求为准（只能保证读数据库的竞态不会发生）
    let list:Item[] = []
    const kw:string = this.appliedQuery.trim()
    if(kw!=="" || this.appliedCategory!==""){
      list = await this.db.dealSearchAndFilter(this.appliedQuery,this.appliedCategory)
    }
    else list = await this.db.queryAll()

    if(this.refreshSeqRecorder !== seq) return ; // 增加搜素守卫：确保以后发出的请求为准（只能保证读数据库的竞态不会发生）
    this.itemList = list // 触发重新渲染
  }

  // 删除记录
  deleteFn = async (targetId:string):Promise<void>=>
  {
    await this.db.deleteItem(targetId)
    await this.refresh()
  }

  // 添加记录
  addFn = async (item: Item): Promise<void> => {
    await this.db.insertItem(item)
    await this.refresh()
  }

  closeFn = ():void =>
  {
    this.dialogController?.close()
    this.editDialogController?.close()
  }

  // 编辑记录
  editFn = async (item:Item):Promise<void> =>
  {
    await this.db.updateItem(item)
    await this.refresh()
  }

  getTargetItem = ():Item|undefined =>
  {
    return this.itemList.find((item:Item)=>{return item.id===this.idRecorder})
  }

  // 数量旁边的 - 和 +
  changeCountFn = async(id:string, delta:number):Promise<void> =>
  {
    await this.db.changeCount(id,delta)
    await this.refresh()
  }

  // 生成筛选的下拉列表
  filterMenuElementGenerator = ():MenuElement[] =>
  {
    let list:MenuElement[] = []
    list.push({
      value:this.appliedCategory===""? "✓ 全部类别" : "全部类别",
      action:()=>{
        this.appliedCategory=""
        this.refresh()
      }
    })
    Category.forEach((oneCategory:string)=>{
      list.push({
        value: this.appliedCategory === oneCategory? `✓ ${oneCategory}` : `${oneCategory}`,
        action:()=>{
          this.appliedCategory = oneCategory
          this.refresh()
        }
      })
    })
    return list
  }

  // 新增功能的CustomDialogController的builder的回调函数
  @Builder
  addDialogBuilder(){
    addDialog({addFn:this.addFn, closeFn:this.closeFn})
  }

  // 编辑功能的CustomDialogController的builder的回调函数
  @Builder
  editDialogBuilder(){
    editdialog({
      editFn:this.editFn,
      closeFn:this.closeFn,
      getTargetItemFn:this.getTargetItem
    })
  }

  // 跳转框架的回调函数
  @Builder
   pageMap(name:string,param:Object){
  if(name==="detail") DetailPage({item:param as Item})
  }


  build() {
    Navigation(this.pathStack){
      Column() {
        //标题
        Text(`家庭储物管理系统`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({top:20,bottom:10})
        // 搜索模块：输入栏  “x”  “搜索”按钮
        Row(){
          // 搜索输入框
          Row(){
            TextInput({placeholder:"搜索物品名称或位置",text:this.query})
              .layoutWeight(1).height(40)
              .onChange((value:string)=>{
                this.query=value
                if(value === ""){
                  this.appliedQuery = ""
                  this.refresh()
                }
              })
            Button("x")
              .width(30).height(40).padding(0).fontSize(16).fontColor(Color.Gray).backgroundColor(Color.Transparent)
              .onClick(()=>{
                this.query = ""
                this.appliedQuery = ""
                this.refresh()
              })
          }
          .layoutWeight(1).alignItems(VerticalAlign.Center)  // 搜索输入栏和“X”的布局
          // 搜索按钮
          Button("搜索")
            .height('40')
            .onClick(()=>{
              this.appliedQuery = this.query
              this.refresh()
            })
        }
        .width('90%').margin({ bottom: 15 })  // 整个搜索模块的布局
        // 筛选模块，单独一行靠右
        Row() {
          Button(this.appliedCategory === "" ? "筛选" : this.appliedCategory)
            .height(40).fontSize(13)
            .padding({ left: 14, right: 14 })
            .backgroundColor(this.appliedCategory === "" ? Color.White : Color.Pink)
            .fontColor(this.appliedCategory === "" ? Color.Black : Color.White)
            .bindMenu(this.filterMenuElementGenerator())
        }
        .width('90%')
        .justifyContent(FlexAlign.End)
        .margin({ bottom: 10 })
        // 如果用户搜索无法命中，要提示用户
        if(this.itemList.length === 0){
          Column(){
            if(this.appliedQuery.trim()==="" && this.appliedCategory===""){
              Text('还没有物品，点右下角 + 添加')
                .fontSize(14)
                .fontColor(Color.Gray)
            }
            else{
              Text("没有符合条件的结果")
                .fontSize(14)
                .fontColor(Color.Gray)
            }
          }
          .layoutWeight(1)
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }
        // 如果搜索命中了，渲染列表
        else{
          List(){
            //ForEach第一个参数：要操作的数组
            ForEach(this.itemList, (item:Item)=>{
              ListItem(){
                Column(){
                  // 第一排
                  Row(){
                    Text(item.name)
                      .fontSize(18).fontWeight(FontWeight.Bold)
                    Text(item.category)
                      .fontSize(12).fontColor(Color.White).backgroundColor(Color.Pink).padding({top:6,bottom:6,left:6,right:6}).borderRadius(10)
                  }
                  .width("100%")
                  .justifyContent(FlexAlign.SpaceBetween)
                  // 第二排
                  Text(`📍${item.location}`)
                    .margin({top:8,bottom:8}).width("100%").fontSize(12).fontColor(Color.Gray)
                  // 第三排
                  Row() {
                    Row() {
                      Text(`数量:${item.count}`)
                        .margin({ right: 15 }).fontSize(15)
                      // 按钮：点击数量-1
                      Button("-")
                        .onClick(async()=>{await this.changeCountFn(item.id,-1)})
                        .enabled(item.count > 1)
                        .width(30).height(26).padding(0).backgroundColor(Color.Gray)
                      // 按钮：点击数量+1
                      Button("+")
                        .onClick(async()=>{await this.changeCountFn(item.id,1)})
                        .width(30).height(26).padding(0).margin({right:15}).backgroundColor(Color.Gray)
                      // 如果有备注，UI显示出来
                      if (item.note) {
                        Text(`备注:${item.note}`)
                          .fontSize(15)
                      }
                    }
                    Button("删除")
                      .fontSize(12).height(26).padding({ left: 8, right: 8 })
                      .onClick(() => {
                        AlertDialog.show({
                          title:`确定删除`,
                          message:`确定要删除${item.name}吗`,
                          primaryButton:{
                            value:"取消",
                            action:()=>{}
                          },
                          secondaryButton:{
                            value:'确定',
                            action:async ()=>{
                              await this.deleteFn(item.id)
                            }
                          }
                        })
                      })
                  }
                  .width("100%")
                  .justifyContent(FlexAlign.SpaceBetween)
                  .alignItems(VerticalAlign.Center)
                }
                .width('100%')
                .padding(16)                    // 1. 内边距：让文字不要贴着卡片边缘
                .backgroundColor(Color.White)   // 2. 背景色：设置成白色，和整体的灰色背景（#F1F3F5）区分开
                .borderRadius(12)
                .shadow({radius: 4, color: '#1A000000',offsetY: 2})
              }
              .margin({bottom:5,top:5})
              .gesture(  //长按卡片，编辑; gesture()是一个方法，接收一个手势对象作为参数
                LongPressGesture()  // 创建一个“长按手势对象”，作为参数传给gesture
                  .onAction(()=>{  // “长按手势对象”的方法：设置触发回调
                    this.idRecorder = item.id
                    this.editDialogController = new CustomDialogController({
                      builder:()=>{this.editDialogBuilder()},
                      autoCancel:false,
                    })
                    this.editDialogController.open()
                  })
              )
              .onClick(()=>{  // 点击卡片，跳转详情页
                console.info("点击了卡片，准备跳转")
                this.pathStack.pushPath({name:"detail",param:item})
              })
            },(item: Item) => JSON.stringify(item))
          }
          .layoutWeight(1) //吃掉其他组件的剩余空间
        }
        // 新增物品
        Button(`+`)
          .fontSize(`15`)
          .alignSelf(ItemAlign.End) // 让这个Button在父容器的交叉轴（水平方向）靠右
          .margin({top:5,bottom:10})
          .onClick(()=>{
            this.dialogController = new CustomDialogController({
              builder:(()=>{this.addDialogBuilder()}),
              autoCancel:false,
            })
            this.dialogController.open()
          })
      }
        .width("100%")
        .height("100%")                // 撑满屏幕高度
        .backgroundColor('#F1F3F5')    // 设置浅灰色背景
    }
    .navDestination(this.pageMap)
  }
}



