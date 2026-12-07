import { PermissionUtil, PermissionResult, PermissionState } from '@lili-peer/permissionkit';
import { Permissions, common } from '@kit.AbilityKit';

@Entry
@Component
struct Index {
  @State tip: string = '点击下方按钮，体验完整的权限申请流程';
  @State stateTag: string = '未申请';
  private context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;

  async requestLocation(): Promise<void> {
    const permissions: Array<Permissions> = [
      'ohos.permission.APPROXIMATELY_LOCATION' as Permissions,
      'ohos.permission.LOCATION' as Permissions
    ];
    const res: PermissionResult = await PermissionUtil.ensure(this.context, permissions);

    if (res.state === PermissionState.GRANTED) {
      this.stateTag = '已授权';
      this.tip = '权限已拿到，可以开始记录跑步轨迹了';
    } else if (res.state === PermissionState.PERMANENTLY_DENIED) {
      this.stateTag = '永久拒绝';
      this.tip = '你之前拒绝过且不再询问，请到 设置 > 应用 > 权限 手动开启';
    } else if (res.state === PermissionState.DENIED) {
      this.stateTag = '本次拒绝';
      this.tip = '这次拒绝了权限，仍然可以继续使用其他功能';
    } else {
      this.stateTag = '异常';
      this.tip = '申请过程出了点问题，请稍后重试';
    }
  }

  build() {
    Column() {
      Text('PermissionKit Demo')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 8 })

      Text('权限状态：' + this.stateTag)
        .fontSize(16)
        .fontColor('#333333')
        .margin({ bottom: 24 })

      Text(this.tip)
        .fontSize(14)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .margin({ bottom: 32 })

      Button('申请定位权限')
        .onClick(() => this.requestLocation())
        .width('80%')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding(24)
  }
}
