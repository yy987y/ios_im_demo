import Foundation
import NIMSDK

/// NIM SDK 服务层，封装所有 SDK 交互逻辑。
/// Agent 定制时在此添加新的 SDK 功能调用（消息收发、群组、信令等）。
final class NIMService {

    static let shared = NIMService()
    private init() {}

    // MARK: - SDK 初始化

    /// 使用 appKey 初始化 SDK。应在登录前调用，通常放在 AppDelegate 或登录流程中。
    func setup(appKey: String) {
        let option = NIMSDKOption(appKey: appKey)
        let v2Option = V2NIMSDKOption()
        NIMSDK.shared().register(withOptionV2: option, v2Option: v2Option)
    }

    // MARK: - 登录

    func login(account: String, token: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let loginOption = V2NIMLoginOption()
        NIMSDK.shared().v2LoginService.login(account, token: token, option: loginOption) {
            DispatchQueue.main.async { completion(.success(())) }
        } failure: { error in
            DispatchQueue.main.async { completion(.failure(error as! any Error)) }
        }
    }

    // MARK: - 扩展区域
    // Agent 在此添加更多 SDK 功能，例如：
    // func sendMessage(to: String, content: String, completion: ...)
    // func fetchConversations(completion: ...)
}
