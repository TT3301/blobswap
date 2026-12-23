import Foundation

enum AppLang: String, CaseIterable {
    case en, zh, vi

    static var current: AppLang {
        let raw = UserDefaults.standard.string(forKey: "app.lang") ?? "vi"
        return AppLang(rawValue: raw) ?? .vi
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
            "req_header": "Requirements",
            "req_bundle": "Signed with the certificate's bundle ID",
            "req_siri": "Certificate has the Siri entitlement",
            "req_icloud": "iCloud Drive is on",
            "req_ios": "iOS 16.0 – 27.3",
            "icloud_hint": "Turn on iCloud Drive in Settings.",
            "note_bundle": "Won't work if the bundle ID does not match the signing certificate.",
            "status_idle": "Ready to Active",
            "status_active": "Active",
            "status_failed": "Activation failed",
            "activating": "Activating…",
            "btn_active": "Active",
            "msg_success": "Active successful — token ready.",
            "msg_fail": "Re-sign the app with the certificate's bundle ID to activate.",
            "sec_activation": "Activation",
            "sec_token": "Token",
            "sec_credits": "Credits",
            "no_token": "No token set.",
            "clear_token": "Clear token",
            "alert_title": "Are you sure?",
            "alert_msg": "Confirm that you want to clear your sandbox token",
            "confirm": "Confirm",
            "cancel": "Cancel",
        ],
        .zh: [
            "req_header": "使用要求",
            "req_bundle": "使用证书对应的 Bundle ID 签名",
            "req_siri": "证书包含 Siri 权限",
            "req_icloud": "已开启 iCloud 云盘",
            "req_ios": "iOS 16.0 – 27.3",
            "icloud_hint": "请在设置中开启 iCloud 云盘。",
            "note_bundle": "Bundle ID 与签名证书不匹配时将无法工作。",
            "status_idle": "准备激活",
            "status_active": "已激活",
            "status_failed": "激活失败",
            "activating": "激活中…",
            "btn_active": "激活",
            "msg_success": "激活成功 — Token 已就绪。",
            "msg_fail": "请使用证书的 Bundle ID 重新签名后再激活。",
            "sec_activation": "激活",
            "sec_token": "Token",
            "sec_credits": "致谢",
            "no_token": "未设置 Token。",
            "clear_token": "清除 Token",
            "alert_title": "确定吗？",
            "alert_msg": "确认要清除沙盒 Token 吗",
            "confirm": "确认",
            "cancel": "取消",
        ],
        .vi: [
            "req_header": "Yêu cầu",
            "req_bundle": "Ký đúng bundle ID của chứng chỉ",
            "req_siri": "Chứng chỉ có quyền Siri",
            "req_icloud": "Đã bật iCloud Drive",
            "req_ios": "iOS 16.0 – 27.3",
            "icloud_hint": "Hãy bật iCloud Drive trong Cài đặt.",
            "note_bundle": "Sẽ không hoạt động nếu bundle ID không khớp chứng chỉ ký.",
            "status_idle": "Sẵn sàng kích hoạt",
            "status_active": "Đã kích hoạt",
            "status_failed": "Kích hoạt thất bại",
            "activating": "Đang kích hoạt…",
            "btn_active": "Kích hoạt",
            "msg_success": "Kích hoạt thành công — token đã sẵn sàng.",
            "msg_fail": "Hãy ký lại app bằng bundle ID của chứng chỉ để kích hoạt.",
            "sec_activation": "Kích hoạt",
            "sec_token": "Token",
            "sec_credits": "Tác giả",
            "no_token": "Chưa có token.",
            "clear_token": "Xoá token",
            "alert_title": "Bạn chắc chứ?",
            "alert_msg": "Xác nhận xoá token sandbox",
            "confirm": "Xác nhận",
            "cancel": "Huỷ",
        ],
    ]
}
