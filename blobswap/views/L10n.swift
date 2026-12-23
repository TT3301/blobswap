import Foundation

enum AppLang: String, CaseIterable {
    case en, zh, vi

    static var current: AppLang {
        let raw = UserDefaults.standard.string(forKey: "app.lang") ?? "en"
        return AppLang(rawValue: raw) ?? .en
    }

    var displayName: String {
        switch self {
        case .en: return "English"
        case .zh: return "中文"
        case .vi: return "Tiếng Việt"
        }
    }

    func t(_ key: String) -> String {
        return AppLang.strings[self]?[key] ?? AppLang.strings[.en]?[key] ?? key
    }

    private static let strings: [AppLang: [String: String]] = [
        .en: [
            "onboard.title": "hotd0g",
            "onboard.subtitle": "Sandbox access helper",
            "onboard.req_header": "Requirements",
            "onboard.req_bundle": "App must be signed with the certificate's bundle ID",
            "onboard.req_siri": "Certificate must include the Siri entitlement",
            "onboard.req_ios": "iOS 17.0 – 27.3",
            "onboard.ios_ok": "Supported",
            "onboard.ios_bad": "Unsupported iOS version",
            "onboard.note_bundle": "This app will not work if the bundle ID does not match the signing certificate.",
            "onboard.btn_active": "Activate",
            "onboard.activating": "Activating…",
            "onboard.success": "Activation successful — token ready.",
            "onboard.fail": "Activation failed. Re-sign with the certificate's bundle ID and Siri entitlement.",
            "onboard.btn_continue": "Continue",
            "onboard.btn_retry": "Retry",
            "onboard.credits": "Credits",
            "onboard.lang": "Language",
        ],
        .zh: [
            "onboard.title": "hotd0g",
            "onboard.subtitle": "沙盒访问助手",
            "onboard.req_header": "使用要求",
            "onboard.req_bundle": "App 必须使用证书对应的 Bundle ID 签名",
            "onboard.req_siri": "证书必须包含 Siri 权限",
            "onboard.req_ios": "iOS 17.0 – 27.3",
            "onboard.ios_ok": "版本支持",
            "onboard.ios_bad": "iOS 版本不支持",
            "onboard.note_bundle": "Bundle ID 与签名证书不匹配时，本 App 将无法正常工作。",
            "onboard.btn_active": "激活",
            "onboard.activating": "激活中…",
            "onboard.success": "激活成功 — Token 已就绪。",
            "onboard.fail": "激活失败。请使用证书的 Bundle ID 与 Siri 权限重新签名。",
            "onboard.btn_continue": "继续",
            "onboard.btn_retry": "重试",
            "onboard.credits": "致谢",
            "onboard.lang": "语言",
        ],
        .vi: [
            "onboard.title": "hotd0g",
            "onboard.subtitle": "Công cụ cấp quyền sandbox",
            "onboard.req_header": "Yêu cầu",
            "onboard.req_bundle": "App bắt buộc phải ký với bundle ID của chứng chỉ",
            "onboard.req_siri": "Chứng chỉ phải có quyền Siri",
            "onboard.req_ios": "iOS 17.0 – 27.3",
            "onboard.ios_ok": "Phiên bản hỗ trợ",
            "onboard.ios_bad": "iOS không được hỗ trợ",
            "onboard.note_bundle": "App sẽ không hoạt động nếu bundle ID không khớp với chứng chỉ ký.",
            "onboard.btn_active": "Kích hoạt",
            "onboard.activating": "Đang kích hoạt…",
            "onboard.success": "Kích hoạt thành công — token đã sẵn sàng.",
            "onboard.fail": "Kích hoạt thất bại. Hãy ký lại với bundle ID và quyền Siri của chứng chỉ.",
            "onboard.btn_continue": "Tiếp tục",
            "onboard.btn_retry": "Thử lại",
            "onboard.credits": "Tác giả",
            "onboard.lang": "Ngôn ngữ",
        ],
    ]
}
