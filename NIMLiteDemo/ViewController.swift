import UIKit

/// 登录页面 — 输入 AppKey / Account / Token，连接 NIM 服务。
/// Agent 定制时可替换此页面或在登录成功后 push 新的功能页面。
class ViewController: UIViewController {

    private let appKeyField = UITextField()
    private let accountField = UITextField()
    private let tokenField = UITextField()
    private let connectButton = UIButton(type: .system)
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let statusLabel = UILabel()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "NIM Lite Demo"
        view.backgroundColor = .systemGroupedBackground
        setupUI()
    }

    // MARK: - UI

    private func setupUI() {
        let headerIcon = UIImageView()
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 40, weight: .medium)
        headerIcon.image = UIImage(systemName: "bubble.left.and.bubble.right.fill", withConfiguration: iconConfig)
        headerIcon.tintColor = .systemBlue
        headerIcon.contentMode = .scaleAspectFit

        configureField(appKeyField, placeholder: "AppKey", icon: "key.fill")
        configureField(accountField, placeholder: "Account ID", icon: "person.fill")
        configureField(tokenField, placeholder: "Token", icon: "lock.fill", isSecure: true)

        appKeyField.returnKeyType = .next
        accountField.returnKeyType = .next
        tokenField.returnKeyType = .go

        connectButton.setTitle("登录", for: .normal)
        connectButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        connectButton.backgroundColor = .systemBlue
        connectButton.setTitleColor(.white, for: .normal)
        connectButton.layer.cornerRadius = 12
        connectButton.addTarget(self, action: #selector(connectTapped), for: .touchUpInside)

        spinner.hidesWhenStopped = true

        statusLabel.text = "等待连接"
        statusLabel.font = .systemFont(ofSize: 14, weight: .medium)
        statusLabel.textColor = .secondaryLabel
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0

        let fieldStack = UIStackView(arrangedSubviews: [appKeyField, accountField, tokenField])
        fieldStack.axis = .vertical
        fieldStack.spacing = 12

        let buttonRow = UIStackView(arrangedSubviews: [connectButton, spinner])
        connectButton.heightAnchor.constraint(equalToConstant: 50).isActive = true

        let mainStack = UIStackView(arrangedSubviews: [headerIcon, fieldStack, buttonRow, statusLabel])
        mainStack.axis = .vertical
        mainStack.spacing = 24
        mainStack.setCustomSpacing(32, after: headerIcon)
        mainStack.alignment = .fill
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 48),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
        ])

        headerIcon.heightAnchor.constraint(equalToConstant: 60).isActive = true
        spinner.setContentHuggingPriority(.required, for: .horizontal)

        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    private func configureField(_ field: UITextField, placeholder: String, icon: String, isSecure: Bool = false) {
        field.placeholder = placeholder
        field.font = .systemFont(ofSize: 16)
        field.borderStyle = .none
        field.backgroundColor = .secondarySystemGroupedBackground
        field.layer.cornerRadius = 12
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.isSecureTextEntry = isSecure
        field.delegate = self
        field.heightAnchor.constraint(equalToConstant: 50).isActive = true

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 15, weight: .medium)
        let iconView = UIImageView(image: UIImage(systemName: icon, withConfiguration: iconConfig))
        iconView.tintColor = .tertiaryLabel
        iconView.frame = CGRect(x: 0, y: 0, width: 36, height: 20)
        iconView.contentMode = .center
        field.leftView = iconView
        field.leftViewMode = .always
    }

    // MARK: - Actions

    @objc private func connectTapped() {
        view.endEditing(true)

        let appKey = appKeyField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let account = accountField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let token = tokenField.text ?? ""

        guard !appKey.isEmpty, !account.isEmpty else {
            statusLabel.text = "请填写 AppKey 和 Account"
            statusLabel.textColor = .systemOrange
            return
        }

        setLoading(true)
        statusLabel.text = "正在连接…"
        statusLabel.textColor = .secondaryLabel

        NIMService.shared.setup(appKey: appKey)
        NIMService.shared.login(account: account, token: token) { [weak self] result in
            guard let self else { return }
            self.setLoading(false)
            switch result {
            case .success:
                self.statusLabel.text = "登录成功 ✓"
                self.statusLabel.textColor = .systemGreen
                // Agent 可在此处 push 下一个页面，例如：
                // navigationController?.pushViewController(NextViewController(), animated: true)
            case .failure(let error):
                self.statusLabel.text = "登录失败: \(error.localizedDescription)"
                self.statusLabel.textColor = .systemRed
            }
        }
    }

    private func setLoading(_ loading: Bool) {
        connectButton.isEnabled = !loading
        connectButton.alpha = loading ? 0.6 : 1.0
        loading ? spinner.startAnimating() : spinner.stopAnimating()
        [appKeyField, accountField, tokenField].forEach { $0.isEnabled = !loading }
    }
}

// MARK: - UITextFieldDelegate

extension ViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case appKeyField: accountField.becomeFirstResponder()
        case accountField: tokenField.becomeFirstResponder()
        case tokenField: connectTapped()
        default: break
        }
        return true
    }
}
