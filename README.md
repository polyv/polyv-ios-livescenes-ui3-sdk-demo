# 保利威 iOS 多场景 Demo · UI 3.0

示例提供手机开播和云直播观看两个入口，使用 1.45.0 版 PLVLiveScenesSDK、PLVBusinessSDK 和 PLVFoundationSDK。

| 入口 | 模块 | 主要页面 |
| --- | --- | --- |
| 三分屏开播 | PLVLiveStreamerScene | PLVLSStreamerViewController |
| 纯视频开播 | PLVStreamerAloneScene | PLVSAStreamerViewController |
| UI 3.0 直播与回放 | PLVLiveWatchScene | PLVLWRoomViewController |

公共代码位于 PLVLiveCommonModule。PLVScreenShareExtension 是开播端的 ReplayKit 屏幕共享扩展。

## 打开工程

最低部署版本为 iOS 15.0。使用 Xcode 和 CocoaPods，在仓库根目录执行以下命令。

```sh
pod install --deployment
open PolyvLiveScenesDemo.xcworkspace
```

选择 PolyvLiveScenesDemo Scheme。工程已提交，日常构建无需安装 XcodeGen。若变更文件分组、Target 或构建设置，可修改 project.yml，使用 XcodeGen 2.46.0 运行 `xcodegen generate`，然后重新执行 `pod install --deployment`。

## 真机配置

1. 在本机创建 `Config/Signing.local.xcconfig`，填写 `DEVELOPMENT_TEAM = 你的团队ID`。主应用和扩展自动使用同一团队，Git 会忽略此文件。也可在 Xcode 的 Signing & Capabilities 里分别选择团队。
2. 在项目 Build Settings 修改 DEMO_BUNDLE_ID 为团队可用的标识。扩展标识会自动追加 .PLVScreenShareExtension。
3. 在两个 Target 的 Signing & Capabilities → App Groups 中选择同一个已注册的组。默认组为 `group.cn.plv.PolyvLiveScenesDemo.UI3.ScreenShare`。更换团队或 Bundle ID 时，请同步更新两个 .entitlements 中的完整组名，并核对 Build Settings 中的 SCREEN_SHARE_GROUP 与之相同。签名时 Xcode 需要读取明确的组名，主应用和扩展运行时从 Info.plist 读取该值。
4. 在 iPhone 或 iPad 上运行。开播登录后根据频道类型进入三分屏或纯视频预览。观看登录页支持扫码或手动填写频道和账号参数，默认跟随频道布局，也可手动选横屏或竖屏。

请使用自己的测试账号。示例中的客户端登录流程仅供调试，生产环境请在服务端管理密钥。请勿将账号、密钥或签名文件提交到仓库。

## 无签名编译

```sh
xcodebuild -workspace PolyvLiveScenesDemo.xcworkspace \
  -scheme PolyvLiveScenesDemo -configuration Debug \
  -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

将 Debug 替换为 Release 可验证发布配置。无签名构建仅用于编译检查。
