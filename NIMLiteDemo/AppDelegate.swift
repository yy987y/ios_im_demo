import UIKit
import NIMSDK

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // NIMSDK 初始化配置
        let appKey = "YOUR_APP_KEY"  // 替换为你的 AppKey

        // 初始化 NIM SDK (NIMSDK_LITE 使用 NIMSDK 配置类)
        let option = NIMSDKOption(appKey: appKey)
        
        let v2Option = V2NIMSDKOption()

        // 注册并初始化 SDK
        NIMSDK.shared().register(withOptionV2: option, v2Option: v2Option)

        print("NIMSDK_LITE 初始化完成")
        
        let loginOption = V2NIMLoginOption()
        NIMSDK.shared().v2LoginService.login("", token: "", option: loginOption) {
            print("NIMSDK_LITE 登录成功")
        } failure: { error in
            
        }

        window = UIWindow(frame: UIScreen.main.bounds)
        let viewController = ViewController()
        window?.rootViewController = viewController
        window?.makeKeyAndVisible()

        return true
    }
}
