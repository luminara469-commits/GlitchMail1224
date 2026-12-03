import SwiftUI
import PhotosUI
import AuthenticationServices
import AVFoundation
import Security
import UniformTypeIdentifiers
import UIKit
import CoreText
import CryptoKit
import UserNotifications

// UNIVERSAL MOBILE APP FACTORY — GLITCH MAIL IOS NATIVE
// BY: FAIZ_FAHMI_ID

// MARK: - Config

enum GMConfig {
    static let baseURL = "https://glitchmods.com/Setoremail/"
    static let versionCode = "6"
    static let versionName = "6.0"
    static let bundleId = "com.glitchmods.glitchmail"
    static let callbackScheme = "glitchmail"
}

// MARK: - Theme (Synced with Theme.kt)

struct GMTile {
    let bg: Color
    let fg: Color

    init(bg: Color, fg: Color) {
        self.bg = bg
        self.fg = fg
    }
}

enum GM {
    static func bg(_ dark: Bool) -> Color { dark ? Color(hex: 0x0B1220) : Color(hex: 0xF3F6FD) }
    static func card(_ dark: Bool) -> Color { dark ? Color(hex: 0x131D33) : Color.white }
    static func ink(_ dark: Bool) -> Color { dark ? Color(hex: 0xF1F5F9) : Color(hex: 0x0F172A) }
    static func ink2(_ dark: Bool) -> Color { dark ? Color(hex: 0xCBD5E1) : Color(hex: 0x334155) }
    static func mute(_ dark: Bool) -> Color { dark ? Color(hex: 0x94A3B8) : Color(hex: 0x8590A6) }
    static func line(_ dark: Bool) -> Color { dark ? Color(hex: 0x243250) : Color(hex: 0xE7EBF5) }
    static func brand(_ dark: Bool) -> Color { dark ? Color(hex: 0x4F8CFF) : Color(hex: 0x2563EB) }
    static func rose(_ dark: Bool) -> Color { dark ? Color(hex: 0xFF5A78) : Color(hex: 0xDC2644) }
    static func green(_ dark: Bool) -> Color { dark ? Color(hex: 0x34D399) : Color(hex: 0x059669) }

    static let grad = LinearGradient(
        colors: [Color(hex: 0x2B7DF2), Color(hex: 0x2563EB), Color(hex: 0x4B47DC)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let podiumGold = LinearGradient(
        colors: [Color(hex: 0xFBBF24), Color(hex: 0xF59E0B), Color(hex: 0xD97706)],
        startPoint: .top,
        endPoint: .bottom
    )
    static let podiumSilver = LinearGradient(
        colors: [Color(hex: 0xCBD5E1), Color(hex: 0x94A3B8), Color(hex: 0x64748B)],
        startPoint: .top,
        endPoint: .bottom
    )
    static let podiumBronze = LinearGradient(
        colors: [Color(hex: 0xE29B63), Color(hex: 0xD08040), Color(hex: 0xB45309)],
        startPoint: .top,
        endPoint: .bottom
    )

    static func cardShadow(_ dark: Bool) -> Color {
        dark ? Color.black.opacity(0.32) : Color(hex: 0x0F172A).opacity(0.055)
    }

    static func heroGlow(_ dark: Bool) -> Color {
        brand(dark).opacity(dark ? 0.34 : 0.24)
    }

    static let surfaceFallback = Color(uiColor: .secondarySystemBackground)

    static func tileBlue(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x16284A), fg: Color(hex: 0x6CA2FF)) : GMTile(bg: Color(hex: 0xE6F0FF), fg: Color(hex: 0x2563EB))
    }
    static func tileSky(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x10303F), fg: Color(hex: 0x55BDF0)) : GMTile(bg: Color(hex: 0xE1F2FC), fg: Color(hex: 0x0A7BB8))
    }
    static func tileAmber(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x3A2A0E), fg: Color(hex: 0xFFB84D)) : GMTile(bg: Color(hex: 0xFFF3E0), fg: Color(hex: 0xE08A00))
    }
    static func tileViolet(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x2B1C47), fg: Color(hex: 0xC084FC)) : GMTile(bg: Color(hex: 0xF3E8FF), fg: Color(hex: 0x9333EA))
    }
    static func tileRose(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x3F1620), fg: Color(hex: 0xFF6B85)) : GMTile(bg: Color(hex: 0xFFE6EA), fg: Color(hex: 0xDC2644))
    }
    static func tileIndigo(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x1E2149), fg: Color(hex: 0x8B85FF)) : GMTile(bg: Color(hex: 0xE9EBFF), fg: Color(hex: 0x4F46E5))
    }
    static func tileGreen(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x0F3327), fg: Color(hex: 0x34D399)) : GMTile(bg: Color(hex: 0xE0F7EC), fg: Color(hex: 0x059669))
    }
    static func tileTeal(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x0E3330), fg: Color(hex: 0x2DD4BF)) : GMTile(bg: Color(hex: 0xDCF6F3), fg: Color(hex: 0x0D9488))
    }
    static func tileSlate(_ dark: Bool) -> GMTile {
        dark ? GMTile(bg: Color(hex: 0x1E293B), fg: Color(hex: 0x94A3B8)) : GMTile(bg: Color(hex: 0xEEF1F6), fg: Color(hex: 0x64748B))
    }

    static func soft(_ dark: Bool) -> Color { dark ? Color(hex: 0x1A2442) : Color(hex: 0xF8FAFF) }
    static func softLine(_ dark: Bool) -> Color { dark ? Color(hex: 0x243250) : Color(hex: 0xDBE8FF) }
    static func stepLine(_ dark: Bool) -> Color { dark ? Color(hex: 0x243250) : Color(hex: 0xE1EAFB) }
    static func vioSoft(_ dark: Bool) -> Color { dark ? Color(hex: 0x241A3D) : Color(hex: 0xF7F2FF) }
    static func vioLine(_ dark: Bool) -> Color { dark ? Color(hex: 0x3A2A5E) : Color(hex: 0xE6D9FB) }
    static func violet(_ dark: Bool) -> Color { dark ? Color(hex: 0xC084FC) : Color(hex: 0x7C3AED) }
    static let vioLabel = Color(hex: 0xA78BFA)
}

enum Lux {
    static func gold(_ dark: Bool) -> Color { dark ? Color(hex: 0xF6D06F) : Color(hex: 0xE9B949) }
    static func goldDeep(_ dark: Bool) -> Color { dark ? Color(hex: 0xF6D06F) : Color(hex: 0xC98A12) }

    static let goldBrushColors: [Color] = [Color(hex: 0xF8DF8E), Color(hex: 0xE9B949), Color(hex: 0xC98A12)]
    static let goldBrush = LinearGradient(
        colors: goldBrushColors,
        startPoint: .leading,
        endPoint: .trailing
    )
    static let goldDiag = LinearGradient(
        colors: [Color(hex: 0xFBE9A6), Color(hex: 0xE9B949), Color(hex: 0xB87A0C)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let goldVert = LinearGradient(
        colors: [Color(hex: 0xF8DF8E), Color(hex: 0xC98A12)],
        startPoint: .top,
        endPoint: .bottom
    )
    static let nightColors: [Color] = [Color(hex: 0x0A1544), Color(hex: 0x1B3BB8), Color(hex: 0x5A3FD8)]
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }

    func blended(with other: Color, fraction: Double) -> Color {
        let f = min(1.0, max(0.0, fraction))
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 1
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 1
        UIColor(self).getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        UIColor(other).getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return Color(
            .sRGB,
            red: Double(r1) + (Double(r2) - Double(r1)) * f,
            green: Double(g1) + (Double(g2) - Double(g1)) * f,
            blue: Double(b1) + (Double(b2) - Double(b1)) * f,
            opacity: Double(a1) + (Double(a2) - Double(a1)) * f
        )
    }
}

// MARK: - JSON Wrapper

final class JObj {
    let raw: [String: Any]

    init(_ raw: [String: Any] = [:]) {
        self.raw = raw
    }

    static func parse(_ data: Data) -> JObj? {
        guard let obj = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
            return nil
        }
        return JObj(obj)
    }

    func isNull(_ key: String) -> Bool {
        guard let val = raw[key] else { return true }
        return val is NSNull
    }

    func str(_ key: String) -> String? {
        guard let val = raw[key], !(val is NSNull) else { return nil }
        if let s = val as? String { return s }
        if let n = val as? NSNumber { return n.stringValue }
        return nil
    }

    func optString(_ key: String, _ fallback: String = "") -> String {
        str(key) ?? fallback
    }

    func optInt(_ key: String, _ fallback: Int = 0) -> Int {
        guard let val = raw[key], !(val is NSNull) else { return fallback }
        if let i = val as? Int { return i }
        if let n = val as? NSNumber { return n.intValue }
        if let s = val as? String, let i = Int(s) { return i }
        return fallback
    }

    func optInt64(_ key: String, _ fallback: Int64 = 0) -> Int64 {
        guard let val = raw[key], !(val is NSNull) else { return fallback }
        if let i = val as? Int64 { return i }
        if let n = val as? NSNumber { return n.int64Value }
        if let s = val as? String, let i = Int64(s) { return i }
        return fallback
    }

    func optBool(_ key: String, _ fallback: Bool = false) -> Bool {
        guard let val = raw[key], !(val is NSNull) else { return fallback }
        if let b = val as? Bool { return b }
        if let n = val as? NSNumber { return n.intValue != 0 }
        if let s = val as? String {
            let low = s.lowercased()
            if low == "true" || low == "1" { return true }
            if low == "false" || low == "0" { return false }
        }
        return fallback
    }

    func optObj(_ key: String) -> JObj? {
        guard let dict = raw[key] as? [String: Any] else { return nil }
        return JObj(dict)
    }

    func objs(_ key: String) -> [JObj] {
        guard let arr = raw[key] as? [[String: Any]] else {
            if let anyArr = raw[key] as? [Any] {
                return anyArr.compactMap { ($0 as? [String: Any]).map { JObj($0) } }
            }
            return []
        }
        return arr.map { JObj($0) }
    }

    func strs(_ key: String) -> [String] {
        guard let arr = raw[key] as? [Any] else { return [] }
        return arr.compactMap { item in
            if item is NSNull { return nil }
            if let s = item as? String { return s }
            if let n = item as? NSNumber { return n.stringValue }
            return nil
        }
    }

    func int64s(_ key: String) -> [Int64] {
        guard let arr = raw[key] as? [Any] else { return [] }
        return arr.compactMap { item in
            if let n = item as? NSNumber { return n.int64Value }
            if let s = item as? String { return Int64(s) }
            return nil
        }
    }

    func arrayOfArrays(_ key: String) -> [[String]] {
        guard let arr = raw[key] as? [Any] else { return [] }
        return arr.compactMap { row in
            guard let inner = row as? [Any] else { return nil }
            return inner.map { item -> String in
                if item is NSNull { return "" }
                if let s = item as? String { return s }
                if let n = item as? NSNumber { return n.stringValue }
                return ""
            }
        }
    }

    func rawArray(_ key: String) -> [Any] {
        raw[key] as? [Any] ?? []
    }
}

// MARK: - Models

struct ServerState: Equatable {
    var serverOn: Bool
    var title: String
    var message: String
    var untilTs: Int64?
    var nowTs: Int64
    var countdown: Bool
    var minCode: Int
    var latestCode: Int
    var updateUrl: String
    var updateMsg: String
    var fetchedAt: TimeInterval

    init(
        serverOn: Bool = true,
        title: String = "",
        message: String = "",
        untilTs: Int64? = nil,
        nowTs: Int64 = 0,
        countdown: Bool = true,
        minCode: Int = 0,
        latestCode: Int = 0,
        updateUrl: String = "",
        updateMsg: String = "",
        fetchedAt: TimeInterval = ProcessInfo.processInfo.systemUptime
    ) {
        self.serverOn = serverOn
        self.title = title
        self.message = message
        self.untilTs = untilTs
        self.nowTs = nowTs
        self.countdown = countdown
        self.minCode = minCode
        self.latestCode = latestCode
        self.updateUrl = updateUrl
        self.updateMsg = updateMsg
        self.fetchedAt = fetchedAt
    }

    func remainingSec() -> Int64? {
        guard let u = untilTs else { return nil }
        let elapsed = Int64(ProcessInfo.processInfo.systemUptime - fetchedAt)
        return max(0, u - nowTs - elapsed)
    }

    static func parse(_ j: JObj?) -> ServerState {
        guard let j = j else { return ServerState() }
        let until: Int64? = j.isNull("until_ts") ? nil : j.optInt64("until_ts")
        return ServerState(
            serverOn: j.optBool("server_on", true),
            title: j.optString("title"),
            message: j.optString("message"),
            untilTs: until,
            nowTs: j.optInt64("now_ts"),
            countdown: j.optBool("countdown", true),
            minCode: j.optInt("min_code"),
            latestCode: j.optInt("latest_code"),
            updateUrl: j.optString("update_url"),
            updateMsg: j.optString("update_msg")
        )
    }
}

enum ScreenState: Equatable {
    case loading
    case offline(String)
    case maintenance(ServerState)
    case update(ServerState)
    case login
    case main
}

enum AuthMode: Equatable {
    case login
    case register
    case verify
    case forgotEmail
    case forgotReset
}

enum AppRoute: Hashable {
    case notifs, harga, rules, leaderboard, faq, misi, telegram, autoWd, verify, referral, storBulk, memberChat
    case staff, staffReview, staffWd, staffChat, staffChatRoom, staffAppeals, staffUsers, staffAnn, staffBlacklist, staffAudit, staffStats, panel
}

struct PanelRef: Hashable, Identifiable {
    let key: String
    let query: String
    var id: String { key + query }

    init(key: String = "", query: String = "") {
        self.key = key
        self.query = query
    }
}

struct NotifItem: Identifiable {
    let id: Int64
    let title: String
    let body: String
    let time: String
    let read: Bool

    init(id: Int64 = 0, title: String = "", body: String = "", time: String = "", read: Bool = false) {
        self.id = id
        self.title = title
        self.body = body
        self.time = time
        self.read = read
    }
}

struct DialogInfo: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let ok: Bool

    init(title: String = "", message: String = "", ok: Bool = true) {
        self.title = title
        self.message = message
        self.ok = ok
    }
}

struct MenuItem: Identifiable {
    let id = UUID()
    let icon: String
    let tile: GMTile
    let label: String
    let action: () -> Void

    init(icon: String = "circle", tile: GMTile = GMTile(bg: .blue.opacity(0.12), fg: .blue), label: String = "", action: @escaping () -> Void = {}) {
        self.icon = icon
        self.tile = tile
        self.label = label
        self.action = action
    }
}

enum ApiResult {
    case ok(JObj)
    case maintenance(ServerState)
    case updateRequired(ServerState)
    case unauthorized
    case error(code: String, message: String)
}

enum DlResult {
    case file(data: Data, name: String, mime: String)
    case fail(ApiResult)
}

@MainActor
final class ChatState: ObservableObject {
    @Published var msgs: [JObj] = []
    @Published var lastId: Int64 = 0
    @Published var raw: JObj? = nil
    @Published var info: JObj? = nil
    @Published var error: String? = nil

    func reset() {
        msgs = []
        lastId = 0
        raw = nil
        info = nil
        error = nil
    }

    func apply(_ j: JObj) {
        error = nil
        raw = j
        info = j.optObj("thread")
        let status = info?.optString("status") ?? ""
        if info == nil || status == "closed" {
            msgs = []
            lastId = 0
            return
        }
        for m in j.objs("messages") {
            let id = m.optInt64("id")
            if !msgs.contains(where: { $0.optInt64("id") == id }) {
                msgs.append(m)
            }
            if id > lastId {
                lastId = id
            }
        }
    }
}

// MARK: - Keychain & Preferences Store

final class GMStore {
    private let defaults = UserDefaults.standard
    private let service = GMConfig.bundleId
    private let tokenAccount = "auth_token"

    var token: String? {
        get { readKeychain(account: tokenAccount) }
        set {
            if let v = newValue {
                saveKeychain(account: tokenAccount, value: v)
                welcomeDone = false
            } else {
                deleteKeychain(account: tokenAccount)
            }
        }
    }

    var welcomeDone: Bool {
        get { defaults.bool(forKey: "gm_welcome_done") }
        set { defaults.set(newValue, forKey: "gm_welcome_done") }
    }

    var theme: String {
        get { defaults.string(forKey: "gm_theme") ?? "auto" }
        set { defaults.set(newValue, forKey: "gm_theme") }
    }

    var pushToken: String? {
        get { defaults.string(forKey: "gm_fcm") }
        set { defaults.set(newValue, forKey: "gm_fcm") }
    }

    var pendingRef: String? {
        get { defaults.string(forKey: "gm_pending_ref") }
        set {
            if let v = newValue, !v.isEmpty {
                defaults.set(v, forKey: "gm_pending_ref")
            } else {
                defaults.removeObject(forKey: "gm_pending_ref")
            }
        }
    }

    var lastNotifId: Int64 {
        get { Int64(defaults.integer(forKey: "gm_last_notif_id")) }
        set { defaults.set(Int(newValue), forKey: "gm_last_notif_id") }
    }

    var deviceId: String {
        if let saved = defaults.string(forKey: "gm_device_id"), saved.count == 24 {
            return saved
        }
        if let kc = readKeychain(account: "device_id"), kc.count == 24 {
            defaults.set(kc, forKey: "gm_device_id")
            return kc
        }
        let vendor = UIDevice.current.identifierForVendor?.uuidString ?? ""
        let seed = vendor.count >= 8 ? "gm|\(vendor)" : UUID().uuidString
        let digest = SHA256.hash(data: Data(seed.utf8))
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        let id = String(hex.prefix(24))
        defaults.set(id, forKey: "gm_device_id")
        saveKeychain(account: "device_id", value: id)
        return id
    }

    private func saveKeychain(account: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        deleteKeychain(account: account)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]
        SecItemAdd(query as CFDictionary, nil)
    }

    private func readKeychain(account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func deleteKeychain(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - API Client

final class GMApi {
    private let store: GMStore
    private let session: URLSession

    init(store: GMStore) {
        self.store = store
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 30
        cfg.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: cfg)
    }

    func call(_ path: String, body: [String: Any]? = nil, auth: Bool = true) async -> ApiResult {
        guard let url = URL(string: GMConfig.baseURL + "api/" + path) else {
            return .error(code: "bad_url", message: "URL server tidak valid.")
        }
        var req = URLRequest(url: url)
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue(GMConfig.versionCode, forHTTPHeaderField: "X-App-Version")
        req.setValue(store.deviceId, forHTTPHeaderField: "X-Device-Id")
        if auth, let t = store.token {
            req.setValue(t, forHTTPHeaderField: "X-Auth-Token")
        }
        if let body = body {
            req.httpMethod = "POST"
            req.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
            req.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
        } else {
            req.httpMethod = "GET"
        }
        return await exec(req)
    }

    func form(_ path: String, fields: [String: String]) async -> ApiResult {
        guard let url = URL(string: GMConfig.baseURL + "api/" + path) else {
            return .error(code: "bad_url", message: "URL server tidak valid.")
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")
        req.setValue(GMConfig.versionCode, forHTTPHeaderField: "X-App-Version")
        req.setValue(store.deviceId, forHTTPHeaderField: "X-Device-Id")
        if let t = store.token {
            req.setValue(t, forHTTPHeaderField: "X-Auth-Token")
        }
        let encoded = fields.map { k, v in
            let ek = k.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? k
            let ev = v.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? v
            return "\(ek)=\(ev)"
        }.joined(separator: "&")
        req.httpBody = encoded.data(using: .utf8)
        return await exec(req)
    }

    func multipart(
        _ path: String,
        fields: [String: String],
        fileField: String,
        fileName: String,
        mime: String,
        data: Data
    ) async -> ApiResult {
        guard let url = URL(string: GMConfig.baseURL + "api/" + path) else {
            return .error(code: "bad_url", message: "URL server tidak valid.")
        }
        let boundary = "Boundary-\(UUID().uuidString)"
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        req.setValue(GMConfig.versionCode, forHTTPHeaderField: "X-App-Version")
        req.setValue(store.deviceId, forHTTPHeaderField: "X-Device-Id")
        if let t = store.token {
            req.setValue(t, forHTTPHeaderField: "X-Auth-Token")
        }
        var body = Data()
        for (k, v) in fields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(k)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(v)\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"\(fileField)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mime)\r\n\r\n".data(using: .utf8)!)
        body.append(data)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        req.httpBody = body
        return await exec(req)
    }

    func download(
        _ path: String,
        upload: (field: String, fileName: String, data: Data)? = nil,
        fields: [String: String] = [:]
    ) async -> DlResult {
        guard let url = URL(string: GMConfig.baseURL + "api/" + path) else {
            return .fail(.error(code: "bad_url", message: "URL server tidak valid."))
        }
        var req = URLRequest(url: url)
        req.setValue(GMConfig.versionCode, forHTTPHeaderField: "X-App-Version")
        req.setValue(store.deviceId, forHTTPHeaderField: "X-Device-Id")
        if let t = store.token {
            req.setValue(t, forHTTPHeaderField: "X-Auth-Token")
        }
        if let upload = upload {
            let boundary = "Boundary-\(UUID().uuidString)"
            req.httpMethod = "POST"
            req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            var body = Data()
            for (k, v) in fields {
                body.append("--\(boundary)\r\n".data(using: .utf8)!)
                body.append("Content-Disposition: form-data; name=\"\(k)\"\r\n\r\n".data(using: .utf8)!)
                body.append("\(v)\r\n".data(using: .utf8)!)
            }
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(upload.field)\"; filename=\"\(upload.fileName)\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: application/octet-stream\r\n\r\n".data(using: .utf8)!)
            body.append(upload.data)
            body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
            req.httpBody = body
        } else {
            req.httpMethod = "GET"
        }

        do {
            let (data, resp) = try await session.data(for: req)
            guard let http = resp as? HTTPURLResponse else {
                return .fail(.error(code: "network", message: "Tidak ada koneksi ke server."))
            }
            let ctype = http.value(forHTTPHeaderField: "Content-Type") ?? ""
            if (200...299).contains(http.statusCode), !ctype.lowercased().hasPrefix("application/json") {
                let cd = http.value(forHTTPHeaderField: "Content-Disposition") ?? ""
                let name = extractFilename(from: cd) ?? "unduhan.bin"
                let mime = ctype.components(separatedBy: ";").first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "application/octet-stream"
                return .file(data: data, name: name, mime: mime.isEmpty ? "application/octet-stream" : mime)
            }
            guard let j = JObj.parse(data) else {
                return .fail(.error(code: "bad_response", message: "Respons server tidak valid (HTTP \(http.statusCode))."))
            }
            let err = j.optString("error")
            if http.statusCode == 503 && err == "maintenance" {
                return .fail(.maintenance(ServerState.parse(j.optObj("state"))))
            }
            if http.statusCode == 426 {
                return .fail(.updateRequired(ServerState.parse(j.optObj("state"))))
            }
            if http.statusCode == 401 && err == "unauthorized" {
                return .fail(.unauthorized)
            }
            let msg = j.optString("message")
            return .fail(.error(code: err, message: msg.isEmpty ? "Unduhan gagal." : msg))
        } catch {
            return .fail(.error(code: "network", message: "Tidak ada koneksi ke server."))
        }
    }

    private func exec(_ req: URLRequest) async -> ApiResult {
        do {
            let (data, resp) = try await session.data(for: req)
            guard let http = resp as? HTTPURLResponse else {
                return .error(code: "network", message: "Tidak ada koneksi ke server.")
            }
            guard let j = JObj.parse(data) else {
                return .error(code: "bad_response", message: "Respons server tidak valid (HTTP \(http.statusCode)).")
            }
            let err = j.optString("error")
            if http.statusCode == 503 && err == "maintenance" {
                return .maintenance(ServerState.parse(j.optObj("state")))
            }
            if http.statusCode == 426 {
                return .updateRequired(ServerState.parse(j.optObj("state")))
            }
            if http.statusCode == 401 && err == "unauthorized" {
                return .unauthorized
            }
            if j.optBool("ok") {
                return .ok(j)
            }
            let msg = j.optString("message")
            let resolved = !msg.isEmpty ? msg : (err.contains(" ") ? err : "Terjadi kesalahan.")
            return .error(code: err, message: resolved)
        } catch {
            return .error(code: "network", message: "Tidak ada koneksi ke server.")
        }
    }

    private func extractFilename(from header: String) -> String? {
        guard let range = header.range(of: #"filename="?([^";]+)"?"#, options: .regularExpression) else {
            return nil
        }
        var part = String(header[range])
        part = part.replacingOccurrences(of: "filename=", with: "")
        part = part.trimmingCharacters(in: CharacterSet(charactersIn: "\""))
        return part.isEmpty ? nil : part
    }
}

// MARK: - ASWebAuthenticationSession Presenter

@MainActor
final class WebAuthPresenter: NSObject, ASWebAuthenticationPresentationContextProviding {
    static let shared = WebAuthPresenter()
    private var activeSession: ASWebAuthenticationSession?

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow }) ?? ASPresentationAnchor()
    }

    func start(url: URL, callbackScheme: String, completion: @escaping (URL?, Error?) -> Void) {
        let session = ASWebAuthenticationSession(url: url, callbackURLScheme: callbackScheme) { callbackURL, error in
            Task { @MainActor in
                self.activeSession = nil
                completion(callbackURL, error)
            }
        }
        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = false
        self.activeSession = session
        session.start()
    }
}

// MARK: - Helpers

func formatRp(_ amount: Int64) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: "id_ID")
    let formatted = formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    return "Rp \(formatted)"
}

func statusInfo(_ s: String, dark: Bool) -> (String, GMTile) {
    switch s {
    case "pending": return ("Menunggu ACC", GM.tileAmber(dark))
    case "approved": return ("Disetujui", GM.tileGreen(dark))
    case "rejected": return ("Ditolak", GM.tileRose(dark))
    case "processing": return ("Diproses", GM.tileSky(dark))
    case "paid": return ("Dibayar", GM.tileGreen(dark))
    default: return (s, GM.tileSlate(dark))
    }
}

func siteUrl(_ rel: String?) -> String? {
    guard let rel = rel, !rel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
    if rel.hasPrefix("http://") || rel.hasPrefix("https://") { return rel }
    let trimmed = rel.drop(while: { $0 == "/" })
    return GMConfig.baseURL + trimmed
}

func compressJpeg(from data: Data, maxDim: CGFloat) -> Data? {
    guard let image = UIImage(data: data) else { return nil }
    let size = image.size
    let maxSide = max(size.width, size.height)
    let scale = maxSide > maxDim ? (maxDim / maxSide) : 1.0
    let targetSize = CGSize(width: max(1, size.width * scale), height: max(1, size.height * scale))
    let renderer = UIGraphicsImageRenderer(size: targetSize)
    let resized = renderer.image { _ in
        image.draw(in: CGRect(origin: .zero, size: targetSize))
    }
    return resized.jpegData(compressionQuality: 0.85)
}

func urlEncode(_ s: String) -> String {
    s.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? s
}

func tglWib(_ ts: Int64) -> String {
    let months = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]
    let date = Date(timeIntervalSince1970: TimeInterval(ts))
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(secondsFromGMT: 7 * 3600) ?? TimeZone(identifier: "Asia/Jakarta") ?? .current
    let comps = cal.dateComponents([.day, .month, .year, .hour, .minute], from: date)
    let d = comps.day ?? 1
    let mIdx = max(0, min(11, (comps.month ?? 1) - 1))
    let y = comps.year ?? 2026
    let h = comps.hour ?? 0
    let minVal = comps.minute ?? 0
    return String(format: "%d %@ %d, %02d:%02d", d, months[mIdx], y, h, minVal)
}

func richText(_ s: String, boldColor: Color, baseColor: Color) -> Text {
    let parts = s.components(separatedBy: "**")
    if parts.count < 3 {
        return Text(s).foregroundColor(baseColor)
    }
    var acc = Text("")
    for (i, part) in parts.enumerated() {
        let piece: Text
        if i % 2 == 1 {
            piece = Text(part).fontWeight(.bold).foregroundColor(boldColor)
        } else {
            piece = Text(part).foregroundColor(baseColor)
        }
        acc = acc + piece
    }
    return acc
}

@MainActor
enum GMHaptic {
    static func light() {
        let g = UIImpactFeedbackGenerator(style: .light)
        g.impactOccurred()
    }

    static func medium() {
        let g = UIImpactFeedbackGenerator(style: .medium)
        g.impactOccurred()
    }

    static func selection() {
        let g = UISelectionFeedbackGenerator()
        g.selectionChanged()
    }

    static func notify(_ ok: Bool) {
        let g = UINotificationFeedbackGenerator()
        g.notificationOccurred(ok ? .success : .error)
    }
}

final class GMFontLoader: ObservableObject {
    static let shared = GMFontLoader()
    @Published private(set) var postScriptNames: [Int: String] = [:]
    private let lock = NSLock()
    private var cachedNames: [Int: String] = [:]
    private var started = false

    private let weights = [400, 500, 600, 700, 800]
    private let cssURL = "https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"

    func preload() {
        lock.lock()
        let already = started
        if !already { started = true }
        lock.unlock()
        guard !already else { return }

        Task.detached(priority: .utility) { [weak self] in
            guard let self = self else { return }
            let registered = await self.loadOrDownload()
            if !registered.isEmpty {
                self.lock.lock()
                self.cachedNames = registered
                self.lock.unlock()
                await MainActor.run {
                    self.postScriptNames = registered
                }
            }
        }
    }

    func font(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let target: Int = {
            switch weight {
            case .heavy, .black: return 800
            case .bold: return 700
            case .semibold: return 600
            case .medium: return 500
            default: return 400
            }
        }()
        lock.lock()
        let name = cachedNames[target]
        lock.unlock()
        if let name = name {
            return .custom(name, size: size)
        }
        return .system(size: size, weight: weight)
    }

    private func loadOrDownload() async -> [Int: String] {
        let fm = FileManager.default
        guard let baseDir = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return [:]
        }
        let dir = baseDir.appendingPathComponent("gm_fonts", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)

        var files: [Int: URL] = [:]
        for w in weights {
            files[w] = dir.appendingPathComponent("pjs_\(w).ttf")
        }

        let needsDownload = files.values.contains { url in
            let size = (try? fm.attributesOfItem(atPath: url.path)[.size] as? NSNumber)?.intValue ?? 0
            return size < 1000
        }

        if needsDownload, let url = URL(string: cssURL) {
            if let (cssData, _) = try? await URLSession.shared.data(from: url),
               let css = String(data: cssData, encoding: .utf8) {
                var chosen: [Int: String] = [:]
                var prevLatin = false
                let blocks = css.components(separatedBy: "@font-face")
                for (i, block) in blocks.enumerated() {
                    if i == 0 {
                        prevLatin = block.trimmingCharacters(in: .whitespacesAndNewlines).hasSuffix("/* latin */")
                        continue
                    }
                    let w = firstMatch(in: block, pattern: #"font-weight:\s*(\d+)"#).flatMap { Int($0) }
                    let fontUrl = firstMatch(in: block, pattern: #"url\(([^)]+)\)"#)
                        .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "'\"")) }
                    if let w = w, let fontUrl = fontUrl, (prevLatin || chosen[w] == nil) {
                        chosen[w] = fontUrl
                    }
                    prevLatin = block.trimmingCharacters(in: .whitespacesAndNewlines).hasSuffix("/* latin */")
                }

                for (w, fileURL) in files {
                    let curSize = (try? fm.attributesOfItem(atPath: fileURL.path)[.size] as? NSNumber)?.intValue ?? 0
                    if curSize > 1000 { continue }
                    guard let remoteStr = chosen[w], let remoteURL = URL(string: remoteStr) else { continue }
                    if let (data, resp) = try? await URLSession.shared.data(from: remoteURL),
                       (resp as? HTTPURLResponse)?.statusCode == 200,
                       data.count > 1000 {
                        try? data.write(to: fileURL, options: .atomic)
                    }
                }
            }
        }

        var out: [Int: String] = [:]
        for (w, fileURL) in files {
            guard let data = try? Data(contentsOf: fileURL), data.count > 1000,
                  let provider = CGDataProvider(data: data as CFData),
                  let cgFont = CGFont(provider) else { continue }
            CTFontManagerRegisterGraphicsFont(cgFont, nil)
            if let psName = cgFont.postScriptName as String? {
                out[w] = psName
            }
        }
        return out
    }

    private func firstMatch(in text: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ns = text as NSString
        guard let match = regex.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)),
              match.numberOfRanges > 1 else { return nil }
        return ns.substring(with: match.range(at: 1))
    }
}

@MainActor
func copyToClipboard(_ text: String, vm: AppViewModel? = nil) {
    UIPasteboard.general.string = text
    GMHaptic.light()
    vm?.showToast("Disalin.")
}


// MARK: - AppViewModel

@MainActor
final class AppViewModel: ObservableObject {
    private let store = GMStore()
    private lazy var api = GMApi(store: store)

    @Published var screen: ScreenState = .loading
    @Published var loginBusy: Bool = false
    @Published var loginError: String? = nil
    @Published var need2fa: Bool = false
    @Published var themeMode: String = "auto"
    @Published var googleClientId: String? = nil
    @Published var pendingGoogle: String? = nil
    @Published var authMode: AuthMode = .login
    @Published var authEmail: String = ""
    @Published var authInfo: String? = nil
    @Published var pendingRef: String? = nil

    @Published var tab: Int = 0
    @Published var stack: [AppRoute] = []
    @Published var data: [String: JObj] = [:]
    @Published var unread: Int = 0
    @Published var notifs: [NotifItem] = []

    @Published var busy: Bool = false
    @Published var dialog: DialogInfo? = nil
    @Published var bulkReport: JObj? = nil
    @Published var panelStack: [PanelRef] = []
    @Published var panelErr: [String: String] = [:]
    @Published var welcomeVisible: Bool = false
    @Published var toastMessage: String? = nil
    @Published var shareFileURL: URL? = nil

    @Published var memberChat = ChatState()
    @Published var staffChat = ChatState()
    @Published var staffThreadId: Int = 0
    @Published var chatUploading: Bool = false

    private var extras: [String: String] = [:]
    private var endpoints: [String: String] = [:]
    private var actions: [String: String] = [:]
    private var pendingPushUrl: String? = nil
    private var pendingGoogleKind: String = "ticket"
    private var googleRef: String = ""
    private var lastChatTypingAt: TimeInterval = 0
    private var pollTask: Task<Void, Never>? = nil

    var preferredScheme: ColorScheme? {
        switch themeMode {
        case "dark": return .dark
        case "light": return .light
        default: return nil
        }
    }

    var home: JObj? { data["home"] }

    var staffRole: String {
        home?.optObj("user")?.optString("role") ?? "member"
    }

    var isStaff: Bool {
        let r = staffRole
        return r == "owner" || r == "admin" || r == "reseller"
    }

    var staffBadge: Int {
        guard let c = data["s_overview"]?.optObj("counts") else { return 0 }
        return c.optInt("review") + c.optInt("withdrawals") + c.optInt("appeals") + c.optInt("chat_waiting")
    }

    init() {
        themeMode = store.theme
        pendingRef = store.pendingRef
        GMFontLoader.shared.preload()
        start()
        startBackgroundMonitor()
    }

    deinit {
        pollTask?.cancel()
    }

    func authToken() -> String? { store.token }
    func setTheme(_ m: String) { themeMode = m; store.theme = m }
    func dismissWelcome() { welcomeVisible = false }
    func dismissDialog() { dialog = nil }
    func showError(_ title: String, _ msg: String) { dialog = DialogInfo(title: title, message: msg, ok: false) }
    func panelStore(_ r: PanelRef) -> String { "p_" + r.key + r.query }

    func showToast(_ msg: String) {
        toastMessage = msg
        Task {
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if toastMessage == msg { toastMessage = nil }
        }
    }

    private func deviceName() -> String {
        "Apple \(UIDevice.current.model)"
    }

    private func startBackgroundMonitor() {
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self = self else { return }
                let delayNs: UInt64 = {
                    if case .maintenance = self.screen { return 15_000_000_000 }
                    return 30_000_000_000
                }()
                try? await Task.sleep(nanoseconds: delayNs)
                if Task.isCancelled { return }
                await self.checkStatus(initial: false)
                if case .main = self.screen {
                    self.refreshHome()
                    if self.isStaff { self.sload("overview") }
                    _ = await self.fetchNotifsAndNotify()
                }
            }
        }
    }

    func refreshOnResume() {
        guard case .main = screen, store.token != nil else { return }
        refreshHome()
        if isStaff { sload("overview") }
        loadNotifs()
    }

    func performBackgroundFetch(completion: @escaping (UIBackgroundFetchResult) -> Void) {
        guard store.token != nil else {
            completion(.noData)
            return
        }
        Task { @MainActor [weak self] in
            guard let self = self else {
                completion(.noData)
                return
            }
            let hasNew = await self.fetchNotifsAndNotify()
            completion(hasNew ? .newData : .noData)
        }
    }

    func start() {
        screen = .loading
        Task { await checkStatus(initial: true) }
    }

    private func checkStatus(initial: Bool) async {
        let r = await api.call("app_status.php", auth: false)
        switch r {
        case .ok(let j):
            let s = ServerState.parse(j.optObj("state"))
            if let cid = j.str("google_client_id"), !cid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                googleClientId = cid
            } else {
                googleClientId = nil
            }
            let curVersion = Int(GMConfig.versionCode) ?? 6
            if !s.serverOn {
                screen = .maintenance(s)
            } else if s.minCode > curVersion {
                screen = .update(s)
            } else {
                switch screen {
                case .maintenance, .update, .loading, .offline:
                    enterApp()
                default:
                    break
                }
            }
        case .maintenance(let s):
            screen = .maintenance(s)
        case .updateRequired(let s):
            screen = .update(s)
        case .error(_, let msg):
            if initial || screen == .loading {
                screen = .offline(msg)
            }
        case .unauthorized:
            break
        }
    }

    private func enterApp() {
        if store.token == nil {
            screen = .login
        } else {
            screen = .main
            if let pt = store.pushToken, !pt.isEmpty {
                Task { _ = await api.call("push_token.php", body: ["fcm_token": pt]) }
            }
            refreshHome()
            loadNotifs()
            if let p = pendingPushUrl {
                pendingPushUrl = nil
                openFromPush(p)
            }
        }
    }

    private func gate(_ r: ApiResult) -> JObj? {
        switch r {
        case .ok(let j):
            return j
        case .maintenance(let s):
            screen = .maintenance(s)
            return nil
        case .updateRequired(let s):
            screen = .update(s)
            return nil
        case .unauthorized:
            localLogout("Sesi berakhir. Silakan masuk lagi.")
            return nil
        case .error(let code, let msg):
            if code == "blocked" { localLogout(msg) }
            return nil
        }
    }

    private func localLogout(_ message: String?) {
        store.token = nil
        data.removeAll()
        unread = 0
        notifs.removeAll()
        store.lastNotifId = 0
        updateAppBadge(0)
        stack.removeAll()
        panelStack.removeAll()
        panelErr.removeAll()
        welcomeVisible = false
        memberChat.reset()
        staffChat.reset()
        tab = 0
        need2fa = false
        pendingGoogle = nil
        dialog = nil
        bulkReport = nil
        loginError = message
        screen = .login
    }

    // MARK: Auth Actions

    func setAuthMode(_ m: AuthMode) {
        authMode = m
        loginError = nil
        authInfo = nil
        need2fa = false
        pendingGoogle = nil
    }

    private func authFail(_ r: ApiResult) {
        switch r {
        case .maintenance(let s): screen = .maintenance(s)
        case .updateRequired(let s): screen = .update(s)
        case .error(_, let msg): loginError = msg
        default: loginError = "Terjadi kesalahan. Coba lagi."
        }
    }

    func onReferralLink(_ raw: String?) {
        let c = String((raw ?? "").filter { $0.isLetter || $0.isNumber }.lowercased().prefix(12))
        guard !c.isEmpty else { return }
        if store.token != nil {
            dialog = DialogInfo(title: "Kamu sudah punya akun", message: "Kode referal hanya berlaku untuk pendaftaran akun baru.", ok: false)
            return
        }
        store.pendingRef = c
        pendingRef = c
        loginError = nil
        authInfo = nil
        authMode = .register
    }

    private func clearPendingRef() {
        store.pendingRef = nil
        pendingRef = nil
    }

    private func finishLogin(_ j: JObj) {
        if let tok = j.str("token") {
            store.token = tok
        }
        need2fa = false
        pendingGoogle = nil
        authMode = .login
        clearPendingRef()
        enterApp()
        let note = j.optString("ref_note")
        if !note.isEmpty {
            dialog = DialogInfo(title: "Info referral", message: note, ok: false)
        }
    }

    func login(email: String, password: String, code: String) {
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        pendingGoogle = nil
        Task {
            defer { loginBusy = false }
            var body: [String: Any] = [
                "email": email.trimmingCharacters(in: .whitespacesAndNewlines),
                "password": password,
                "device_name": deviceName()
            ]
            let c = code.trimmingCharacters(in: .whitespacesAndNewlines)
            if !c.isEmpty { body["code"] = c }
            let r = await api.call("login.php", body: body, auth: false)
            switch r {
            case .ok(let j): finishLogin(j)
            case .maintenance(let s): screen = .maintenance(s)
            case .updateRequired(let s): screen = .update(s)
            case .error(let errCode, let msg):
                if errCode == "need_2fa" { need2fa = true }
                loginError = msg
            case .unauthorized:
                loginError = "Gagal masuk."
            }
        }
    }

    func loginWithGoogle(ref: String = "") {
        guard !loginBusy else { return }
        guard let cid = googleClientId, !cid.isEmpty else {
            loginError = "Login Google belum diaktifkan di website."
            return
        }
        googleRef = String(ref.filter { $0.isLetter || $0.isNumber }.lowercased().prefix(12))
        var urlStr = GMConfig.baseURL + "google_login.php?app=1&hw=" + urlEncode(store.deviceId)
        if !googleRef.isEmpty {
            urlStr += "&ref=" + urlEncode(googleRef)
        }
        guard let authURL = URL(string: urlStr) else {
            loginError = "URL login Google tidak valid."
            return
        }
        loginBusy = true
        loginError = nil
        WebAuthPresenter.shared.start(url: authURL, callbackScheme: GMConfig.callbackScheme) { [weak self] callbackURL, error in
            guard let self = self else { return }
            self.loginBusy = false
            if let callbackURL = callbackURL {
                self.handleIncomingURL(callbackURL)
            } else if let error = error {
                let ns = error as NSError
                if ns.code != ASWebAuthenticationSessionError.canceledLogin.rawValue {
                    self.loginError = "Login Google gagal: \(error.localizedDescription)"
                }
            }
        }
    }

    func handleIncomingURL(_ url: URL) {
        let scheme = url.scheme?.lowercased() ?? ""
        let host = url.host?.lowercased() ?? ""
        let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
        if scheme == GMConfig.callbackScheme {
            if host == "google" {
                let ticket = comps?.queryItems?.first(where: { $0.name == "ticket" })?.value
                let errorMsg = comps?.queryItems?.first(where: { $0.name == "error" })?.value
                onGoogleReturn(ticket: ticket, error: errorMsg)
            } else if host == "ref" {
                let code = comps?.queryItems?.first(where: { $0.name == "code" || $0.name == "c" })?.value
                onReferralLink(code)
            }
        } else if url.path.lowercased().hasSuffix("r.php") {
            let code = comps?.queryItems?.first(where: { $0.name == "c" || $0.name == "code" })?.value
            onReferralLink(code)
        }
    }

    func onGoogleReturn(ticket: String?, error: String?) {
        if let err = error, !err.isEmpty {
            loginError = err
            return
        }
        guard let ticket = ticket, !ticket.isEmpty else { return }
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        Task {
            await googleExchange(value: ticket, kind: "ticket", code: "")
            loginBusy = false
        }
    }

    func googleSubmit2fa(code: String) {
        guard let token = pendingGoogle, !loginBusy else { return }
        loginBusy = true
        loginError = nil
        Task {
            await googleExchange(value: token, kind: pendingGoogleKind, code: code)
            loginBusy = false
        }
    }

    private func googleExchange(value: String, kind: String, code: String) async {
        var body: [String: Any] = [
            kind: value,
            "device_name": deviceName()
        ]
        if !googleRef.isEmpty { body["ref"] = googleRef }
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { body["code"] = trimmed }
        let r = await api.call("google_login.php", body: body, auth: false)
        switch r {
        case .ok(let j):
            googleRef = ""
            finishLogin(j)
        case .maintenance(let s): screen = .maintenance(s)
        case .updateRequired(let s): screen = .update(s)
        case .error(let errCode, let msg):
            if errCode == "need_2fa" {
                need2fa = true
                pendingGoogle = value
                pendingGoogleKind = kind
            }
            loginError = msg
        case .unauthorized:
            loginError = "Gagal masuk."
        }
    }

    func register(name: String, email: String, password: String, ref: String) {
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        authInfo = nil
        Task {
            defer { loginBusy = false }
            let body: [String: Any] = [
                "name": name.trimmingCharacters(in: .whitespacesAndNewlines),
                "email": email.trimmingCharacters(in: .whitespacesAndNewlines),
                "password": password,
                "ref": ref.trimmingCharacters(in: .whitespacesAndNewlines),
                "device_name": deviceName()
            ]
            let r = await api.call("register.php", body: body, auth: false)
            if case .ok(let j) = r {
                if j.optBool("need_verify") {
                    authEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                    authMode = .verify
                    authInfo = j.optString("message")
                } else {
                    finishLogin(j)
                }
            } else {
                authFail(r)
            }
        }
    }

    func verifyRegister(code: String) {
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        authInfo = nil
        Task {
            defer { loginBusy = false }
            let body: [String: Any] = [
                "email": authEmail,
                "code": code.trimmingCharacters(in: .whitespacesAndNewlines),
                "device_name": deviceName()
            ]
            let r = await api.call("register_verify.php", body: body, auth: false)
            if case .ok(let j) = r { finishLogin(j) } else { authFail(r) }
        }
    }

    func resendRegisterCode() {
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        authInfo = nil
        Task {
            defer { loginBusy = false }
            let r = await api.call("register_verify.php", body: ["email": authEmail, "action": "resend"], auth: false)
            if case .ok(let j) = r { authInfo = j.optString("message") } else { authFail(r) }
        }
    }

    func forgotSend(email: String) {
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        authInfo = nil
        Task {
            defer { loginBusy = false }
            let clean = email.trimmingCharacters(in: .whitespacesAndNewlines)
            let r = await api.call("forgot.php", body: ["email": clean, "action": "send"], auth: false)
            if case .ok(let j) = r {
                authEmail = clean.lowercased()
                authMode = .forgotReset
                authInfo = j.optString("message")
            } else {
                authFail(r)
            }
        }
    }

    func forgotResend() {
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        authInfo = nil
        Task {
            defer { loginBusy = false }
            let r = await api.call("forgot.php", body: ["email": authEmail, "action": "send"], auth: false)
            if case .ok = r { authInfo = "Jika email terdaftar, kode baru sudah dikirim." } else { authFail(r) }
        }
    }

    func forgotReset(code: String, password: String, password2: String) {
        if password.count < 8 {
            loginError = "Password baru minimal 8 karakter."
            return
        }
        if password != password2 {
            loginError = "Konfirmasi password tidak sama."
            return
        }
        guard !loginBusy else { return }
        loginBusy = true
        loginError = nil
        authInfo = nil
        Task {
            defer { loginBusy = false }
            let body: [String: Any] = [
                "email": authEmail,
                "action": "reset",
                "code": code.trimmingCharacters(in: .whitespacesAndNewlines),
                "password": password
            ]
            let r = await api.call("forgot.php", body: body, auth: false)
            if case .ok = r {
                authMode = .login
                authInfo = "Password berhasil diubah. Silakan masuk."
            } else {
                authFail(r)
            }
        }
    }

    func logout() {
        Task {
            _ = await api.call("logout.php", body: [:])
            localLogout(nil)
        }
    }

    func onDevicePushToken(_ token: String) {
        store.pushToken = token
        if store.token != nil {
            Task { _ = await api.call("push_token.php", body: ["fcm_token": token]) }
        }
    }

    // MARK: Navigation

    func openFromPush(_ url: String) {
        guard case .main = screen else {
            pendingPushUrl = url
            return
        }
        let base = url.components(separatedBy: "?").first ?? url
        let noHash = base.components(separatedBy: "#").first ?? base
        let key = noHash.replacingOccurrences(of: ".php", with: "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        selectTab(0)
        switch key {
        case "history": selectTab(1)
        case "wallet": selectTab(3)
        case "misi": open(.misi)
        case "referral": open(.referral)
        case "chat": open(.memberChat)
        case "chat_staff": open(.staffChat)
        case "review": open(.staffReview)
        case "withdrawals": open(.staffWd)
        case "banding": open(.staffAppeals)
        case "users": open(.staffUsers)
        case "pengumuman": open(.staffAnn)
        case "audit": open(.staffAudit)
        case "audit_saldo", "penyimpanan", "keamanan", "kendali", "pengawasan", "laporan", "backup", "android", "maintenance", "settings":
            openPanel(key)
        default:
            if key != "dashboard" && !key.isEmpty { open(.notifs) }
        }
    }

    func selectTab(_ i: Int) {
        stack.removeAll()
        panelStack.removeAll()
        tab = i
        switch i {
        case 0, 4:
            refreshHome()
            if isStaff { sload("overview") }
        case 1:
            load("history")
        case 2:
            load("stor_info")
        case 3:
            load("wallet")
        default:
            break
        }
    }

    func open(_ r: AppRoute) {
        stack.append(r)
        switch r {
        case .notifs: loadNotifs()
        case .harga: load("harga")
        case .rules: load("rules")
        case .leaderboard: load("leaderboard")
        case .faq: load("faq")
        case .misi: load("misi")
        case .telegram: load("telegram")
        case .autoWd: load("autowd")
        case .verify: load("verify_status")
        case .referral: load("referral")
        case .storBulk: bulkReport = nil; load("stor_info")
        case .memberChat: memberChat.reset()
        case .staff: sload("overview")
        case .staffReview: sload("review", extra: "&status=pending")
        case .staffWd: sload("wd")
        case .staffChat: loadThreads()
        case .staffChatRoom: break
        case .staffAppeals: sload("appeals")
        case .staffUsers: sload("users")
        case .staffAnn: sload("ann")
        case .staffBlacklist: sload("blacklist")
        case .staffAudit: sload("audit")
        case .staffStats: sload("stats")
        case .panel: break
        }
    }

    func openChatRoom(_ threadId: Int) {
        staffThreadId = threadId
        staffChat.reset()
        stack.append(.staffChatRoom)
    }

    @discardableResult
    func back() -> Bool {
        if !stack.isEmpty {
            let gone = stack.removeLast()
            if gone == .panel && !panelStack.isEmpty {
                panelStack.removeLast()
            }
            return true
        }
        return false
    }

    // MARK: Data Loading

    func refreshHome() {
        Task {
            guard let ok = gate(await api.call("app.php?a=home")) else { return }
            data["home"] = ok
            unread = ok.optInt("unread")
            if isStaff && data["s_overview"] == nil {
                sload("overview")
            }
            let w = ok.optObj("welcome")
            if !store.welcomeDone {
                store.welcomeDone = true
                if w?.optBool("on", true) != false {
                    welcomeVisible = true
                }
            }
        }
    }

    func load(_ key: String, extra: String = "", ep: String = "app.php", storeKey: String? = nil) {
        let sk = storeKey ?? key
        extras[sk] = extra
        endpoints[sk] = ep
        actions[sk] = key
        Task {
            guard let ok = gate(await api.call("\(ep)?a=\(key)\(extra)")) else { return }
            data[sk] = ok
        }
    }

    func sload(_ key: String, extra: String = "") {
        load(key, extra: extra, ep: "staff.php", storeKey: "s_\(key)")
    }

    private func reload(_ storeKey: String) {
        if let ep = endpoints[storeKey] {
            load(actions[storeKey] ?? storeKey, extra: extras[storeKey] ?? "", ep: ep, storeKey: storeKey)
        } else {
            load(storeKey)
        }
    }

    func openMenu(_ key: String) {
        switch key {
        case "review": open(.staffReview)
        case "withdrawals": open(.staffWd)
        case "chat_admin": open(.staffChat)
        case "banding": open(.staffAppeals)
        case "users": open(.staffUsers)
        case "pengumuman": open(.staffAnn)
        case "stats": open(.staffStats)
        case "kelola_blacklist": open(.staffBlacklist)
        case "audit": open(.staffAudit)
        default: openPanel(key)
        }
    }

    func openPanel(_ key: String, query: String = "") {
        let r = PanelRef(key: key, query: query)
        panelStack.append(r)
        stack.append(.panel)
        loadPanel(r)
    }

    func loadPanel(_ r: PanelRef) {
        let st = panelStore(r)
        panelErr.removeValue(forKey: st)
        extras[st] = r.query
        endpoints[st] = "panel.php"
        actions[st] = r.key
        Task {
            let res = await api.call("panel.php?a=\(r.key)\(r.query)")
            switch res {
            case .ok(let j): data[st] = j
            case .error(_, let msg): panelErr[st] = msg
            default: _ = gate(res)
            }
        }
    }

    func panelNavigate(_ query: String) {
        guard let cur = panelStack.last else { return }
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "" : "&\(query)"
        let r = PanelRef(key: cur.key, query: q)
        panelStack[panelStack.count - 1] = r
        loadPanel(r)
    }

    func panelAct(_ r: PanelRef, doName: String, body: [String: Any]) {
        act("\(r.key)&do=\(doName)", body: body, refresh: [panelStore(r)], successTitle: "Berhasil", showDialog: true, ep: "panel.php")
    }

    func panelDownload(_ r: PanelRef, kind: String, params: [String: String]) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false }
            let q = params.map { "&\($0.key)=\(urlEncode($0.value))" }.joined()
            let res = await api.download("panel_dl.php?k=\(kind)\(q)")
            handleDlResult(res, refresh: r)
        }
    }

    func panelDecrypt(fileURL: URL, password: String) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false }
            let accessed = fileURL.startAccessingSecurityScopedResource()
            defer { if accessed { fileURL.stopAccessingSecurityScopedResource() } }
            guard let bytes = try? Data(contentsOf: fileURL) else {
                dialog = DialogInfo(title: "Tidak bisa diproses", message: "File tidak bisa dibaca.", ok: false)
                return
            }
            let res = await api.download("panel_dl.php?k=backup_decrypt", upload: (field: "gmb", fileName: "backup.gmb", data: bytes), fields: ["pw": password])
            handleDlResult(res, refresh: nil)
        }
    }

    private func handleDlResult(_ r: DlResult, refresh: PanelRef?) {
        switch r {
        case .file(let data, let name, _):
            let safe = name.replacingOccurrences(of: "[^A-Za-z0-9._-]", with: "_", options: .regularExpression)
            let tmpDir = FileManager.default.temporaryDirectory.appendingPathComponent("gm_dl", isDirectory: true)
            try? FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
            let outURL = tmpDir.appendingPathComponent(safe.isEmpty ? "unduhan.bin" : safe)
            do {
                try data.write(to: outURL)
                shareFileURL = outURL
                showToast("File siap: \(name)")
            } catch {
                dialog = DialogInfo(title: "Tidak bisa dibuka", message: "File tidak bisa disimpan: \(error.localizedDescription)", ok: false)
            }
            if let ref = refresh { reload(panelStore(ref)) }
        case .fail(let res):
            if case .error(_, let msg) = res {
                dialog = DialogInfo(title: "Unduhan gagal", message: msg, ok: false)
            } else {
                _ = gate(res)
            }
        }
    }

    func switchView(_ view: String) {
        act("switch_view", body: ["view": view], refresh: [], successTitle: "Tampilan diganti", showDialog: true, ep: "app.php") { [weak self] _ in
            guard let self = self else { return }
            self.stack.removeAll()
            self.panelStack.removeAll()
            self.data.removeValue(forKey: "s_overview")
            self.tab = 0
            self.refreshHome()
        }
    }

    func loadNotifs() {
        Task {
            _ = await fetchNotifsAndNotify()
        }
    }

    @discardableResult
    private func fetchNotifsAndNotify() async -> Bool {
        guard let ok = gate(await api.call("notifications.php")) else { return false }
        var list: [NotifItem] = []
        var urlsById: [Int64: String] = [:]
        for o in ok.objs("items") {
            let nid = o.optInt64("id")
            list.append(NotifItem(
                id: nid,
                title: o.optString("title"),
                body: o.str("body") ?? "",
                time: o.optString("created_at"),
                read: o.optInt("is_read") == 1
            ))
            if let u = o.str("url"), !u.isEmpty {
                urlsById[nid] = u
            }
        }
        notifs = list
        let unreadCount = ok.optInt("unread")
        unread = unreadCount
        updateAppBadge(unreadCount)

        let maxId = list.map(\.id).max() ?? 0
        let prevMax = store.lastNotifId
        var notified = false
        if prevMax <= 0 {
            if maxId > 0 { store.lastNotifId = maxId }
        } else if maxId > prevMax {
            let fresh = list.filter { $0.id > prevMax && !$0.read }.prefix(3)
            for item in fresh {
                fireLocalBanner(
                    id: item.id,
                    title: item.title.isEmpty ? "Glitch Mail" : item.title,
                    body: item.body,
                    url: urlsById[item.id] ?? "notifs"
                )
                notified = true
            }
            store.lastNotifId = maxId
        }
        return notified
    }

    private func fireLocalBanner(id: Int64, title: String, body: String, url: String) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            let st = settings.authorizationStatus
            guard st == .authorized || st == .provisional || st == .ephemeral else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            content.userInfo = ["url": url]
            let req = UNNotificationRequest(identifier: "gm_n_\(id)", content: content, trigger: nil)
            center.add(req, withCompletionHandler: nil)
        }
    }

    private func updateAppBadge(_ count: Int) {
        let safe = max(0, count)
        if #available(iOS 17.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(safe, withCompletionHandler: nil)
        } else {
            UIApplication.shared.applicationIconBadgeNumber = safe
        }
    }

    func markAllRead() {
        Task {
            _ = gate(await api.call("notifications.php", body: ["action": "read_all"]))
            _ = await fetchNotifsAndNotify()
        }
    }

    private func handleActResult(
        _ r: ApiResult,
        refresh: [String],
        successTitle: String,
        showDialog: Bool,
        onOk: (JObj) -> Void
    ) {
        switch r {
        case .ok(let j):
            if showDialog {
                dialog = DialogInfo(title: successTitle, message: j.optString("message"), ok: true)
            }
            for key in refresh { reload(key) }
            refreshHome()
            if isStaff { sload("overview") }
            onOk(j)
        case .error(_, let msg):
            dialog = DialogInfo(title: "Tidak bisa diproses", message: msg, ok: false)
        default:
            _ = gate(r)
        }
    }

    func act(
        _ action: String,
        body: [String: Any] = [:],
        refresh: [String] = [],
        successTitle: String = "Berhasil",
        showDialog: Bool = true,
        ep: String = "app.php",
        onOk: @escaping (JObj) -> Void = { _ in }
    ) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false }
            let r = await api.call("\(ep)?a=\(action)", body: body)
            handleActResult(r, refresh: refresh, successTitle: successTitle, showDialog: showDialog, onOk: onOk)
        }
    }

    func sact(
        _ action: String,
        body: [String: Any] = [:],
        refresh: [String] = [],
        successTitle: String = "Berhasil",
        onOk: @escaping (JObj) -> Void = { _ in }
    ) {
        act(action, body: body, refresh: refresh.map { "s_\($0)" }, successTitle: successTitle, showDialog: true, ep: "staff.php", onOk: onOk)
    }

    func upload(
        ep: String,
        action: String,
        fields: [String: String],
        fileField: String,
        imageData: Data,
        refresh: [String] = [],
        successTitle: String = "Berhasil",
        showDialog: Bool = true,
        onOk: @escaping (JObj) -> Void = { _ in }
    ) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false }
            let maxDim: CGFloat = (fileField == "avatar") ? 640 : 1600
            guard let jpeg = compressJpeg(from: imageData, maxDim: maxDim) else {
                dialog = DialogInfo(title: "Tidak bisa diproses", message: "Foto tidak bisa dibaca.", ok: false)
                return
            }
            let r = await api.multipart("\(ep)?a=\(action)", fields: fields, fileField: fileField, fileName: "foto.jpg", mime: "image/jpeg", data: jpeg)
            handleActResult(r, refresh: refresh, successTitle: successTitle, showDialog: showDialog, onOk: onOk)
        }
    }

    // MARK: Live Chat

    func chatPoll(staff: Bool, open: Bool = false) {
        let st = staff ? staffChat : memberChat
        let q = staff
            ? "chat.php?a=poll&as=staff&thread=\(staffThreadId)&after=\(st.lastId)"
            : "chat.php?a=poll&after=\(st.lastId)" + (open ? "&open=1" : "")
        Task {
            let r = await api.call(q)
            switch r {
            case .ok(let j): st.apply(j)
            case .error(let code, let msg):
                st.error = (code == "off") ? "Live chat sedang dimatikan." : msg
            default:
                _ = gate(r)
            }
        }
    }

    private func chatFields(staff: Bool, action: String) -> [String: String] {
        var f = ["a": action]
        if staff {
            f["as"] = "staff"
            f["thread"] = "\(staffThreadId)"
        }
        return f
    }

    private func chatResult(_ r: ApiResult, staff: Bool) {
        switch r {
        case .ok: chatPoll(staff: staff, open: true)
        case .error(_, let msg): dialog = DialogInfo(title: "Tidak bisa diproses", message: msg, ok: false)
        default: _ = gate(r)
        }
    }

    func chatSend(staff: Bool, text: String) {
        Task {
            var f = chatFields(staff: staff, action: "send")
            f["body"] = text
            let r = await api.form("chat.php", fields: f)
            chatResult(r, staff: staff)
        }
    }

    func chatImage(staff: Bool, imageData: Data) {
        Task {
            guard let jpeg = compressJpeg(from: imageData, maxDim: 1280) else {
                dialog = DialogInfo(title: "Tidak bisa diproses", message: "Foto tidak bisa dibaca.", ok: false)
                return
            }
            var f = chatFields(staff: staff, action: "upload")
            f["kind"] = "image"
            chatUploading = true
            defer { chatUploading = false }
            let r = await api.multipart("chat.php", fields: f, fileField: "file", fileName: "foto.jpg", mime: "image/jpeg", data: jpeg)
            chatResult(r, staff: staff)
        }
    }

    func chatVoice(staff: Bool, data: Data, durSec: Int) {
        Task {
            var f = chatFields(staff: staff, action: "upload")
            f["kind"] = "audio"
            f["dur"] = "\(max(1, durSec))"
            chatUploading = true
            defer { chatUploading = false }
            let r = await api.multipart("chat.php", fields: f, fileField: "file", fileName: "vn.m4a", mime: "audio/mp4", data: data)
            chatResult(r, staff: staff)
        }
    }

    func chatTyping(staff: Bool) {
        let now = ProcessInfo.processInfo.systemUptime
        if now - lastChatTypingAt < 3.0 { return }
        lastChatTypingAt = now
        Task {
            _ = await api.form("chat.php", fields: chatFields(staff: staff, action: "typing"))
        }
    }

    func chatAudioFile(msgId: Int64) async -> URL? {
        let fm = FileManager.default
        guard let cacheDir = fm.urls(for: .cachesDirectory, in: .userDomainMask).first else { return nil }
        let dir = cacheDir.appendingPathComponent("vn", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        let m4aURL = dir.appendingPathComponent("m\(msgId).m4a")
        if fm.fileExists(atPath: m4aURL.path),
           ((try? fm.attributesOfItem(atPath: m4aURL.path)[.size] as? NSNumber)?.intValue ?? 0) > 0 {
            return m4aURL
        }
        let r = await api.download("staff.php?a=chat_file&m=\(msgId)")
        if case .file(let data, let name, let mime) = r, !data.isEmpty {
            let lowName = name.lowercased()
            let lowMime = mime.lowercased()
            let ext: String
            if lowName.hasSuffix(".mp3") || lowMime.contains("mpeg") { ext = "mp3" }
            else if lowName.hasSuffix(".wav") || lowMime.contains("wav") { ext = "wav" }
            else if lowName.hasSuffix(".aac") || lowMime.contains("aac") { ext = "aac" }
            else if lowName.hasSuffix(".ogg") || lowMime.contains("ogg") { ext = "ogg" }
            else { ext = "m4a" }
            let target = (ext == "m4a") ? m4aURL : dir.appendingPathComponent("m\(msgId).\(ext)")
            do {
                try data.write(to: target, options: .atomic)
                return target
            } catch {
                return nil
            }
        }
        return nil
    }

    func chatEnd() {
        Task {
            let r = await api.form("chat.php", fields: chatFields(staff: false, action: "end"))
            chatResult(r, staff: false)
        }
    }

    func loadThreads() {
        load("threads", extra: "", ep: "chat.php", storeKey: "s_threads")
    }

    func staffClaim(id: Int, openAfter: Bool) {
        Task {
            let r = await api.form("chat.php", fields: ["a": "claim", "thread": "\(id)"])
            switch r {
            case .ok:
                loadThreads()
                sload("overview")
                if openAfter { openChatRoom(id) }
            case .error(_, let msg):
                dialog = DialogInfo(title: "Tidak bisa diproses", message: msg, ok: false)
            default:
                _ = gate(r)
            }
        }
    }

    func staffRoomAction(_ action: String) {
        Task {
            let r = await api.form("chat.php", fields: chatFields(staff: true, action: action))
            switch r {
            case .ok:
                back()
                loadThreads()
                sload("overview")
            case .error(_, let msg):
                dialog = DialogInfo(title: "Tidak bisa diproses", message: msg, ok: false)
            default:
                _ = gate(r)
            }
        }
    }
}

// MARK: - Luxury Animation System & Shared UI Components

struct GMPressableStyle: ButtonStyle {
    var scale: CGFloat = 0.93
    var haptic: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.spring(response: 0.24, dampingFraction: 0.54), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed && haptic {
                    Task { @MainActor in
                        GMHaptic.light()
                    }
                }
            }
    }
}

struct GMRiseModifier: ViewModifier {
    let index: Int
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 24)
            .scaleEffect(shown ? 1 : 0.94)
            .onAppear {
                guard !shown else { return }
                let delay = min(Double(max(0, index)) * 0.065, 0.52)
                withAnimation(.spring(response: 0.48, dampingFraction: 0.74).delay(delay)) {
                    shown = true
                }
            }
    }
}

struct GMShimmerModifier: ViewModifier {
    let dark: Bool
    @State private var phase: CGFloat = -1.0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    let w = max(geo.size.width, 120)
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(dark ? 0.09 : 0.55),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: w * 0.65)
                    .offset(x: phase * (w * 1.65))
                }
            )
            .clipped()
            .onAppear {
                withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                    phase = 1.2
                }
            }
    }
}

struct GMShineOnceModifier: ViewModifier {
    var delay: Double = 0.45
    var duration: Double = 1.05
    @State private var phase: CGFloat = -0.5

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    let w = max(geo.size.width, 80)
                    let h = max(geo.size.height, 40)
                    if phase > -0.49 && phase < 1.49 {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.clear, Color.white.opacity(0.32), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: w * 0.52, height: h * 1.8)
                            .rotationEffect(.degrees(18))
                            .offset(x: phase * w - w * 0.15, y: -h * 0.4)
                    }
                }
                .clipped()
                .allowsHitTesting(false)
            )
            .task {
                if delay > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                }
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: duration)) {
                    phase = 1.5
                }
            }
    }
}

struct GMRevealTitleModifier: ViewModifier {
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(x: shown ? 0 : -36)
            .onAppear {
                guard !shown else { return }
                withAnimation(.spring(response: 0.54, dampingFraction: 0.72)) {
                    shown = true
                }
            }
    }
}

struct GMCascadeModifier: ViewModifier {
    let index: Int
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 34)
            .scaleEffect(shown ? 1 : 0.56)
            .rotationEffect(.degrees(shown ? 0 : -8))
            .onAppear {
                guard !shown else { return }
                let delay = min(Double(max(0, index)) * 0.055, 0.44)
                withAnimation(.spring(response: 0.46, dampingFraction: 0.56).delay(delay)) {
                    shown = true
                }
            }
    }
}

struct GMAuroraSheenModifier: ViewModifier {
    let colorA: Color
    let colorB: Color
    @State private var startDate = Date()

    func body(content: Content) -> some View {
        content.background(
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
                let elapsed = tl.date.timeIntervalSince(startDate)
                let p1 = (elapsed.truncatingRemainder(dividingBy: 9.0)) / 9.0
                let p2 = (elapsed.truncatingRemainder(dividingBy: 6.5)) / 6.5
                let a1 = p1 * Double.pi * 2.0
                let a2 = -p2 * Double.pi * 2.0
                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height
                    let c1 = CGPoint(
                        x: w * CGFloat(0.28 + 0.34 * cos(a1)),
                        y: h * CGFloat(0.35 + 0.30 * sin(a1))
                    )
                    let r1 = max(w, h) * 0.70
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: c1.x - r1, y: c1.y - r1, width: r1 * 2, height: r1 * 2)),
                        with: .radialGradient(
                            Gradient(colors: [colorA, .clear]),
                            center: c1,
                            startRadius: 0,
                            endRadius: r1
                        )
                    )
                    let c2 = CGPoint(
                        x: w * CGFloat(0.72 + 0.30 * cos(a2)),
                        y: h * CGFloat(0.65 + 0.28 * sin(a2))
                    )
                    let r2 = max(w, h) * 0.62
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: c2.x - r2, y: c2.y - r2, width: r2 * 2, height: r2 * 2)),
                        with: .radialGradient(
                            Gradient(colors: [colorB, .clear]),
                            center: c2,
                            startRadius: 0,
                            endRadius: r2
                        )
                    )
                }
            }
            .allowsHitTesting(false)
            .onAppear { startDate = Date() }
        )
    }
}

struct GMLuxAmbientView: View {
    let dark: Bool
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { tl in
            let elapsed = tl.date.timeIntervalSince(startDate)
            let p1 = (elapsed.truncatingRemainder(dividingBy: 14.0)) / 14.0 * Double.pi * 2.0
            let p2 = (elapsed.truncatingRemainder(dividingBy: 19.0)) / 19.0 * Double.pi * 2.0
            let k = dark ? 0.22 : 0.16
            Canvas { ctx, size in
                let w = size.width
                let h = size.height
                let pBlue = CGPoint(x: w * CGFloat(0.18 + 0.12 * cos(p1)), y: h * CGFloat(0.14 + 0.08 * sin(p1)))
                let rBlue = w * 0.85
                ctx.fill(
                    Path(ellipseIn: CGRect(x: pBlue.x - rBlue, y: pBlue.y - rBlue, width: rBlue * 2, height: rBlue * 2)),
                    with: .radialGradient(Gradient(colors: [Color(hex: 0x3B8BFF).opacity(k), .clear]), center: pBlue, startRadius: 0, endRadius: rBlue)
                )
                let pVio = CGPoint(x: w * CGFloat(0.85 - 0.12 * sin(p2)), y: h * CGFloat(0.48 + 0.10 * cos(p2)))
                let rVio = w * 0.78
                ctx.fill(
                    Path(ellipseIn: CGRect(x: pVio.x - rVio, y: pVio.y - rVio, width: rVio * 2, height: rVio * 2)),
                    with: .radialGradient(Gradient(colors: [Color(hex: 0x9B5CF6).opacity(k * 0.85), .clear]), center: pVio, startRadius: 0, endRadius: rVio)
                )
                let pGold = CGPoint(x: w * CGFloat(0.35 + 0.15 * sin(p1)), y: h * 0.86)
                let rGold = w * 0.65
                ctx.fill(
                    Path(ellipseIn: CGRect(x: pGold.x - rGold, y: pGold.y - rGold, width: rGold * 2, height: rGold * 2)),
                    with: .radialGradient(Gradient(colors: [Color(hex: 0xE9B949).opacity(k * 0.55), .clear]), center: pGold, startRadius: 0, endRadius: rGold)
                )
            }
        }
        .allowsHitTesting(false)
        .onAppear { startDate = Date() }
    }
}

extension View {
    func gmRise(_ index: Int = 0) -> some View {
        modifier(GMRiseModifier(index: index))
    }

    func gmShimmer(dark: Bool) -> some View {
        modifier(GMShimmerModifier(dark: dark))
    }

    func gmShineOnce(delay: Double = 0.45, duration: Double = 1.05) -> some View {
        modifier(GMShineOnceModifier(delay: delay, duration: duration))
    }

    func gmRevealTitle() -> some View {
        modifier(GMRevealTitleModifier())
    }

    func gmCascade(_ index: Int = 0) -> some View {
        modifier(GMCascadeModifier(index: index))
    }

    func gmAuroraSheen(_ colorA: Color = Color.white.opacity(0.14), _ colorB: Color = Color(hex: 0xB794F6).opacity(0.22)) -> some View {
        modifier(GMAuroraSheenModifier(colorA: colorA, colorB: colorB))
    }

    func gmLuxAmbient(dark: Bool) -> some View {
        background(GMLuxAmbientView(dark: dark).ignoresSafeArea())
    }
}

private struct CountUpCurrencyBody: View, Animatable {
    var value: Double
    var prefix: String
    var masked: Bool
    var maskedText: String

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(masked ? maskedText : (prefix + formatRp(Int64(value.rounded()))))
            .monospacedDigit()
    }
}

struct AnimatedCurrencyText: View {
    let target: Int64
    var prefix: String = ""
    var masked: Bool = false
    var maskedText: String = "Rp ••••••"
    @State private var shown: Double = 0

    var body: some View {
        CountUpCurrencyBody(value: shown, prefix: prefix, masked: masked, maskedText: maskedText)
            .onAppear {
                withAnimation(.easeOut(duration: 0.95)) {
                    shown = Double(target)
                }
            }
            .onChange(of: target) { newVal in
                withAnimation(.easeOut(duration: 0.7)) {
                    shown = Double(newVal)
                }
            }
    }
}

private struct CountUpIntBody: View, Animatable {
    var value: Double

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text("\(Int64(value.rounded()))")
            .monospacedDigit()
    }
}

struct AnimatedIntText: View {
    let target: Int64
    @State private var shown: Double = 0

    var body: some View {
        CountUpIntBody(value: shown)
            .onAppear {
                withAnimation(.easeOut(duration: 0.9)) {
                    shown = Double(target)
                }
            }
            .onChange(of: target) { newVal in
                withAnimation(.easeOut(duration: 0.65)) {
                    shown = Double(newVal)
                }
            }
    }
}

struct GlassIconButton: View {
    let icon: String
    var size: CGFloat = 34
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.12))
                Circle()
                    .stroke(Color.white.opacity(0.28), lineWidth: 1)
                Image(systemName: icon)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(width: size, height: size)
        }
        .buttonStyle(GMPressableStyle(scale: 0.9, haptic: true))
    }
}

struct GCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 0) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GM.card(dark))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            GM.brand(dark).opacity(0.30),
                            GM.line(dark),
                            Lux.gold(dark).opacity(0.42)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: GM.brand(dark).opacity(dark ? 0.24 : 0.14), radius: 10, x: 0, y: 5)
    }
}

struct TileView: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let tile: GMTile
    var size: CGFloat = 46
    @State private var popped = false

    var body: some View {
        let radius = size * 0.32
        let top = tile.fg.blended(with: .white, fraction: 0.22)
        let bottom = tile.fg.blended(with: .black, fraction: 0.20)
        ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(LinearGradient(colors: [top, bottom], startPoint: .top, endPoint: .bottom))

            VStack(spacing: 0) {
                LinearGradient(
                    colors: [Color.white.opacity(0.38), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: size * 0.55)
                Spacer(minLength: 0)
            }
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.70), Color.white.opacity(0.06)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )

            Image(systemName: icon)
                .font(.system(size: size * 0.48, weight: .bold))
                .foregroundColor(Color.black.opacity(0.22))
                .offset(y: 1.5)

            Image(systemName: icon)
                .font(.system(size: size * 0.48, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .gmShineOnce(delay: 0.5, duration: 0.9)
        .shadow(color: tile.fg.opacity(0.55), radius: size * 0.20, x: 0, y: size * 0.12)
        .scaleEffect(popped ? 1.0 : 0.55)
        .onAppear {
            guard !popped else { return }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.45)) {
                popped = true
            }
        }
    }
}

struct GButton: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    var enabled: Bool = true
    var color: Color? = nil
    let action: () -> Void
    @State private var sweep: CGFloat = -0.6

    var body: some View {
        let dark = scheme == .dark
        let bg = color ?? GM.brand(dark)
        let busy = text.hasSuffix("...") || text.hasSuffix("\u{2026}")
        Button(action: action) {
            HStack(spacing: 10) {
                if busy {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.88)
                }
                Text(text)
                    .font(GMFontLoader.shared.font(15, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                Group {
                    if !enabled {
                        GM.line(dark)
                    } else if color == nil {
                        GM.grad
                    } else {
                        bg
                    }
                }
            )
            .overlay(
                GeometryReader { geo in
                    if enabled && !busy {
                        LinearGradient(
                            colors: [Color.clear, Color.white.opacity(0.32), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: max(60, geo.size.width * 0.36))
                        .offset(x: sweep * geo.size.width)
                    }
                }
                .allowsHitTesting(false)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: enabled ? bg.opacity(dark ? 0.36 : 0.26) : Color.clear, radius: 10, x: 0, y: 5)
        }
        .buttonStyle(GMPressableStyle(scale: 0.955, haptic: true))
        .disabled(!enabled)
        .animation(.easeInOut(duration: 0.18), value: enabled)
        .task(id: enabled && !busy) {
            guard enabled && !busy else {
                sweep = -0.7
                return
            }
            while !Task.isCancelled {
                sweep = -0.7
                withAnimation(.easeInOut(duration: 1.3)) {
                    sweep = 1.45
                }
                try? await Task.sleep(nanoseconds: 3_600_000_000)
            }
        }
    }
}

struct GhostButton: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    var color: Color? = nil
    var borderColor: Color? = nil
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            Text(text)
                .font(GMFontLoader.shared.font(15, weight: .bold))
                .foregroundColor(color ?? GM.ink(dark))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(GM.card(dark).opacity(dark ? 0.55 : 0.75))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(borderColor ?? GM.line(dark), lineWidth: 1)
                )
        }
        .buttonStyle(GMPressableStyle(scale: 0.97, haptic: true))
    }
}

struct GField: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var text: String
    let label: String
    var icon: String? = nil
    var keyboard: UIKeyboardType = .default
    var multiline: Bool = false
    var secure: Bool = false
    var showToggle: Bool = false
    @State private var revealed: Bool
    @FocusState private var focused: Bool

    init(
        text: Binding<String>,
        label: String,
        icon: String? = nil,
        keyboard: UIKeyboardType = .default,
        multiline: Bool = false,
        secure: Bool = false,
        showToggle: Bool = false,
        startRevealed: Bool = false
    ) {
        self._text = text
        self.label = label
        self.icon = icon
        self.keyboard = keyboard
        self.multiline = multiline
        self.secure = secure
        self.showToggle = showToggle
        self._revealed = State(initialValue: startRevealed)
    }

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(GMFontLoader.shared.font(12, weight: .semibold))
                .foregroundColor(focused ? GM.brand(dark) : GM.mute(dark))
                .animation(.easeInOut(duration: 0.18), value: focused)

            HStack(alignment: multiline ? .top : .center, spacing: 10) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(focused ? GM.brand(dark) : GM.mute(dark))
                        .padding(.top, multiline ? 4 : 0)
                        .animation(.easeInOut(duration: 0.18), value: focused)
                }
                if multiline {
                    TextEditor(text: $text)
                        .focused($focused)
                        .frame(minHeight: 110)
                        .scrollContentBackground(.hidden)
                        .font(.system(size: 14))
                        .foregroundColor(GM.ink(dark))
                } else if secure && !revealed {
                    SecureField(label, text: $text)
                        .focused($focused)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(size: 14))
                        .foregroundColor(GM.ink(dark))
                } else {
                    TextField(label, text: $text)
                        .focused($focused)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(keyboard == .emailAddress || keyboard == .URL ? .never : .sentences)
                        .autocorrectionDisabled(keyboard == .emailAddress || keyboard == .URL || secure)
                        .font(.system(size: 14))
                        .foregroundColor(GM.ink(dark))
                }
                if secure && showToggle {
                    Button(action: {
                        GMHaptic.selection()
                        revealed.toggle()
                    }) {
                        Image(systemName: revealed ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(GM.mute(dark))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, multiline ? 10 : 14)
            .background(GM.surfaceFallback.opacity(dark ? 0.25 : 0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(focused ? GM.brand(dark) : GM.line(dark), lineWidth: focused ? 1.5 : 1)
            )
            .shadow(color: focused ? GM.brand(dark).opacity(0.16) : Color.clear, radius: 8, x: 0, y: 2)
            .scaleEffect(focused ? 1.012 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: focused)
        }
    }
}

struct GDropdownView: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selection: String
    let options: [String]
    let label: String
    @State private var open = false

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 6) {
            Button(action: {
                guard !options.isEmpty else { return }
                GMHaptic.selection()
                withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                    open.toggle()
                }
            }) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .font(GMFontLoader.shared.font(11, weight: .semibold))
                            .foregroundColor(open ? GM.brand(dark) : GM.mute(dark))
                        Text(selection.isEmpty ? "Pilih..." : selection)
                            .font(GMFontLoader.shared.font(16, weight: .bold))
                            .foregroundColor(selection.isEmpty ? GM.mute(dark) : GM.ink(dark))
                            .lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(open ? GM.brand(dark) : GM.mute(dark))
                        .rotationEffect(.degrees(open ? 180 : 0))
                        .animation(.spring(response: 0.32, dampingFraction: 0.72), value: open)
                }
                .padding(.horizontal, 16)
                .frame(height: 60)
                .background(GM.surfaceFallback.opacity(dark ? 0.25 : 0.45))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(open ? GM.brand(dark) : GM.line(dark), lineWidth: open ? 1.8 : 1)
                )
            }
            .buttonStyle(GMPressableStyle(scale: 0.985, haptic: false))

            if open && !options.isEmpty {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(options, id: \.self) { opt in
                            let active = opt == selection
                            Button(action: {
                                GMHaptic.selection()
                                selection = opt
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                    open = false
                                }
                            }) {
                                HStack {
                                    Text(opt)
                                        .font(GMFontLoader.shared.font(14, weight: active ? .bold : .medium))
                                        .foregroundColor(active ? GM.brand(dark) : GM.ink(dark))
                                    Spacer()
                                    if active {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 16))
                                            .foregroundColor(GM.brand(dark))
                                    }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(active ? GM.brand(dark).opacity(dark ? 0.16 : 0.08) : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(GMPressableStyle(scale: 0.98, haptic: false))
                        }
                    }
                    .padding(6)
                }
                .frame(maxHeight: 240)
                .background(GM.card(dark))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(GM.line(dark), lineWidth: 1)
                )
                .shadow(color: GM.cardShadow(dark), radius: 14, x: 0, y: 6)
                .transition(.opacity.combined(with: .move(edge: .top)).combined(with: .scale(scale: 0.96, anchor: .top)))
            }
        }
    }
}

struct ChoiceChip: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            Text(text)
                .font(GMFontLoader.shared.font(13, weight: .semibold))
                .foregroundColor(selected ? .white : GM.ink2(dark))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(selected ? GM.brand(dark) : GM.card(dark))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(selected ? GM.brand(dark) : GM.line(dark), lineWidth: 1)
                )
                .shadow(color: selected ? GM.brand(dark).opacity(0.22) : Color.clear, radius: 6, x: 0, y: 3)
        }
        .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
        .animation(.easeInOut(duration: 0.2), value: selected)
    }
}

struct StatusPill: View {
    @Environment(\.colorScheme) private var scheme
    let status: String

    var body: some View {
        let dark = scheme == .dark
        let info = statusInfo(status, dark: dark)
        Text(info.0)
            .font(GMFontLoader.shared.font(11, weight: .bold))
            .foregroundColor(info.1.fg)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(info.1.bg)
            .clipShape(Capsule())
    }
}

struct SectionTitle: View {
    @Environment(\.colorScheme) private var scheme
    let text: String

    var body: some View {
        HStack(spacing: 9) {
            Capsule()
                .fill(Lux.goldVert)
                .frame(width: 4, height: 17)
            Text(text)
                .font(GMFontLoader.shared.font(16, weight: .heavy))
                .foregroundColor(GM.ink(scheme == .dark))
        }
    }
}

struct HeroView: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let title: String
    let sub: String
    let tile: GMTile

    var body: some View {
        let dark = scheme == .dark
        HStack(spacing: 14) {
            TileView(icon: icon, tile: tile, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(GMFontLoader.shared.font(22, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                if !sub.isEmpty {
                    Text(sub)
                        .font(GMFontLoader.shared.font(13))
                        .foregroundColor(GM.mute(dark))
                }
            }
            Spacer()
        }
    }
}

struct NoticeView: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    let tile: GMTile
    var icon: String = "info.circle.fill"

    var body: some View {
        let dark = scheme == .dark
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(tile.fg)
            Text(text)
                .font(GMFontLoader.shared.font(13))
                .foregroundColor(GM.ink2(dark))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tile.bg)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(tile.fg.opacity(dark ? 0.2 : 0.12), lineWidth: 1)
        )
    }
}

struct EmptyStateView: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let text: String

    var body: some View {
        let dark = scheme == .dark
        VStack(spacing: 10) {
            TileView(icon: icon, tile: GM.tileSlate(dark), size: 56)
            Text(text)
                .font(GMFontLoader.shared.font(13))
                .foregroundColor(GM.mute(dark))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }
}

struct AnimBar: View {
    @Environment(\.colorScheme) private var scheme
    let progress: Double
    var colors: [Color]? = nil
    @State private var animatedProgress: Double = 0

    var body: some View {
        let dark = scheme == .dark
        let clamped = min(1.0, max(0.0, progress))
        GeometryReader { geo in
            let w = max(0, geo.size.width * CGFloat(animatedProgress))
            ZStack(alignment: .leading) {
                Capsule().fill(GM.line(dark))
                Group {
                    if let colors = colors {
                        Capsule()
                            .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                    } else {
                        Capsule()
                            .fill(GM.grad)
                    }
                }
                .frame(width: w)
                .overlay(
                    Capsule()
                        .fill(Color.white.opacity(0.22))
                        .frame(height: 3)
                        .offset(y: -2)
                        .padding(.horizontal, 4)
                        .opacity(w > 12 ? 1 : 0)
                )
            }
        }
        .frame(height: 10)
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) {
                animatedProgress = clamped
            }
        }
        .onChange(of: clamped) { newVal in
            withAnimation(.easeOut(duration: 0.7)) {
                animatedProgress = newVal
            }
        }
    }
}

struct SkeletonBlock: View {
    @Environment(\.colorScheme) private var scheme
    var height: CGFloat = 90

    var body: some View {
        let dark = scheme == .dark
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(dark ? Color(hex: 0x18233C) : Color(hex: 0xE6ECF8))
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .gmShimmer(dark: dark)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct SkeletonList: View {
    var count: Int = 3
    var height: CGFloat = 84

    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<count, id: \.self) { i in
                SkeletonBlock(height: height)
                    .gmRise(i)
            }
        }
    }
}

final class ImageCache {
    static let shared = NSCache<NSString, UIImage>()
}

struct AuthAsyncImage: View {
    let urlString: String?
    let token: String?
    var fallbackText: String = "G"
    var contentMode: ContentMode = .fill
    @State private var image: UIImage? = nil
    @State private var loadedKey: String = ""

    var body: some View {
        Group {
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity)
            } else {
                Text(fallbackText)
                    .font(GMFontLoader.shared.font(16, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: image != nil)
        .task(id: urlString ?? "") {
            await loadImage()
        }
    }

    private func loadImage() async {
        guard let urlStr = urlString, !urlStr.isEmpty, let url = URL(string: urlStr) else {
            image = nil
            return
        }
        if loadedKey == urlStr && image != nil { return }
        if let cached = ImageCache.shared.object(forKey: urlStr as NSString) {
            image = cached
            loadedKey = urlStr
            return
        }
        var req = URLRequest(url: url)
        if let tok = token, !tok.isEmpty {
            req.setValue(tok, forHTTPHeaderField: "X-Auth-Token")
        }
        req.setValue(GMConfig.versionCode, forHTTPHeaderField: "X-App-Version")
        if let (data, _) = try? await URLSession.shared.data(for: req),
           let uiImg = UIImage(data: data) {
            ImageCache.shared.setObject(uiImg, forKey: urlStr as NSString)
            image = uiImg
            loadedKey = urlStr
        }
    }
}

struct AvatarView: View {
    let name: String
    let url: String?
    let token: String?
    var size: CGFloat = 44

    var body: some View {
        let initial = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1)).uppercased()
        ZStack {
            RoundedRectangle(cornerRadius: size / 3, style: .continuous)
                .fill(GM.grad)
            AuthAsyncImage(
                urlString: url,
                token: token,
                fallbackText: initial.isEmpty ? "G" : initial,
                contentMode: .fill
            )
            .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size / 3, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
    }
}

struct SegmentedView: View {
    @Environment(\.colorScheme) private var scheme
    let options: [String]
    @Binding var selected: Int
    @Namespace private var segNS

    var body: some View {
        let dark = scheme == .dark
        HStack(spacing: 4) {
            ForEach(Array(options.enumerated()), id: \.offset) { idx, title in
                Button(action: {
                    GMHaptic.selection()
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                        selected = idx
                    }
                }) {
                    ZStack {
                        if selected == idx {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(GM.card(dark))
                                .shadow(color: Color.black.opacity(dark ? 0.25 : 0.08), radius: 4, x: 0, y: 2)
                                .matchedGeometryEffect(id: "seg_pill", in: segNS)
                        }
                        Text(title)
                            .font(GMFontLoader.shared.font(13, weight: .bold))
                            .foregroundColor(selected == idx ? GM.brand(dark) : GM.mute(dark))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .contentShape(Rectangle())
                }
                .buttonStyle(GMPressableStyle(scale: 0.97, haptic: false))
            }
        }
        .padding(4)
        .background(dark ? Color(hex: 0x1A2642) : Color(hex: 0xE6EBF6))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct MenuGridView: View {
    @Environment(\.colorScheme) private var scheme
    let items: [MenuItem]
    var perRow: Int = 4

    var body: some View {
        let dark = scheme == .dark
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: perRow)
        LazyVGrid(columns: columns, spacing: 18) {
            ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                Button(action: item.action) {
                    VStack(spacing: 7) {
                        TileView(icon: item.icon, tile: item.tile, size: 56)
                        Text(item.label)
                            .font(GMFontLoader.shared.font(11.5, weight: .bold))
                            .foregroundColor(GM.ink2(dark))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(GMPressableStyle(scale: 0.92, haptic: true))
                .gmCascade(idx)
            }
        }
    }
}

struct SubScaffold<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let onBack: () -> Void
    let content: Content

    init(title: String, onBack: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.title = title
        self.onBack = onBack
        self.content = content()
    }

    var body: some View {
        let dark = scheme == .dark
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                            .frame(width: 38, height: 38)
                            .background(GM.bg(dark).opacity(0.75))
                            .clipShape(Circle())
                    }
                    .buttonStyle(GMPressableStyle(scale: 0.9, haptic: true))

                    Text(title)
                        .font(GMFontLoader.shared.font(18, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                        .lineLimit(1)
                        .gmRevealTitle()
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.clear,
                                GM.brand(dark).opacity(0.55),
                                Lux.gold(dark).opacity(0.75),
                                GM.tileViolet(dark).fg.opacity(0.55),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 2)
            }
            .background(GM.card(dark))

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    content
                }
                .padding(16)
            }
            .gmLuxAmbient(dark: dark)
        }
        .background(GM.bg(dark).ignoresSafeArea())
    }
}

private struct SuccessBurstView: View {
    let color: Color
    @State private var p: CGFloat = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(max(0, 1 - Double(p)) * 0.55), lineWidth: max(0.8, (1 - p) * 3.0))
                .frame(width: 36 + p * 84, height: 36 + p * 84)

            ForEach(0..<12, id: \.self) { i in
                let angle = Double(i) * (Double.pi / 6.0)
                let dist = 22.0 + Double(p) * 38.0
                Circle()
                    .fill(color.opacity(max(0, 1 - Double(p))))
                    .frame(width: max(2.5, 6.5 * (1 - p * 0.5)), height: max(2.5, 6.5 * (1 - p * 0.5)))
                    .offset(x: CGFloat(cos(angle) * dist), y: CGFloat(sin(angle) * dist))
            }
        }
        .frame(width: 124, height: 124)
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                p = 1
            }
        }
    }
}

struct ResultDialogView: View {
    @Environment(\.colorScheme) private var scheme
    let info: DialogInfo
    let onDismiss: () -> Void
    @State private var appeared = false
    @State private var iconScale: CGFloat = 0.0
    @State private var shakeOffset: CGFloat = 0

    var body: some View {
        let dark = scheme == .dark
        let tile = info.ok ? GM.tileGreen(dark) : GM.tileRose(dark)
        ZStack {
            Color.black.opacity(appeared ? 0.52 : 0.0)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 14) {
                ZStack {
                    if info.ok {
                        SuccessBurstView(color: GM.green(dark))
                    }
                    Circle()
                        .fill(tile.bg.opacity(0.45))
                        .frame(width: 92, height: 92)
                        .scaleEffect(iconScale)
                    Circle()
                        .fill(tile.bg)
                        .frame(width: 76, height: 76)
                        .scaleEffect(iconScale)
                    Image(systemName: info.ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(tile.fg)
                        .scaleEffect(iconScale)
                }
                .frame(width: 124, height: 124)
                .offset(x: shakeOffset)

                Text(info.title)
                    .font(GMFontLoader.shared.font(20, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                    .multilineTextAlignment(.center)
                    .gmRise(1)

                Text(info.message)
                    .font(GMFontLoader.shared.font(14))
                    .foregroundColor(GM.ink2(dark))
                    .multilineTextAlignment(.center)
                    .gmRise(2)

                GButton(text: "OK", color: info.ok ? GM.green(dark) : GM.brand(dark), action: onDismiss)
                    .padding(.top, 6)
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(GM.card(dark))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(GM.line(dark), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.28), radius: 28, x: 0, y: 14)
            .scaleEffect(appeared ? 1.0 : 0.88)
            .opacity(appeared ? 1.0 : 0.0)
            .padding(.horizontal, 24)
        }
        .onAppear {
            GMHaptic.notify(info.ok)
            withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                appeared = true
            }
            withAnimation(.spring(response: 0.48, dampingFraction: 0.42).delay(0.05)) {
                iconScale = 1.0
            }
            if !info.ok {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 220_000_000)
                    let steps: [CGFloat] = [12.0, -10.0, 8.0, -5.0, 0.0]
                    for step in steps {
                        withAnimation(.easeInOut(duration: 0.07)) {
                            shakeOffset = step
                        }
                        try? await Task.sleep(nanoseconds: 70_000_000)
                    }
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Root Screen

struct ContentView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @ObservedObject private var fontLoader = GMFontLoader.shared
    @State private var introDone: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let showSplash = vm.screen == .loading || !introDone

        ZStack {
            GM.bg(dark).ignoresSafeArea()

            Group {
                if showSplash {
                    LoadingScreen()
                        .transition(.opacity.combined(with: .scale(scale: 1.04)))
                } else {
                    switch vm.screen {
                    case .loading:
                        LoadingScreen()
                            .transition(.opacity)
                    case .offline(let message):
                        ZStack {
                            AuroraBackground()
                            InfoScreen(
                                icon: "icloud.slash.fill",
                                tile: GM.tileSlate(dark),
                                title: "Tidak ada koneksi",
                                message: message,
                                countdown: nil,
                                actionLabel: "Coba lagi",
                                onAction: {
                                    introDone = false
                                    vm.start()
                                }
                            )
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    case .maintenance(let state):
                        ZStack {
                            AuroraBackground()
                            MaintenanceScreen(state: state, onRetry: {
                                introDone = false
                                vm.start()
                            })
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    case .update(let state):
                        ZStack {
                            AuroraBackground()
                            UpdateScreen(state: state)
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    case .login:
                        ZStack {
                            AuroraBackground()
                            AuthScreen(vm: vm)
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    case .main:
                        MainFrame(vm: vm)
                            .transition(.opacity.combined(with: .scale(scale: 0.97)))
                    }
                }
            }
            .animation(.easeInOut(duration: 0.42), value: showSplash)
            .animation(.easeInOut(duration: 0.35), value: vm.screen)

            if let toast = vm.toastMessage {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(fontLoader.font(13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 11)
                        .background(Color.black.opacity(0.84))
                        .clipShape(Capsule())
                        .shadow(color: Color.black.opacity(0.22), radius: 12, x: 0, y: 6)
                        .padding(.bottom, 88)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .allowsHitTesting(false)
            }
        }
        .task(id: vm.screen == .loading) {
            if !introDone {
                try? await Task.sleep(nanoseconds: 1_700_000_000)
                if !Task.isCancelled {
                    introDone = true
                }
            }
        }
        .animation(.spring(response: 0.36, dampingFraction: 0.8), value: vm.toastMessage != nil)
        .sheet(isPresented: Binding(
            get: { vm.shareFileURL != nil },
            set: { if !$0 { vm.shareFileURL = nil } }
        )) {
            if let url = vm.shareFileURL {
                ShareSheet(items: [url])
            }
        }
    }
}

struct AuroraBackground: View {
    @Environment(\.colorScheme) private var scheme
    @State private var shiftA = false
    @State private var shiftB = false

    var body: some View {
        let dark = scheme == .dark
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                GM.bg(dark)
                Circle()
                    .fill(Color(hex: 0x60A5FA).opacity(dark ? 0.20 : 0.13))
                    .frame(width: w * 0.92, height: w * 0.92)
                    .blur(radius: 48)
                    .offset(x: shiftA ? -w * 0.24 : w * 0.18, y: shiftA ? -h * 0.34 : -h * 0.19)
                Circle()
                    .fill(Color(hex: 0xA78BFA).opacity(dark ? 0.18 : 0.12))
                    .frame(width: w * 0.80, height: w * 0.80)
                    .blur(radius: 46)
                    .offset(x: shiftB ? w * 0.28 : -w * 0.16, y: shiftB ? h * 0.26 : h * 0.35)
                Circle()
                    .fill(Color(hex: 0x38BDF8).opacity(dark ? 0.13 : 0.08))
                    .frame(width: w * 0.64, height: w * 0.64)
                    .blur(radius: 42)
                    .offset(x: shiftA ? w * 0.20 : -w * 0.08, y: shiftB ? -h * 0.04 : h * 0.08)
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(.easeInOut(duration: 11.0).repeatForever(autoreverses: true)) {
                shiftA = true
            }
            withAnimation(.easeInOut(duration: 14.0).repeatForever(autoreverses: true)) {
                shiftB = true
            }
        }
    }
}

struct FloatingLogoView: View {
    @Environment(\.colorScheme) private var scheme
    var size: CGFloat = 72
    @State private var levitate = false
    @State private var ringScale: CGFloat = 1.0
    @State private var ringAlpha: Double = 0.35
    @State private var wiggle: Double = -6

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.38, style: .continuous)
                .stroke(GM.brand(dark).opacity(ringAlpha), lineWidth: 2)
                .frame(width: size, height: size)
                .scaleEffect(ringScale)

            ZStack {
                RoundedRectangle(cornerRadius: size * 0.33, style: .continuous)
                    .fill(GM.grad)
                RoundedRectangle(cornerRadius: size * 0.33, style: .continuous)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                Image(systemName: "envelope.fill")
                    .font(.system(size: size * 0.44))
                    .foregroundColor(.white)
                    .rotationEffect(.degrees(wiggle))
            }
            .frame(width: size, height: size)
            .shadow(color: GM.heroGlow(dark), radius: levitate ? 20 : 12, x: 0, y: levitate ? 12 : 6)
            .offset(y: levitate ? -5 : 5)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                levitate = true
            }
            withAnimation(.linear(duration: 1.9).repeatForever(autoreverses: false)) {
                ringScale = 1.5
                ringAlpha = 0.0
            }
            withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) {
                wiggle = 6
            }
        }
    }
}

private struct LoadingBackdropView: View {
    let w: CGFloat
    let h: CGFloat
    let t: Double

    var body: some View {
        let drift = (sin(t * (Double.pi * 2.0 / 9.0)) + 1.0) * 0.5
        ZStack {
            RadialGradient(
                colors: [Color(hex: 0x2F3FB0), Color(hex: 0x161C66), Color(hex: 0x070A26)],
                center: .center,
                startRadius: 20,
                endRadius: max(w, h) * 0.78
            )
            .ignoresSafeArea()

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: 0x38BDF8).opacity(0.42), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 190
                    )
                )
                .frame(width: 380, height: 380)
                .offset(x: -w * 0.28 + CGFloat(drift) * 44, y: -h * 0.28 + CGFloat(drift) * 30)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: 0xA855F7).opacity(0.38), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 210
                    )
                )
                .frame(width: 420, height: 420)
                .offset(x: w * 0.26 - CGFloat(drift) * 44, y: h * 0.28 - CGFloat(drift) * 30)

            ForEach(0..<16, id: \.self) { i in
                let golden = Double(i) * 0.6180339
                let seed = golden - floor(golden)
                let pPhase = (t * (0.14 + seed * 0.12) + seed).truncatingRemainder(dividingBy: 1.0)
                let px = (seed - 0.5) * Double(w) * 0.92
                let py = (0.5 - pPhase) * Double(h) * 0.96
                let alpha = sin(pPhase * Double.pi) * 0.55
                let dotSize = CGFloat(3.0 + (seed * 4.0))
                Circle()
                    .fill(Color.white.opacity(max(0, alpha)))
                    .frame(width: dotSize, height: dotSize)
                    .offset(x: CGFloat(px), y: CGFloat(py))
            }
        }
    }
}

private struct LoadingOrbitalEmblemView: View {
    let t: Double
    let popped: Bool

    var body: some View {
        let corePulse = 0.85 + 0.30 * ((sin(t * (Double.pi * 2.0 / 1.8)) + 1.0) * 0.5)
        let rotOuter = (t / 7.0) * 360.0
        let rotInner = -(t / 5.2) * 360.0
        let bob = sin(t * (Double.pi * 2.0 / 2.2)) * 8.0
        let wiggle = sin(t * (Double.pi * 2.0 / 1.1)) * 7.0

        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: 0x6366F1).opacity(0.55), Color.clear],
                        center: .center,
                        startRadius: 8,
                        endRadius: 82
                    )
                )
                .frame(width: 164, height: 164)
                .scaleEffect(CGFloat(corePulse))

            ZStack {
                Circle()
                    .stroke(
                        Color(hex: 0x38BDF8).opacity(0.45),
                        style: StrokeStyle(lineWidth: 2, dash: [14, 12])
                    )
                    .frame(width: 190, height: 190)

                Circle()
                    .fill(Color(hex: 0x7DD3FC))
                    .frame(width: 8, height: 8)
                    .shadow(color: Color(hex: 0x38BDF8), radius: 6)
                    .offset(y: -95)
            }
            .rotationEffect(.degrees(rotOuter))

            ZStack {
                Circle()
                    .stroke(Color(hex: 0xA855F7).opacity(0.38), lineWidth: 1.5)
                    .frame(width: 144, height: 144)

                Circle()
                    .fill(Color(hex: 0xF0ABFC))
                    .frame(width: 6, height: 6)
                    .shadow(color: Color(hex: 0xA855F7), radius: 5)
                    .offset(y: 72)
            }
            .rotationEffect(.degrees(rotInner))

            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(GM.grad)
                    .frame(width: 98, height: 98)
                    .overlay(
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .stroke(Color.white.opacity(0.36), lineWidth: 1.4)
                    )
                Image(systemName: "envelope.fill")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundColor(.white)
                    .rotationEffect(.degrees(wiggle))
            }
            .shadow(color: Color(hex: 0x38BDF8).opacity(0.35), radius: 22, x: 0, y: 12)
            .scaleEffect(popped ? 1.0 : 0.45)
            .rotationEffect(.degrees(popped ? 0 : -18))
            .offset(y: popped ? CGFloat(bob) : 14)
        }
        .frame(width: 196, height: 196)
    }
}

private struct LoadingTitleView: View {
    let popped: Bool
    private let titleChars = Array("Glitch Mail")

    var body: some View {
        HStack(spacing: 1) {
            ForEach(Array(titleChars.enumerated()), id: \.offset) { idx, ch in
                if ch == " " {
                    Spacer().frame(width: 9)
                } else {
                    Text(String(ch))
                        .font(GMFontLoader.shared.font(30, weight: .heavy))
                        .foregroundColor(.white)
                        .opacity(popped ? 1 : 0)
                        .scaleEffect(popped ? 1.0 : 0.7)
                        .offset(y: popped ? 0 : 46)
                        .animation(
                            .spring(response: 0.44, dampingFraction: 0.68)
                                .delay(0.52 + Double(idx) * 0.055),
                            value: popped
                        )
                }
            }
        }
    }
}

struct LoadingScreen: View {
    @State private var popped = false
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation) { tl in
            let t = max(0, tl.date.timeIntervalSince(startDate))
            let dotCount = Int((t / 0.35).truncatingRemainder(dividingBy: 4.0))
            let barT = (t / 1.2).truncatingRemainder(dividingBy: 1.0)

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    LoadingBackdropView(w: w, h: h, t: t)

                    VStack(spacing: 22) {
                        LoadingOrbitalEmblemView(t: t, popped: popped)
                        LoadingTitleView(popped: popped)

                        VStack(spacing: 10) {
                            Text("Menyiapkan panel" + String(repeating: ".", count: dotCount))
                                .font(GMFontLoader.shared.font(13, weight: .semibold))
                                .foregroundColor(Color.white.opacity(0.78))
                                .monospacedDigit()

                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.white.opacity(0.16))
                                    .frame(width: 220, height: 5)
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: 0x38BDF8), Color(hex: 0xA855F7), Color(hex: 0xF59E0B)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: 84, height: 5)
                                    .offset(x: CGFloat(-84.0 + barT * 304.0))
                            }
                            .frame(width: 220, height: 5)
                            .clipped()
                            .clipShape(Capsule())
                        }
                        .opacity(popped ? 1 : 0)
                    }
                    .frame(width: w, height: h)
                }
            }
        }
        .onAppear {
            startDate = Date()
            withAnimation(.spring(response: 0.62, dampingFraction: 0.56)) {
                popped = true
            }
        }
    }
}

struct InfoScreen: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let tile: GMTile
    let title: String
    let message: String
    let countdown: String?
    let actionLabel: String?
    let onAction: () -> Void

    var body: some View {
        let dark = scheme == .dark
        VStack {
            Spacer()
            GCard {
                VStack(spacing: 12) {
                    TileView(icon: icon, tile: tile, size: 64)
                    Text(title)
                        .font(GMFontLoader.shared.font(20, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                        .multilineTextAlignment(.center)
                    Text(message)
                        .font(GMFontLoader.shared.font(14))
                        .foregroundColor(GM.ink2(dark))
                        .multilineTextAlignment(.center)
                    if let cd = countdown {
                        VStack(spacing: 2) {
                            Text("Perkiraan selesai")
                                .font(GMFontLoader.shared.font(12))
                                .foregroundColor(GM.mute(dark))
                            Text(cd)
                                .font(GMFontLoader.shared.font(28, weight: .heavy))
                                .monospacedDigit()
                                .foregroundColor(GM.brand(dark))
                        }
                        .padding(.top, 4)
                    }
                    if let label = actionLabel {
                        GButton(text: label, action: onAction)
                            .padding(.top, 8)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .gmRise(0)
            .padding(24)
            Spacer()
        }
    }
}

private struct CdBoxView: View {
    let value: Int64
    let label: String
    var done: Bool = false

    var body: some View {
        VStack(spacing: 3) {
            Text(String(format: "%02d", value))
                .font(GMFontLoader.shared.font(24, weight: .heavy))
                .monospacedDigit()
                .foregroundColor(done ? Color(hex: 0x86EFAC) : .white)
                .id(value)
                .transition(.asymmetric(
                    insertion: .move(edge: .top).combined(with: .opacity),
                    removal: .move(edge: .bottom).combined(with: .opacity)
                ))
                .animation(.easeOut(duration: 0.22), value: value)
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .tracking(1.2)
                .foregroundColor(Color.white.opacity(0.68))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        .background(Color.white.opacity(0.11))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.22), lineWidth: 1)
        )
    }
}

struct MaintPanelView: View {
    let title: String
    let message: String
    let untilTs: Int64?
    let nowTs: Int64
    var countdown: Bool = true
    var tag: String = "SEDANG MAINTENANCE"
    var onDone: (() -> Void)? = nil

    @State private var baseUptime = ProcessInfo.processInfo.systemUptime
    @State private var rem: Int64? = nil
    @State private var doneFired = false
    @State private var startDate = Date()

    var body: some View {
        let u = untilTs
        let estStr = (u ?? 0) > 0 ? tglWib(u!) : nil
        let showCd = countdown && rem != nil && (u ?? 0) > 0

        ZStack {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
                let elapsed = tl.date.timeIntervalSince(startDate)
                let sweepDeg = (elapsed.truncatingRemainder(dividingBy: 11.0) / 11.0) * 360.0
                let pulseT = 0.55 + 0.45 * abs(sin(elapsed * Double.pi / 2.0))
                let stripeP = elapsed.truncatingRemainder(dividingBy: 1.4) / 1.4
                let sparkT = elapsed.truncatingRemainder(dividingBy: 3.4) / 3.4

                Canvas { ctx, size in
                    let w = size.width
                    let h = size.height
                    let cx = w * 0.5
                    let cy = h * 0.36
                    let r = max(w, h) * 0.72

                    ctx.drawLayer { layer in
                        layer.translateBy(x: cx, y: cy)
                        layer.rotate(by: .degrees(sweepDeg))
                        let radA = -0.35
                        let radB = 0.35
                        var cone = Path()
                        cone.move(to: .zero)
                        cone.addLine(to: CGPoint(x: CGFloat(cos(radA)) * r, y: CGFloat(sin(radA)) * r))
                        cone.addLine(to: CGPoint(x: CGFloat(cos(radB)) * r, y: CGFloat(sin(radB)) * r))
                        cone.closeSubpath()
                        layer.fill(
                            cone,
                            with: .radialGradient(
                                Gradient(colors: [Color(hex: 0xFDE68A).opacity(0.11), .clear]),
                                center: .zero,
                                startRadius: 0,
                                endRadius: r
                            )
                        )
                    }

                    let topGlowC = CGPoint(x: cx, y: h * 0.28)
                    let topGlowR = w * 0.42
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: topGlowC.x - topGlowR, y: topGlowC.y - topGlowR, width: topGlowR * 2, height: topGlowR * 2)),
                        with: .radialGradient(
                            Gradient(colors: [Color(hex: 0x60A5FA).opacity(0.24 * pulseT), .clear]),
                            center: topGlowC,
                            startRadius: 0,
                            endRadius: topGlowR
                        )
                    )

                    for i in 0..<6 {
                        let p = (sparkT + Double(i) / 6.0).truncatingRemainder(dividingBy: 1.0)
                        let sx = w * CGFloat(0.14 + Double(i) * 0.14)
                        let sy = h * CGFloat(0.85 - p * 0.72)
                        let sa = sin(p * Double.pi) * 0.55
                        let sr = CGFloat(3.0 + Double(i % 3) * 1.5)
                        let c = (i % 2 == 0) ? Color(hex: 0xFDE68A).opacity(sa) : Color(hex: 0xFBBF24).opacity(sa * 0.8)
                        ctx.fill(Path(ellipseIn: CGRect(x: sx - sr, y: sy - sr, width: sr * 2, height: sr * 2)), with: .color(c))
                    }

                    let barY = h - 7.0
                    let barRect = CGRect(x: 24, y: barY, width: max(0, w - 48), height: 5)
                    if barRect.width > 0 {
                        let shift = CGFloat(stripeP * 24.0)
                        ctx.drawLayer { barLayer in
                            barLayer.clip(to: Path(roundedRect: barRect, cornerRadius: 3))
                            var x: CGFloat = -24.0 + shift
                            while x < w + 24.0 {
                                var p = Path()
                                p.move(to: CGPoint(x: x, y: barY + 5))
                                p.addLine(to: CGPoint(x: x + 10, y: barY + 5))
                                p.addLine(to: CGPoint(x: x + 16, y: barY))
                                p.addLine(to: CGPoint(x: x + 6, y: barY))
                                p.closeSubpath()
                                barLayer.fill(p, with: .color(Color(hex: 0xFBBF24).opacity(0.85)))
                                x += 24.0
                            }
                        }
                    }
                }
            }
            .allowsHitTesting(false)

            VStack(spacing: 14) {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
                    let elapsed = tl.date.timeIntervalSince(startDate)
                    let g1 = (elapsed.truncatingRemainder(dividingBy: 9.0) / 9.0) * 360.0
                    let g2 = -(elapsed.truncatingRemainder(dividingBy: 6.0) / 6.0) * 360.0
                    let g3 = (elapsed.truncatingRemainder(dividingBy: 5.0) / 5.0) * 360.0
                    let wobbleS = 0.5 - 0.5 * cos(elapsed * Double.pi / 1.1)
                    let wrenchDeg = -18.0 + 32.0 * wobbleS
                    let wrenchY = -6.0 * wobbleS
                    let dotCycle = 0.5 - 0.5 * cos(elapsed * Double.pi / 0.8)

                    VStack(spacing: 12) {
                        ZStack {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 74, weight: .bold))
                                .foregroundColor(Color.white.opacity(0.26))
                                .rotationEffect(.degrees(g1))

                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 42, weight: .bold))
                                .foregroundColor(Color(hex: 0x93C5FD).opacity(0.28))
                                .rotationEffect(.degrees(g2))
                                .offset(x: 42, y: -22)

                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(Color(hex: 0xC4B5FD).opacity(0.32))
                                .rotationEffect(.degrees(g3))
                                .offset(x: -44, y: 20)

                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: 0xF59E0B), Color(hex: 0xD97706)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 52, height: 52)
                                .overlay(
                                    Image(systemName: "wrench.and.screwdriver.fill")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                )
                                .rotationEffect(.degrees(wrenchDeg))
                                .offset(y: CGFloat(wrenchY))
                                .shadow(color: Color(hex: 0xF59E0B).opacity(0.45), radius: 10, x: 0, y: 4)
                        }
                        .frame(width: 140, height: 104)

                        HStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: 0xFDE68A).opacity(max(0, 0.55 - dotCycle * 0.55)))
                                    .frame(width: CGFloat(8.0 + dotCycle * 10.0), height: CGFloat(8.0 + dotCycle * 10.0))
                                Circle()
                                    .fill(Color(hex: 0xFBBF24))
                                    .frame(width: 8, height: 8)
                            }
                            .frame(width: 18, height: 18)

                            Text(tag)
                                .font(.system(size: 11, weight: .heavy))
                                .tracking(1.6)
                                .foregroundColor(Color(hex: 0xFDE68A))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.12))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.22), lineWidth: 1))
                    }
                }

                Text(title.isEmpty ? "Sedang Maintenance" : title)
                    .font(GMFontLoader.shared.font(22, weight: .heavy))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                richText(
                    message.isEmpty ? "Sistem sedang dalam peningkatan. Mohon tunggu sebentar." : message,
                    boldColor: Color(hex: 0xFDE68A),
                    baseColor: Color.white.opacity(0.92)
                )
                .font(GMFontLoader.shared.font(14))
                .lineSpacing(4)
                .multilineTextAlignment(.center)

                if showCd, let remVal = rem {
                    if remVal > 0 {
                        let d = remVal / 86400
                        let h = (remVal % 86400) / 3600
                        let m = (remVal % 3600) / 60
                        let s = remVal % 60
                        HStack(spacing: 8) {
                            if d > 0 { CdBoxView(value: d, label: "HARI") }
                            CdBoxView(value: h, label: "JAM")
                            CdBoxView(value: m, label: "MENIT")
                            CdBoxView(value: s, label: "DETIK")
                        }
                        .padding(.top, 4)
                    } else {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: 0x86EFAC))
                            Text("Waktu habis · memeriksa server…")
                                .font(GMFontLoader.shared.font(13, weight: .bold))
                                .foregroundColor(Color(hex: 0x86EFAC))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.10))
                        .clipShape(Capsule())
                    }
                }

                if let estStr = estStr {
                    HStack(spacing: 6) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 13))
                            .foregroundColor(Color.white.opacity(0.76))
                        Text("Perkiraan selesai: \(estStr) WIB")
                            .font(GMFontLoader.shared.font(12, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.84))
                    }
                    .padding(.top, 2)
                } else {
                    TimelineView(.animation(minimumInterval: 1.0 / 15.0)) { tl in
                        let t = tl.date.timeIntervalSince(startDate)
                        let step = Int(t / 0.3) % 3
                        HStack(spacing: 6) {
                            ForEach(0..<3, id: \.self) { i in
                                let up = (i == step)
                                Circle()
                                    .fill(Color.white.opacity(up ? 0.92 : 0.35))
                                    .frame(width: 6, height: 6)
                                    .offset(y: up ? -4 : 0)
                            }
                            Text("Estimasi selesai belum ditentukan")
                                .font(GMFontLoader.shared.font(12, weight: .medium))
                                .foregroundColor(Color.white.opacity(0.75))
                        }
                    }
                }
            }
            .padding(24)
            .padding(.bottom, 6)
        }
        .background(
            LinearGradient(
                colors: [Color(hex: 0x0B1F55), Color(hex: 0x1637A8), Color(hex: 0x4236C9)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color(hex: 0xF6D06F).opacity(0.85), Color.white.opacity(0.10), Color(hex: 0xF6D06F).opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: Color(hex: 0x1E40AF).opacity(0.42), radius: 22, x: 0, y: 12)
        .task(id: "\(untilTs ?? -1)_\(nowTs)_\(countdown)") {
            baseUptime = ProcessInfo.processInfo.systemUptime
            doneFired = false
            startDate = Date()
            guard let u = untilTs, u > 0 else {
                rem = nil
                return
            }
            let baseNow = nowTs > 0 ? nowTs : Int64(Date().timeIntervalSince1970)
            while !Task.isCancelled {
                let elapsed = Int64(ProcessInfo.processInfo.systemUptime - baseUptime)
                let cur = max(0, u - (baseNow + elapsed))
                rem = cur
                if cur == 0 {
                    if !doneFired {
                        doneFired = true
                        try? await Task.sleep(nanoseconds: 1_500_000_000)
                        if !Task.isCancelled {
                            onDone?()
                        }
                    }
                    break
                }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }
}

struct MaintPanelJsonView: View {
    let j: JObj
    var onDone: (() -> Void)? = nil

    var body: some View {
        let uRaw = j.optInt64("until_ts")
        let u: Int64? = (j.isNull("until_ts") || uRaw <= 0) ? nil : uRaw
        MaintPanelView(
            title: j.optString("title", "Sedang Maintenance"),
            message: j.optString("message"),
            untilTs: u,
            nowTs: j.optInt64("now_ts", Int64(Date().timeIntervalSince1970)),
            countdown: j.optBool("countdown", true),
            tag: j.optString("tag", "SEDANG MAINTENANCE"),
            onDone: onDone
        )
    }
}

struct MaintenanceScreen: View {
    let state: ServerState
    let onRetry: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x060D21), Color(hex: 0x0C1838)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    Spacer(minLength: 32)
                    MaintPanelView(
                        title: state.title.isEmpty ? "Aplikasi Sedang Maintenance" : state.title,
                        message: state.message,
                        untilTs: state.untilTs,
                        nowTs: state.nowTs,
                        countdown: state.countdown,
                        tag: "APLIKASI MAINTENANCE",
                        onDone: onRetry
                    )
                    .gmRise(0)

                    GButton(text: "Cek Lagi", action: onRetry)
                        .gmRise(1)

                    Text("Aplikasi akan terbuka otomatis begitu maintenance selesai.")
                        .font(GMFontLoader.shared.font(12))
                        .foregroundColor(Color.white.opacity(0.60))
                        .multilineTextAlignment(.center)
                        .gmRise(2)
                }
                .padding(24)
            }
        }
    }
}

struct UpdateScreen: View {
    @Environment(\.colorScheme) private var scheme
    let state: ServerState

    var body: some View {
        let dark = scheme == .dark
        InfoScreen(
            icon: "arrow.down.app.fill",
            tile: GM.tileBlue(dark),
            title: "Pembaruan diperlukan",
            message: state.updateMsg.isEmpty ? "Versi baru aplikasi tersedia. Perbarui untuk melanjutkan." : state.updateMsg,
            countdown: nil,
            actionLabel: state.updateUrl.isEmpty ? nil : "Perbarui sekarang",
            onAction: {
                if let url = URL(string: state.updateUrl) {
                    UIApplication.shared.open(url)
                }
            }
        )
    }
}


// MARK: - Auth Screens

struct AuthScreen: View {
    @ObservedObject var vm: AppViewModel

    var body: some View {
        Group {
            switch vm.authMode {
            case .login:
                LoginScreen(vm: vm)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            case .register:
                RegisterScreen(vm: vm)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            case .verify:
                VerifyAuthScreen(vm: vm)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            case .forgotEmail:
                ForgotEmailScreen(vm: vm)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            case .forgotReset:
                ForgotResetScreen(vm: vm)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            }
        }
        .animation(.spring(response: 0.36, dampingFraction: 0.85), value: vm.authMode)
    }
}

struct AuthShell<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let lead: String
    let content: Content

    init(title: String, lead: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.lead = lead
        self.content = content()
    }

    var body: some View {
        let dark = scheme == .dark
        ScrollView {
            VStack(spacing: 14) {
                Spacer(minLength: 24)
                FloatingLogoView(size: 72)
                    .gmRise(0)

                VStack(spacing: 4) {
                    Text(title)
                        .font(GMFontLoader.shared.font(22, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                        .multilineTextAlignment(.center)
                    Text(lead)
                        .font(GMFontLoader.shared.font(14))
                        .foregroundColor(GM.mute(dark))
                        .multilineTextAlignment(.center)
                }
                .gmRise(1)

                GCard {
                    VStack(alignment: .leading, spacing: 12) {
                        content
                    }
                }
                .gmRise(2)
                .padding(.top, 8)
            }
            .padding(24)
        }
    }
}

struct AuthMessagesView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var shakeX: CGFloat = 0

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 8) {
            if let info = vm.authInfo, !info.isEmpty {
                NoticeView(text: info, tile: GM.tileGreen(dark))
            }
            if let err = vm.loginError, !err.isEmpty {
                Text(err)
                    .font(GMFontLoader.shared.font(13, weight: .medium))
                    .foregroundColor(GM.rose(dark))
                    .offset(x: shakeX)
                    .onAppear { triggerShake() }
                    .onChange(of: err) { _ in triggerShake() }
            }
        }
    }

    private func triggerShake() {
        Task { @MainActor in
            let steps: [CGFloat] = [10.0, -9.0, 7.0, -4.0, 0.0]
            for step in steps {
                withAnimation(.easeInOut(duration: 0.06)) {
                    shakeX = step
                }
                try? await Task.sleep(nanoseconds: 60_000_000)
            }
        }
    }
}

struct GoogleAuthButton: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let label: String
    var ref: String = ""

    var body: some View {
        let dark = scheme == .dark
        if vm.googleClientId != nil {
            VStack(spacing: 12) {
                HStack {
                    Rectangle().fill(GM.line(dark)).frame(height: 1)
                    Text("atau")
                        .font(GMFontLoader.shared.font(12))
                        .foregroundColor(GM.mute(dark))
                        .padding(.horizontal, 6)
                    Rectangle().fill(GM.line(dark)).frame(height: 1)
                }
                Button(action: { vm.loginWithGoogle(ref: ref) }) {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle().fill(GM.card(dark))
                            Text("G")
                                .font(.system(size: 16, weight: .heavy))
                                .foregroundColor(Color(hex: 0x4285F4))
                        }
                        .frame(width: 24, height: 24)
                        Text(label)
                            .font(GMFontLoader.shared.font(15, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(GM.card(dark).opacity(dark ? 0.6 : 0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(GM.line(dark), lineWidth: 1)
                    )
                }
                .buttonStyle(GMPressableStyle(scale: 0.965, haptic: true))
                .disabled(vm.loginBusy)
            }
        }
    }
}

struct LoginScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var email: String = ""
    @State private var pass: String = ""
    @State private var code: String = ""

    var body: some View {
        let dark = scheme == .dark
        let googleStep = vm.pendingGoogle != nil
        let canGo = googleStep
            ? code.count == 6
            : !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !pass.isEmpty

        ScrollView {
            VStack(spacing: 14) {
                Spacer(minLength: 24)
                FloatingLogoView(size: 72)
                    .gmRise(0)

                VStack(spacing: 4) {
                    Text("Selamat datang kembali")
                        .font(GMFontLoader.shared.font(22, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                    Text("Masuk ke panel untuk melanjutkan.")
                        .font(GMFontLoader.shared.font(14))
                        .foregroundColor(GM.mute(dark))
                }
                .gmRise(1)

                GCard {
                    VStack(alignment: .leading, spacing: 12) {
                        if googleStep {
                            NoticeView(
                                text: "Akun staf ini memakai verifikasi 2 langkah. Masukkan kode 6 digit dari aplikasi authenticator.",
                                tile: GM.tileBlue(dark)
                            )
                        } else {
                            GField(text: $email, label: "Email panel", icon: "envelope.fill", keyboard: .emailAddress)
                            GField(text: $pass, label: "Password panel", icon: "lock.fill", secure: true, showToggle: true)
                            HStack {
                                Spacer()
                                Button("Lupa password?") { vm.setAuthMode(.forgotEmail) }
                                    .font(GMFontLoader.shared.font(13, weight: .semibold))
                                    .foregroundColor(GM.brand(dark))
                            }
                        }

                        if vm.need2fa {
                            GField(
                                text: Binding(
                                    get: { code },
                                    set: { code = String($0.filter(\.isNumber).prefix(6)) }
                                ),
                                label: "Kode 2FA (6 digit)",
                                keyboard: .numberPad
                            )
                        }

                        AuthMessagesView(vm: vm)

                        GButton(
                            text: vm.loginBusy ? "Memproses..." : "Masuk",
                            enabled: !vm.loginBusy && canGo
                        ) {
                            if googleStep {
                                vm.googleSubmit2fa(code: code)
                            } else {
                                vm.login(email: email, password: pass, code: code)
                            }
                        }
                        .padding(.top, 4)

                        if !googleStep {
                            GoogleAuthButton(vm: vm, label: "Masuk dengan Google")
                        }
                    }
                }
                .gmRise(2)
                .padding(.top, 8)

                Button("Belum punya akun? Daftar") {
                    vm.setAuthMode(.register)
                }
                .font(GMFontLoader.shared.font(14, weight: .semibold))
                .foregroundColor(GM.brand(dark))
                .padding(.top, 4)
                .gmRise(3)
            }
            .padding(24)
        }
    }
}

struct RegisterScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var pass: String = ""
    @State private var ref: String = ""

    var body: some View {
        let dark = scheme == .dark
        let ok = !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && pass.count >= 8

        AuthShell(title: "Buat akun panel", lead: "Daftar gratis dan mulai setor dalam hitungan menit.") {
            GField(text: $name, label: "Nama", icon: "person.fill")
            GField(text: $email, label: "Email panel", icon: "envelope.fill", keyboard: .emailAddress)
            GField(text: $pass, label: "Password panel (min. 8 karakter)", icon: "lock.fill", secure: true, showToggle: true)
            GField(
                text: Binding(
                    get: { ref },
                    set: { ref = String($0.filter { $0.isLetter || $0.isNumber }.prefix(12)) }
                ),
                label: "Kode referral (opsional)",
                icon: "gift.fill"
            )
            if let pr = vm.pendingRef, !pr.isEmpty, pr == ref {
                Text("Kode dari link undangan sudah terisi otomatis.")
                    .font(GMFontLoader.shared.font(12))
                    .foregroundColor(GM.brand(dark))
            }
            AuthMessagesView(vm: vm)
            GButton(text: vm.loginBusy ? "Memproses..." : "Daftar", enabled: !vm.loginBusy && ok) {
                vm.register(name: name, email: email, password: pass, ref: ref)
            }
            GoogleAuthButton(vm: vm, label: "Daftar dengan Google", ref: ref)
            Button("Sudah punya akun? Masuk") {
                vm.setAuthMode(.login)
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(GM.brand(dark))
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
        .onAppear {
            if ref.isEmpty, let pr = vm.pendingRef, !pr.isEmpty {
                ref = pr
            }
        }
        .onChange(of: vm.pendingRef) { newVal in
            if let pr = newVal, !pr.isEmpty, ref != pr {
                ref = pr
            }
        }
    }
}

struct VerifyAuthScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var code: String = ""
    @State private var cooldown: Int = 60

    var body: some View {
        let dark = scheme == .dark
        AuthShell(title: "Verifikasi email", lead: "Kami mengirim kode 6 digit ke \(vm.authEmail). Cek juga folder spam.") {
            GField(
                text: Binding(
                    get: { code },
                    set: { code = String($0.filter(\.isNumber).prefix(6)) }
                ),
                label: "Kode verifikasi (6 digit)",
                keyboard: .numberPad
            )
            AuthMessagesView(vm: vm)
            GButton(text: vm.loginBusy ? "Memproses..." : "Verifikasi & Buat Akun", enabled: !vm.loginBusy && code.count == 6) {
                vm.verifyRegister(code: code)
            }
            Button(cooldown > 0 ? "Kirim ulang kode (\(cooldown) dtk)" : "Kirim ulang kode") {
                vm.resendRegisterCode()
                cooldown = 60
            }
            .disabled(vm.loginBusy || cooldown > 0)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(GM.brand(dark))
            .frame(maxWidth: .infinity)

            Button("Ganti email / daftar ulang") {
                vm.setAuthMode(.register)
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(GM.mute(dark))
            .frame(maxWidth: .infinity)
        }
        .task(id: vm.authEmail) {
            cooldown = 60
            while !Task.isCancelled && cooldown > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if cooldown > 0 { cooldown -= 1 }
            }
        }
    }
}

struct ForgotEmailScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var email: String = ""

    var body: some View {
        let dark = scheme == .dark
        AuthShell(title: "Lupa password", lead: "Masukkan email akunmu. Kami kirim kode untuk membuat password baru.") {
            GField(text: $email, label: "Email panel", icon: "envelope.fill", keyboard: .emailAddress)
            AuthMessagesView(vm: vm)
            GButton(
                text: vm.loginBusy ? "Memproses..." : "Kirim kode",
                enabled: !vm.loginBusy && !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ) {
                vm.forgotSend(email: email)
            }
            Button("Kembali masuk") { vm.setAuthMode(.login) }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(GM.brand(dark))
                .frame(maxWidth: .infinity)
        }
        .onAppear {
            if email.isEmpty { email = vm.authEmail }
        }
    }
}

struct ForgotResetScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var code: String = ""
    @State private var p1: String = ""
    @State private var p2: String = ""
    @State private var cooldown: Int = 60

    var body: some View {
        let dark = scheme == .dark
        AuthShell(title: "Buat password baru", lead: "Jika \(vm.authEmail) terdaftar, kode 6 digit sudah dikirim. Cek juga folder spam.") {
            GField(
                text: Binding(
                    get: { code },
                    set: { code = String($0.filter(\.isNumber).prefix(6)) }
                ),
                label: "Kode verifikasi (6 digit)",
                keyboard: .numberPad
            )
            GField(text: $p1, label: "Password baru (min. 8 karakter)", icon: "lock.fill", secure: true, showToggle: true)
            GField(text: $p2, label: "Ulangi password baru", icon: "lock.fill", secure: true, showToggle: true)
            AuthMessagesView(vm: vm)
            GButton(
                text: vm.loginBusy ? "Memproses..." : "Simpan password baru",
                enabled: !vm.loginBusy && code.count == 6 && !p1.isEmpty
            ) {
                vm.forgotReset(code: code, password: p1, password2: p2)
            }
            Button(cooldown > 0 ? "Kirim ulang kode (\(cooldown) dtk)" : "Kirim ulang kode") {
                vm.forgotResend()
                cooldown = 60
            }
            .disabled(vm.loginBusy || cooldown > 0)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(GM.brand(dark))
            .frame(maxWidth: .infinity)

            Button("Kembali masuk") { vm.setAuthMode(.login) }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(GM.mute(dark))
                .frame(maxWidth: .infinity)
        }
        .task(id: vm.authEmail) {
            cooldown = 60
            while !Task.isCancelled && cooldown > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if cooldown > 0 { cooldown -= 1 }
            }
        }
    }
}

// MARK: - Main Frame & Tabs

private struct RobotHeroView: View {
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
            let elapsed = tl.date.timeIntervalSince(startDate)
            let floatNorm = 0.5 - 0.5 * cos(elapsed * Double.pi / 1.5)
            let floatY = -5.5 + 11.0 * floatNorm
            let waveRad = (Double.pi / 180.0) * (-24.0 + 38.0 * (0.5 - 0.5 * cos(elapsed * Double.pi / 0.52)))
            let orbAngle = (elapsed.truncatingRemainder(dividingBy: 8.0) / 8.0) * Double.pi * 2.0
            let blinkRaw = (elapsed.truncatingRemainder(dividingBy: 4.5)) / 4.5
            let blink = (blinkRaw > 0.94 && blinkRaw < 0.98)
            let dotAlpha = 0.45 + 0.55 * (0.5 - 0.5 * cos(elapsed * Double.pi / 0.85))

            Canvas { ctx, size in
                let w = size.width
                let h = size.height
                let cx = w * 0.5

                let bgR = w * 0.45
                let bgC = CGPoint(x: cx, y: h * 0.52)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: bgC.x - bgR, y: bgC.y - bgR, width: bgR * 2, height: bgR * 2)),
                    with: .radialGradient(
                        Gradient(colors: [Color(hex: 0x3B8BFF).opacity(0.28), Color(hex: 0x9B5CF6).opacity(0.14), .clear]),
                        center: bgC,
                        startRadius: 0,
                        endRadius: bgR
                    )
                )

                let orbitColors: [Color] = [Color(hex: 0xF6D06F), Color(hex: 0x60A5FA), Color(hex: 0xC084FC), Color(hex: 0x34D399)]
                for i in 0..<4 {
                    let a = orbAngle + Double(i) * (Double.pi * 0.5)
                    let px = cx + CGFloat(cos(a)) * w * 0.36
                    let py = h * 0.5 + CGFloat(sin(a)) * h * 0.34
                    let r = CGFloat(3.5 + 1.5 * sin(a * 2.0))
                    ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2, height: r * 2)), with: .color(orbitColors[i].opacity(0.85)))
                }

                ctx.translateBy(x: 0, y: CGFloat(floatY))

                let antBase = CGPoint(x: cx, y: h * 0.14)
                let antTip = CGPoint(x: cx, y: h * 0.06)
                var antPath = Path()
                antPath.move(to: antBase)
                antPath.addLine(to: antTip)
                ctx.stroke(antPath, with: .color(Color(hex: 0x94A3B8)), lineWidth: 3.5)
                ctx.fill(Path(ellipseIn: CGRect(x: antTip.x - 10, y: antTip.y - 10, width: 20, height: 20)), with: .color(Color(hex: 0x60A5FA).opacity(dotAlpha * 0.45)))
                ctx.fill(Path(ellipseIn: CGRect(x: antTip.x - 5.5, y: antTip.y - 5.5, width: 11, height: 11)), with: .color(Color(hex: 0x38BDF8)))

                let hw = w * 0.48
                let hh = h * 0.34
                let hx = cx - hw / 2
                let hy = h * 0.14
                let headRect = CGRect(x: hx, y: hy, width: hw, height: hh)
                let headPath = Path(roundedRect: headRect, cornerRadius: 22)

                let earW = w * 0.055
                let earH = hh * 0.44
                let earY = hy + hh * 0.28
                ctx.fill(Path(roundedRect: CGRect(x: hx - earW * 0.6, y: earY, width: earW, height: earH), cornerRadius: 5), with: .color(Color(hex: 0x3B8BFF)))
                ctx.fill(Path(roundedRect: CGRect(x: hx + hw - earW * 0.4, y: earY, width: earW, height: earH), cornerRadius: 5), with: .color(Color(hex: 0x3B8BFF)))

                ctx.fill(
                    headPath,
                    with: .linearGradient(
                        Gradient(colors: [.white, Color(hex: 0xE2ECFF)]),
                        startPoint: CGPoint(x: cx, y: hy),
                        endPoint: CGPoint(x: cx, y: hy + hh)
                    )
                )
                ctx.stroke(headPath, with: .color(Color(hex: 0xCBD9F2)), lineWidth: 1.5)

                let fw = hw * 0.78
                let fh = hh * 0.62
                let fx = cx - fw / 2
                let fy = hy + hh * 0.19
                let facePath = Path(roundedRect: CGRect(x: fx, y: fy, width: fw, height: fh), cornerRadius: 14)
                ctx.fill(
                    facePath,
                    with: .linearGradient(
                        Gradient(colors: [Color(hex: 0x0E1B3E), Color(hex: 0x1D2F6A)]),
                        startPoint: CGPoint(x: cx, y: fy),
                        endPoint: CGPoint(x: cx, y: fy + fh)
                    )
                )

                let eyeY = fy + fh * 0.42
                let eyeDx = fw * 0.22
                let eyeH: CGFloat = blink ? 2.5 : fh * 0.24
                let eyeW = fh * 0.18
                for sx in [-1.0 as CGFloat, 1.0 as CGFloat] {
                    let ex = cx + sx * eyeDx
                    ctx.fill(
                        Path(roundedRect: CGRect(x: ex - eyeW / 2, y: eyeY - eyeH / 2, width: eyeW, height: eyeH), cornerRadius: eyeW / 2),
                        with: .color(Color(hex: 0x38BDF8))
                    )
                }

                let smileY = fy + fh * 0.68
                var smilePath = Path()
                smilePath.addArc(center: CGPoint(x: cx, y: smileY), radius: fw * 0.15, startAngle: .degrees(18), endAngle: .degrees(162), clockwise: false)
                ctx.stroke(smilePath, with: .color(Color(hex: 0x38BDF8)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))

                let neckW = hw * 0.34
                let neckH = h * 0.045
                ctx.fill(Path(roundedRect: CGRect(x: cx - neckW / 2, y: hy + hh - 2, width: neckW, height: neckH + 4), cornerRadius: 4), with: .color(Color(hex: 0x94A3B8)))

                let bw = hw * 0.78
                let bh = h * 0.30
                let bx = cx - bw / 2
                let by = hy + hh + neckH - 1
                let bodyRect = CGRect(x: bx, y: by, width: bw, height: bh)
                let bodyPath = Path(roundedRect: bodyRect, cornerRadius: 18)

                for (side, ang) in [(-1.0 as CGFloat, -waveRad * 0.45), (1.0 as CGFloat, waveRad)] {
                    ctx.drawLayer { layer in
                        let ax = side < 0 ? (bx + 2) : (bx + bw - 2)
                        let ay = by + bh * 0.25
                        let armLen = bh * 0.68
                        let handX = ax + side * CGFloat(cos(ang)) * armLen * 0.55
                        let handY = ay + CGFloat(sin(ang - Double.pi * 0.35)) * armLen * 0.65
                        var armPath = Path()
                        armPath.move(to: CGPoint(x: ax, y: ay))
                        armPath.addLine(to: CGPoint(x: handX, y: handY))
                        layer.stroke(armPath, with: .color(Color(hex: 0xCBD9F2)), style: StrokeStyle(lineWidth: 7.5, lineCap: .round))
                        layer.fill(Path(ellipseIn: CGRect(x: handX - 7, y: handY - 7, width: 14, height: 14)), with: .color(Color(hex: 0x3B8BFF)))
                    }
                }

                ctx.fill(
                    bodyPath,
                    with: .linearGradient(
                        Gradient(colors: [.white, Color(hex: 0xE2ECFF)]),
                        startPoint: CGPoint(x: cx, y: by),
                        endPoint: CGPoint(x: cx, y: by + bh)
                    )
                )
                ctx.stroke(bodyPath, with: .color(Color(hex: 0xCBD9F2)), lineWidth: 1.5)

                ctx.draw(
                    Text("Glitch Mail")
                        .font(.system(size: 10.5, weight: .heavy))
                        .foregroundColor(Color(hex: 0x1E3A8A)),
                    at: CGPoint(x: cx, y: by + bh * 0.24)
                )

                let envW = bw * 0.44
                let envH = bh * 0.42
                let ex = cx - envW / 2
                let ey = by + bh * 0.42
                let envPath = Path(roundedRect: CGRect(x: ex, y: ey, width: envW, height: envH), cornerRadius: 7)
                ctx.fill(
                    envPath,
                    with: .linearGradient(
                        Gradient(colors: [Color(hex: 0x2563EB), Color(hex: 0x7C3AED)]),
                        startPoint: CGPoint(x: ex, y: ey),
                        endPoint: CGPoint(x: ex + envW, y: ey + envH)
                    )
                )
                var flap = Path()
                flap.move(to: CGPoint(x: ex + 3, y: ey + 3))
                flap.addLine(to: CGPoint(x: cx, y: ey + envH * 0.56))
                flap.addLine(to: CGPoint(x: ex + envW - 3, y: ey + 3))
                ctx.stroke(flap, with: .color(Color.white.opacity(0.92)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))

                let footW = bw * 0.26
                let footH = h * 0.06
                let fy = by + bh - 2
                for sx in [-1.0 as CGFloat, 1.0 as CGFloat] {
                    let fxPos = cx + sx * bw * 0.22 - footW / 2
                    ctx.fill(Path(roundedRect: CGRect(x: fxPos, y: fy, width: footW, height: footH), cornerRadius: 8), with: .color(Color(hex: 0x3B8BFF)))
                }
            }
        }
        .frame(width: 196, height: 186)
        .onAppear { startDate = Date() }
    }
}

private struct WelcomeStepRowView: View {
    @Environment(\.colorScheme) private var scheme
    let n: String
    let text: String

    var body: some View {
        let dark = scheme == .dark
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(GM.tileViolet(dark).bg)
                Text(n)
                    .font(GMFontLoader.shared.font(12, weight: .heavy))
                    .foregroundColor(GM.violet(dark))
            }
            .frame(width: 24, height: 24)
            Text(text)
                .font(GMFontLoader.shared.font(13, weight: .semibold))
                .foregroundColor(GM.ink(dark))
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(GM.soft(dark))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(GM.softLine(dark), lineWidth: 1)
        )
    }
}

struct WelcomeDialogView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var appeared = false

    var body: some View {
        let dark = scheme == .dark
        let w = vm.home?.optObj("welcome")
        let pct = w?.optInt("percent", 50) ?? 50
        let msg = (w?.optString("message") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        ZStack {
            Color.black.opacity(appeared ? 0.56 : 0.0)
                .ignoresSafeArea()
                .onTapGesture { vm.dismissWelcome() }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ZStack(alignment: .topTrailing) {
                        RobotHeroView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 4)

                        Button(action: {
                            GMHaptic.light()
                            vm.dismissWelcome()
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(GM.mute(dark))
                                .frame(width: 32, height: 32)
                                .background(GM.bg(dark).opacity(0.85))
                                .clipShape(Circle())
                        }
                        .buttonStyle(GMPressableStyle(scale: 0.9, haptic: false))
                    }

                    Text("PROGRAM REFERRAL")
                        .font(.system(size: 10.5, weight: .heavy))
                        .tracking(1.6)
                        .foregroundColor(GM.violet(dark))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(GM.vioSoft(dark))
                        .clipShape(Capsule())
                        .padding(.top, 6)

                    Text("Ajak Teman, Dapat Bonus ✨")
                        .font(GMFontLoader.shared.font(20, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                        .multilineTextAlignment(.center)
                        .padding(.top, 10)

                    Group {
                        if !msg.isEmpty {
                            Text(msg)
                                .font(GMFontLoader.shared.font(13.5))
                                .foregroundColor(GM.ink2(dark))
                        } else {
                            (
                                Text("Bagikan kode referral kamu. Setiap teman yang mendaftar dan menyetor akun pertamanya, kamu dapat bonus ")
                                    .foregroundColor(GM.ink2(dark))
                                + Text("\(pct)% dari hasil setoran pertamanya")
                                    .fontWeight(.bold)
                                    .foregroundColor(GM.violet(dark))
                                + Text(" langsung ke saldo.")
                                    .foregroundColor(GM.ink2(dark))
                            )
                            .font(GMFontLoader.shared.font(13.5))
                        }
                    }
                    .lineSpacing(3)
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)

                    VStack(spacing: 8) {
                        WelcomeStepRowView(n: "1", text: "Bagikan link atau kode referral kamu")
                        WelcomeStepRowView(n: "2", text: "Teman daftar & setor Gmail hingga di-ACC")
                        WelcomeStepRowView(n: "3", text: "Bonus \(pct)% langsung masuk saldo!")
                    }
                    .padding(.top, 14)

                    GButton(text: "Ajak Teman Sekarang", color: GM.violet(dark)) {
                        vm.dismissWelcome()
                        vm.open(.referral)
                    }
                    .padding(.top, 16)

                    Button("Nanti saja") {
                        GMHaptic.selection()
                        vm.dismissWelcome()
                    }
                    .font(GMFontLoader.shared.font(13.5, weight: .semibold))
                    .foregroundColor(GM.mute(dark))
                    .padding(.top, 10)
                    .padding(.bottom, 4)
                }
                .padding(20)
            }
            .frame(maxWidth: 380)
            .frame(maxHeight: 620)
            .background(GM.card(dark))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(GM.line(dark), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.32), radius: 28, x: 0, y: 14)
            .scaleEffect(appeared ? 1.0 : 0.88)
            .opacity(appeared ? 1.0 : 0.0)
            .padding(.horizontal, 20)
        }
        .onAppear {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.76)) {
                appeared = true
            }
        }
    }
}

struct MainFrame: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel

    var body: some View {
        let dark = scheme == .dark
        let topRoute = vm.stack.last
        let hasRoute = topRoute != nil
        ZStack {
            TabsFrame(vm: vm)
                .scaleEffect(hasRoute ? 0.965 : 1.0)
                .opacity(hasRoute ? 0.65 : 1.0)
                .accessibilityHidden(hasRoute)

            if let route = topRoute {
                RouteScreen(vm: vm, route: route)
                    .id(route)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
                    .zIndex(1)
            }

            let chatObj = vm.home?.optObj("chat")
            let chatOn = chatObj?.optBool("on") == true
            let chatMaint = chatObj?.optBool("maint") == true
            if !vm.isStaff && chatOn && topRoute != .memberChat && topRoute != .storBulk {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            GMHaptic.light()
                            vm.open(.memberChat)
                        }) {
                            ZStack {
                                Circle()
                                    .fill(chatMaint ? AnyShapeStyle(GM.mute(dark)) : AnyShapeStyle(GM.grad))
                                Circle()
                                    .stroke(Color.white.opacity(0.28), lineWidth: 1)
                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                    .font(.system(size: 21, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .frame(width: 54, height: 54)
                            .shadow(color: (chatMaint ? GM.mute(dark) : GM.brand(dark)).opacity(0.36), radius: 12, x: 0, y: 6)
                        }
                        .buttonStyle(GMPressableStyle(scale: 0.9, haptic: true))
                        .padding(.trailing, 16)
                        .padding(.bottom, hasRoute ? 24 : 96)
                    }
                }
                .transition(.scale.combined(with: .opacity))
                .zIndex(2)
            }

            if vm.busy {
                VStack {
                    TopProgressView(dark: dark)
                    Spacer()
                }
                .allowsHitTesting(false)
                .zIndex(2)
            }

            if let info = vm.dialog {
                ResultDialogView(info: info) { vm.dismissDialog() }
                    .transition(.opacity)
                    .zIndex(3)
            }

            if vm.welcomeVisible {
                WelcomeDialogView(vm: vm)
                    .transition(.opacity)
                    .zIndex(4)
            }
        }
        .animation(.spring(response: 0.36, dampingFraction: 0.86), value: vm.stack.last)
        .animation(.easeOut(duration: 0.2), value: vm.dialog != nil)
        .animation(.easeOut(duration: 0.22), value: vm.welcomeVisible)
    }
}

struct RouteScreen: View {
    @ObservedObject var vm: AppViewModel
    let route: AppRoute

    var body: some View {
        let goBack = { vm.back(); return () }
        switch route {
        case .notifs: NotifScreen(vm: vm, onBack: goBack)
        case .harga: HargaScreen(vm: vm, onBack: goBack)
        case .rules: RulesScreen(vm: vm, onBack: goBack)
        case .leaderboard: LeaderboardScreen(vm: vm, onBack: goBack)
        case .faq: FaqScreen(vm: vm, onBack: goBack)
        case .misi: MisiScreen(vm: vm, onBack: goBack)
        case .telegram: TelegramScreen(vm: vm, onBack: goBack)
        case .autoWd: AutoWdScreen(vm: vm, onBack: goBack)
        case .verify: VerifyEmailScreen(vm: vm, onBack: goBack)
        case .referral: ReferralScreen(vm: vm, onBack: goBack)
        case .storBulk: StorBulkScreen(vm: vm, onBack: goBack)
        case .memberChat: MemberChatScreen(vm: vm, onBack: goBack)
        case .staff: StaffHubScreen(vm: vm, onBack: goBack)
        case .staffReview: StaffReviewScreen(vm: vm, onBack: goBack)
        case .staffWd: StaffWdScreen(vm: vm, onBack: goBack)
        case .staffChat: StaffInboxScreen(vm: vm, onBack: goBack)
        case .staffChatRoom: StaffRoomScreen(vm: vm, onBack: goBack)
        case .staffAppeals: StaffAppealsScreen(vm: vm, onBack: goBack)
        case .staffUsers: StaffUsersScreen(vm: vm, onBack: goBack)
        case .staffAnn: StaffAnnScreen(vm: vm, onBack: goBack)
        case .staffBlacklist: StaffBlacklistScreen(vm: vm, onBack: goBack)
        case .staffAudit: StaffAuditScreen(vm: vm, onBack: goBack)
        case .staffStats: StaffStatsScreen(vm: vm, onBack: goBack)
        case .panel: PanelScreen(vm: vm, onBack: goBack)
        }
    }
}

struct TabsFrame: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var prevTab: Int = 0

    var body: some View {
        let dark = scheme == .dark
        let forward = vm.tab >= prevTab
        let tabTransition = AnyTransition.asymmetric(
            insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
        )
        VStack(spacing: 0) {
            TopBar(vm: vm)
            ZStack {
                switch vm.tab {
                case 0:
                    HomeScreen(vm: vm)
                        .transition(tabTransition)
                case 1:
                    HistoryScreen(vm: vm)
                        .transition(tabTransition)
                case 2:
                    StorScreen(vm: vm)
                        .transition(tabTransition)
                case 3:
                    WalletScreen(vm: vm)
                        .transition(tabTransition)
                default:
                    ProfileScreen(vm: vm)
                        .transition(tabTransition)
                }
            }
            .animation(.spring(response: 0.34, dampingFraction: 0.86), value: vm.tab)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            BottomBar(tab: vm.tab) { newTab in
                prevTab = vm.tab
                GMHaptic.selection()
                vm.selectTab(newTab)
            }
        }
        .background(GM.bg(dark).ignoresSafeArea())
    }
}

struct TopBar: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var ringStart = Date()

    var body: some View {
        let dark = scheme == .dark
        let name = vm.home?.optObj("user")?.optString("name") ?? ""
        let avatar = vm.home?.optObj("user")?.str("avatar_url")
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(GM.grad)
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.65), Color.white.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
                Image(systemName: "envelope.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 42, height: 42)
            .shadow(color: GM.brand(dark).opacity(0.45), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 1) {
                Text("Glitch Mail")
                    .font(GMFontLoader.shared.font(18, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                    .lineLimit(1)
                Text(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Selamat datang" : "Halo, \(name)")
                    .font(GMFontLoader.shared.font(11.5, weight: .semibold))
                    .foregroundColor(Lux.goldDeep(dark))
                    .lineLimit(1)
            }

            Spacer()

            if vm.isStaff {
                Button(action: { vm.open(.staff) }) {
                    ZStack(alignment: .topTrailing) {
                        ZStack {
                            Circle().fill(GM.card(dark))
                            Circle().stroke(GM.line(dark), lineWidth: 1)
                            Image(systemName: "shield.lefthalf.filled")
                                .font(.system(size: 18))
                                .foregroundColor(GM.brand(dark))
                        }
                        .frame(width: 40, height: 40)

                        if vm.staffBadge > 0 {
                            Text("\(min(99, vm.staffBadge))")
                                .font(.system(size: 10, weight: .bold))
                                .monospacedDigit()
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(GM.rose(dark))
                                .clipShape(Capsule())
                                .offset(x: 4, y: -3)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                }
                .buttonStyle(GMPressableStyle(scale: 0.9, haptic: true))
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: vm.staffBadge)
            }

            TopBellButton(unread: vm.unread) {
                vm.open(.notifs)
            }

            Button(action: { vm.selectTab(4) }) {
                ZStack {
                    TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
                        let elapsed = tl.date.timeIntervalSince(ringStart)
                        let deg = (elapsed.truncatingRemainder(dividingBy: 6.0) / 6.0) * 360.0
                        Circle()
                            .fill(
                                AngularGradient(
                                    colors: [Color(hex: 0xF6D06F), Color(hex: 0x9B5CF6), Color(hex: 0x3B8BFF), Color(hex: 0xF6D06F)],
                                    center: .center
                                )
                            )
                            .rotationEffect(.degrees(deg))
                    }
                    .frame(width: 46, height: 46)
                    AvatarView(name: name, url: avatar, token: vm.authToken(), size: 38)
                }
            }
            .buttonStyle(GMPressableStyle(scale: 0.92, haptic: true))
            .onAppear { ringStart = Date() }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(GM.bg(dark))
    }
}

private struct TopBellButton: View {
    @Environment(\.colorScheme) private var scheme
    let unread: Int
    let action: () -> Void
    @State private var angle: Double = 0

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                ZStack {
                    Circle().fill(GM.card(dark))
                    Circle().stroke(GM.line(dark), lineWidth: 1)
                    Image(systemName: "bell.fill")
                        .font(.system(size: 18))
                        .foregroundColor(unread > 0 ? GM.brand(dark) : GM.ink2(dark))
                        .rotationEffect(.degrees(angle), anchor: .top)
                }
                .frame(width: 40, height: 40)

                if unread > 0 {
                    Text("\(min(99, unread))")
                        .font(.system(size: 10, weight: .bold))
                        .monospacedDigit()
                        .foregroundColor(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(GM.rose(dark))
                        .clipShape(Capsule())
                        .offset(x: 4, y: -3)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(GMPressableStyle(scale: 0.9, haptic: true))
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: unread)
        .task(id: unread > 0) {
            guard unread > 0 else {
                angle = 0
                return
            }
            while !Task.isCancelled {
                for deg in [14.0, -12.0, 9.0, -6.0, 0.0] {
                    withAnimation(.easeInOut(duration: 0.09)) { angle = deg }
                    try? await Task.sleep(nanoseconds: 90_000_000)
                }
                try? await Task.sleep(nanoseconds: 2_600_000_000)
            }
        }
    }
}

struct BottomBar: View {
    @Environment(\.colorScheme) private var scheme
    let tab: Int
    let onSelect: (Int) -> Void

    var body: some View {
        let dark = scheme == .dark
        ZStack(alignment: .top) {
            GeometryReader { geo in
                let slot = geo.size.width / 5.0
                let pillX = slot * CGFloat(tab) + (slot - 54.0) / 2.0
                ZStack(alignment: .topLeading) {
                    if tab != 2 {
                        Capsule()
                            .fill(GM.grad)
                            .overlay(
                                Capsule()
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.55), Color.white.opacity(0.05)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 1
                                    )
                            )
                            .frame(width: 54, height: 30)
                            .shadow(color: GM.brand(dark).opacity(0.5), radius: 8, x: 0, y: 3)
                            .offset(x: pillX, y: 10)
                            .transition(.opacity.combined(with: .scale(scale: 0.85)))
                    }

                    HStack(spacing: 0) {
                        NavItemView(icon: "house.fill", label: "Beranda", selected: tab == 0) { onSelect(0) }
                        NavItemView(icon: "clock.arrow.circlepath", label: "Riwayat", selected: tab == 1) { onSelect(1) }
                        VStack {
                            Spacer()
                            Text("Stor")
                                .font(GMFontLoader.shared.font(11, weight: tab == 2 ? .heavy : .medium))
                                .foregroundColor(tab == 2 ? GM.brand(dark) : GM.mute(dark))
                                .padding(.bottom, 9)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelect(2) }
                        NavItemView(icon: "wallet.pass.fill", label: "Dompet", selected: tab == 3) { onSelect(3) }
                        NavItemView(icon: "person.fill", label: "Saya", selected: tab == 4) { onSelect(4) }
                    }
                    .frame(height: 68)
                }
                .animation(.spring(response: 0.36, dampingFraction: 0.62), value: tab)
            }
            .frame(height: 68)
            .background(GM.card(dark))
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [GM.brand(dark).opacity(0.35), GM.line(dark), Lux.gold(dark).opacity(0.60)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: GM.brand(dark).opacity(dark ? 0.36 : 0.22), radius: 16, x: 0, y: 6)

            StorFloatingButton(selected: tab == 2) { onSelect(2) }
                .offset(y: -24)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }
}

private struct TopProgressView: View {
    let dark: Bool
    @State private var xPhase: CGFloat = -0.42

    var body: some View {
        GeometryReader { geo in
            let w = max(geo.size.width, 100)
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(GM.line(dark).opacity(0.45))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x38BDF8), Color(hex: 0x6366F1), Color(hex: 0xA855F7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: w * 0.42)
                    .offset(x: xPhase * w)
            }
        }
        .frame(height: 3)
        .clipped()
        .onAppear {
            xPhase = -0.42
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: false)) {
                xPhase = 1.02
            }
        }
    }
}

private struct NavItemView: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            VStack(spacing: 3) {
                Spacer().frame(height: 10)
                ZStack {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(selected ? .white : GM.mute(dark))
                        .scaleEffect(selected ? 1.14 : 1.0)
                }
                .frame(height: 30)
                Text(label)
                    .font(GMFontLoader.shared.font(11, weight: selected ? .heavy : .medium))
                    .foregroundColor(selected ? GM.brand(dark) : GM.mute(dark))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .animation(.spring(response: 0.34, dampingFraction: 0.56), value: selected)
        }
        .buttonStyle(GMPressableStyle(scale: 0.90, haptic: false))
    }
}

private struct StorFloatingButton: View {
    @Environment(\.colorScheme) private var scheme
    let selected: Bool
    let action: () -> Void
    @State private var pulse = false
    @State private var flyOffset: CGFloat = 0

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            Circle()
                .fill(GM.brand(dark))
                .frame(width: 58, height: 58)
                .scaleEffect(pulse && !selected ? 1.40 : 1.0)
                .opacity(pulse && !selected ? 0.0 : (selected ? 0.0 : 0.35))
                .onAppear {
                    withAnimation(.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                        pulse = true
                    }
                }

            Button(action: action) {
                ZStack {
                    Circle().fill(Lux.goldDiag)
                    Circle()
                        .fill(GM.grad)
                        .padding(2.5)
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(selected ? -14 : 0))
                        .offset(x: flyOffset, y: -flyOffset)
                }
                .frame(width: 58, height: 58)
                .scaleEffect(selected ? 1.06 : 1.0)
                .shadow(color: GM.brand(dark).opacity(selected ? 0.55 : 0.38), radius: 14, y: 5)
            }
            .buttonStyle(GMPressableStyle(scale: 0.90, haptic: true))
            .animation(.spring(response: 0.3, dampingFraction: 0.55), value: selected)
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 2_600_000_000)
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { flyOffset = 6 }
                    try? await Task.sleep(nanoseconds: 220_000_000)
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) { flyOffset = -2.4 }
                    try? await Task.sleep(nanoseconds: 200_000_000)
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) { flyOffset = 0 }
                }
            }
        }
    }
}

// MARK: - Home Screen

struct HomeScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var hideBalance: Bool = false

    var body: some View {
        let dark = scheme == .dark
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let h = vm.home {
                    if let em = h.str("emergency"), !em.isEmpty {
                        NoticeView(text: em, tile: GM.tileRose(dark), icon: "exclamationmark.triangle.fill")
                            .gmRise(0)
                    }
                    if let mt = h.optObj("maintenance") {
                        NoticeView(
                            text: "\(mt.optString("title")). \(mt.optString("message"))",
                            tile: GM.tileAmber(dark),
                            icon: "wrench.and.screwdriver.fill"
                        )
                        .gmRise(0)
                    }

                    HomeBannersView(items: h.objs("announcements"))
                        .gmRise(0)

                    HomeBalanceCard(vm: vm, h: h, hideBalance: $hideBalance)
                        .gmRise(1)

                    if vm.isStaff {
                        StaffCardView(vm: vm)
                            .gmRise(2)
                    }

                    if let pr = h.optObj("promo") {
                        GCard {
                            HStack(spacing: 12) {
                                TileView(icon: "flame.fill", tile: GM.tileAmber(dark))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pr.optString("title"))
                                        .font(GMFontLoader.shared.font(15, weight: .bold))
                                        .foregroundColor(GM.ink(dark))
                                    Text("Harga setoran +\(pr.optInt("pct"))% · berakhir \(pr.optString("ends_at"))")
                                        .font(GMFontLoader.shared.font(12))
                                        .foregroundColor(GM.mute(dark))
                                }
                            }
                        }
                        .gmRise(2)
                    }

                    if let lv = h.optObj("level") {
                        let count = lv.optInt("count")
                        let nextAt = lv.isNull("next_at") ? 0 : lv.optInt("next_at")
                        GCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    HStack(spacing: 8) {
                                        ZStack {
                                            Circle().fill(Lux.goldDiag)
                                            Image(systemName: "star.fill")
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        .frame(width: 26, height: 26)
                                        Text("Level \(lv.optString("name"))")
                                            .font(GMFontLoader.shared.font(16, weight: .heavy))
                                            .foregroundColor(Lux.goldDeep(dark))
                                    }
                                    Spacer()
                                    if lv.optInt("pct") > 0 {
                                        Text("+\(lv.optInt("pct"))%")
                                            .font(GMFontLoader.shared.font(11, weight: .bold))
                                            .foregroundColor(GM.tileBlue(dark).fg)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(GM.tileBlue(dark).bg)
                                            .clipShape(Capsule())
                                    }
                                }
                                Text("\(count) setoran disetujui" + (lv.optInt("pct") > 0 ? " · harga +\(lv.optInt("pct"))%" : ""))
                                    .font(GMFontLoader.shared.font(13))
                                    .foregroundColor(GM.mute(dark))
                                if nextAt > 0, !lv.isNull("next_name") {
                                    AnimBar(progress: Double(count) / Double(nextAt), colors: Lux.goldBrushColors)
                                        .padding(.top, 4)
                                    Text("\(max(0, nextAt - count)) setoran lagi menuju \(lv.optString("next_name"))")
                                        .font(GMFontLoader.shared.font(12))
                                        .foregroundColor(GM.mute(dark))
                                }
                            }
                        }
                        .gmRise(3)
                    }

                    if let rf = h.optObj("referral") {
                        GCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Saldo referral")
                                    .font(GMFontLoader.shared.font(12))
                                    .foregroundColor(GM.mute(dark))
                                AnimatedCurrencyText(target: rf.optInt64("balance"))
                                    .font(GMFontLoader.shared.font(26, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                                Text("\(rf.optInt("paid")) dari \(rf.optInt("friends")) teman sudah bonus")
                                    .font(GMFontLoader.shared.font(13))
                                    .foregroundColor(GM.mute(dark))
                                GButton(text: "Lihat Referral", color: GM.tileViolet(dark).fg) {
                                    vm.open(.referral)
                                }
                                .padding(.top, 6)
                            }
                        }
                        .gmRise(4)
                    }

                    GCard {
                        SectionTitle(text: "Menu cepat")
                        Spacer().frame(height: 12)
                        let baseItems: [MenuItem] = [
                            MenuItem(icon: "paperplane.fill", tile: GM.tileBlue(dark), label: "Stor Gmail") { vm.selectTab(2) },
                            MenuItem(icon: "tag.fill", tile: GM.tileAmber(dark), label: "Harga") { vm.open(.harga) },
                            MenuItem(icon: "book.fill", tile: GM.tileSky(dark), label: "Rules") { vm.open(.rules) },
                            MenuItem(icon: "person.2.fill", tile: GM.tileViolet(dark), label: "Referral") { vm.open(.referral) },
                            MenuItem(icon: "trophy.fill", tile: GM.tileRose(dark), label: "Leaderboard") { vm.open(.leaderboard) },
                            MenuItem(icon: "questionmark.circle.fill", tile: GM.tileTeal(dark), label: "FAQ") { vm.open(.faq) },
                            MenuItem(icon: "target", tile: GM.tileAmber(dark), label: "Misi") { vm.open(.misi) },
                            MenuItem(icon: "calendar", tile: GM.tileGreen(dark), label: "Tarik Jadwal") { vm.open(.autoWd) }
                        ]
                        let chatItems: [MenuItem] = vm.isStaff ? [] : [
                            MenuItem(icon: "bubble.left.and.bubble.right.fill", tile: GM.tileBlue(dark), label: "Live Chat") { vm.open(.memberChat) }
                        ]
                        MenuGridView(items: baseItems + chatItems)
                    }
                    .gmRise(4)

                    GCard {
                        VStack(spacing: 12) {
                            HomeInfoRow(icon: "info.circle.fill", tile: GM.tileBlue(dark), text: "Proses penarikan: \(h.optString("withdraw_note"))")
                            HomeInfoRow(icon: "tag.fill", tile: GM.tileGreen(dark), text: "Harga \(formatRp(h.optInt64("price"))) per akun, berapa pun jumlah setoranmu.")
                            HomeInfoRow(icon: "wallet.pass.fill", tile: GM.tileViolet(dark), text: "Minimal penarikan \(formatRp(h.optInt64("min_withdraw"))).")
                        }
                    }
                    .gmRise(5)
                } else {
                    SkeletonBlock(height: 170).gmRise(0)
                    SkeletonBlock(height: 90).gmRise(1)
                    SkeletonBlock(height: 160).gmRise(2)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .padding(.bottom, 12)
        }
        .gmLuxAmbient(dark: dark)
    }
}

private struct HomeInfoRow: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let tile: GMTile
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            TileView(icon: icon, tile: tile, size: 40)
            Text(text)
                .font(GMFontLoader.shared.font(13))
                .foregroundColor(GM.ink2(scheme == .dark))
            Spacer(minLength: 0)
        }
    }
}

private struct HomeBannersView: View {
    @Environment(\.colorScheme) private var scheme
    let items: [JObj]
    @State private var pageIndex: Int = 0

    var body: some View {
        let dark = scheme == .dark
        if !items.isEmpty {
            VStack(spacing: 8) {
                TabView(selection: $pageIndex) {
                    ForEach(Array(items.enumerated()), id: \.offset) { idx, x in
                        ZStack(alignment: .topLeading) {
                            Circle()
                                .fill(Color.white.opacity(0.09))
                                .frame(width: 150, height: 150)
                                .offset(x: 210, y: -55)

                            VStack(alignment: .leading, spacing: 10) {
                                HStack(alignment: .top, spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(Color.white.opacity(0.22))
                                        Image(systemName: "megaphone.fill")
                                            .foregroundColor(.white)
                                    }
                                    .frame(width: 40, height: 40)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(x.optString("title"))
                                            .font(GMFontLoader.shared.font(15, weight: .heavy))
                                            .foregroundColor(.white)
                                        Text(x.optString("message"))
                                            .font(GMFontLoader.shared.font(13))
                                            .foregroundColor(.white.opacity(0.9))
                                    }
                                    Spacer(minLength: 0)
                                }
                                let url = x.optString("button_url")
                                let label = x.optString("button_text")
                                if !url.isEmpty && !label.isEmpty {
                                    Button(action: {
                                        if let u = URL(string: url) { UIApplication.shared.open(u) }
                                    }) {
                                        Text(label)
                                            .font(GMFontLoader.shared.font(13, weight: .bold))
                                            .foregroundColor(GM.brand(dark))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 9)
                                            .background(GM.card(dark))
                                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .background(GM.grad)
                        .gmAuroraSheen()
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color(hex: 0xF6D06F).opacity(0.80), Color.white.opacity(0.10), Color(hex: 0xF6D06F).opacity(0.50)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.2
                                )
                        )
                        .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 148)
                .shadow(color: GM.brand(dark).opacity(0.35), radius: 14, x: 0, y: 7)

                if items.count > 1 {
                    HStack(spacing: 6) {
                        ForEach(0..<items.count, id: \.self) { i in
                            Capsule()
                                .fill(i == pageIndex ? GM.brand(dark) : GM.line(dark))
                                .frame(width: i == pageIndex ? 20 : 7, height: 7)
                                .animation(.spring(response: 0.34, dampingFraction: 0.72), value: pageIndex)
                        }
                    }
                }
            }
            .task(id: items.count) {
                guard items.count > 1 else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                        pageIndex = (pageIndex + 1) % items.count
                    }
                }
            }
        }
    }
}

private struct HomeBalanceCard: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let h: JObj
    @Binding var hideBalance: Bool
    @State private var refreshRotation: Double = 0
    @State private var startDate = Date()

    var body: some View {
        let dark = scheme == .dark
        let name = h.optObj("user")?.optString("name") ?? ""
        let balance = h.optInt64("balance")
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: Lux.nightColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .gmAuroraSheen(Color(hex: 0x7FB2FF).opacity(0.22), Color(hex: 0xB794F6).opacity(0.30))
                .overlay(
                    TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
                        let elapsed = tl.date.timeIntervalSince(startDate)
                        let sPhase = elapsed.truncatingRemainder(dividingBy: 5.2) / 5.2
                        Canvas { ctx, size in
                            let w = size.width
                            let hgt = size.height
                            let ringCenter = CGPoint(x: w * 0.92, y: hgt * 0.16)
                            for i in 1...4 {
                                let rad = CGFloat(i) * 44.0
                                ctx.stroke(
                                    Path(ellipseIn: CGRect(x: ringCenter.x - rad, y: ringCenter.y - rad, width: rad * 2, height: rad * 2)),
                                    with: .color(Color.white.opacity(0.07)),
                                    lineWidth: 1.1
                                )
                            }
                            if sPhase < 0.36 {
                                let t = CGFloat(sPhase / 0.36)
                                let bandX = (t * 2.2 - 0.5) * w
                                var band = Path()
                                band.move(to: CGPoint(x: bandX - 40, y: 0))
                                band.addLine(to: CGPoint(x: bandX + 40, y: 0))
                                band.addLine(to: CGPoint(x: bandX - 20, y: hgt))
                                band.addLine(to: CGPoint(x: bandX - 100, y: hgt))
                                band.closeSubpath()
                                ctx.fill(band, with: .color(Color(hex: 0xF6D06F).opacity(0.16)))
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .allowsHitTesting(false)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: 0xF6D06F).opacity(0.85), Color.white.opacity(0.08), Color(hex: 0xF6D06F).opacity(0.55)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Lux.goldDiag)
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: 13))
                            p.addLine(to: CGPoint(x: 34, y: 13))
                            p.move(to: CGPoint(x: 12, y: 0))
                            p.addLine(to: CGPoint(x: 12, y: 26))
                            p.move(to: CGPoint(x: 22, y: 0))
                            p.addLine(to: CGPoint(x: 22, y: 26))
                        }
                        .stroke(Color(hex: 0x8A5A00).opacity(0.45), lineWidth: 1)
                    }
                    .frame(width: 34, height: 26)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                    Text("GLITCH MAIL")
                        .font(.system(size: 11, weight: .heavy))
                        .tracking(2.0)
                        .foregroundColor(Color(hex: 0xF6D06F))

                    Spacer()

                    GlassIconButton(icon: "arrow.clockwise") {
                        withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) {
                            refreshRotation += 360
                        }
                        vm.refreshHome()
                    }
                    .rotationEffect(.degrees(refreshRotation))

                    GlassIconButton(icon: hideBalance ? "eye.slash.fill" : "eye.fill") {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            hideBalance.toggle()
                        }
                    }
                }

                Text("SALDO TERSEDIA")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.6)
                    .foregroundColor(Color.white.opacity(0.70))
                    .padding(.top, 10)

                AnimatedCurrencyText(target: balance, masked: hideBalance)
                    .font(GMFontLoader.shared.font(34, weight: .heavy))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "MEMBER" : name.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.6)
                    .foregroundColor(Color(hex: 0xF6D06F))
                    .padding(.top, 2)

                HStack(spacing: 8) {
                    HomeQuickAction(icon: "paperplane.fill", label: "Stor Gmail") { vm.selectTab(2) }
                    HomeQuickAction(icon: "banknote.fill", label: "Tarik Saldo") { vm.selectTab(3) }
                    HomeQuickAction(icon: "clock.arrow.circlepath", label: "Riwayat") { vm.selectTab(1) }
                    HomeQuickAction(icon: "person.2.fill", label: "Referral") { vm.open(.referral) }
                }
                .padding(.top, 10)
            }
            .padding(20)
        }
        .shadow(color: GM.brand(dark).opacity(0.45), radius: 20, x: 0, y: 10)
        .onAppear { startDate = Date() }
    }
}

private struct HomeQuickAction: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 7) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.28), Color.white.opacity(0.10)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.58), Color.white.opacity(0.10)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 54, height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .gmShineOnce(delay: 0.7, duration: 0.9)

                Text(label)
                    .font(GMFontLoader.shared.font(11.5, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(GMPressableStyle(scale: 0.91, haptic: true))
    }
}

// MARK: - Stor Screens

struct SubmissionRowView: View {
    @Environment(\.colorScheme) private var scheme
    let email: String
    let time: String
    let status: String

    var body: some View {
        let dark = scheme == .dark
        HStack(spacing: 12) {
            TileView(icon: "envelope.fill", tile: GM.tileBlue(dark), size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(email)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundColor(GM.ink(dark))
                    .lineLimit(1)
                Text(time)
                    .font(GMFontLoader.shared.font(11))
                    .foregroundColor(GM.mute(dark))
            }
            Spacer()
            StatusPill(status: status)
        }
    }
}

struct StorScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var email: String = ""
    @State private var secret: String = ""

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["stor_info"]

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HeroView(icon: "paperplane.fill", title: "Stor Gmail", sub: "Kirim pengajuan, tunggu di-ACC, saldo langsung bertambah.", tile: GM.tileBlue(dark))
                    .gmRise(0)

                if let d = d {
                    let emergency = d.str("emergency")
                    let mt = d.optObj("maintenance")
                    let blocked = d.str("blocked")
                    let locked = emergency != nil || mt != nil || blocked != nil

                    if let em = emergency {
                        NoticeView(text: em, tile: GM.tileRose(dark), icon: "exclamationmark.triangle.fill")
                            .gmRise(1)
                    }
                    if let mt = mt {
                        MaintPanelJsonView(j: mt) {
                            vm.load("stor_info")
                        }
                        .gmRise(1)
                        NoticeView(
                            text: "Saldo dan penarikan tetap bisa dipakai selama maintenance.",
                            tile: GM.tileAmber(dark),
                            icon: "wrench.and.screwdriver.fill"
                        )
                        .gmRise(1)
                    }
                    if let bl = blocked {
                        NoticeView(text: "Batas setoran tercapai. \(bl)", tile: GM.tileRose(dark), icon: "lock.fill")
                            .gmRise(1)
                    }

                    let quotaRows = d.objs("quota")
                    if !quotaRows.isEmpty {
                        GCard {
                            SectionTitle(text: "Kuota setoran")
                            ForEach(Array(quotaRows.enumerated()), id: \.offset) { _, r in
                                let used = r.optInt("used")
                                let limit = max(1, r.optInt("limit"))
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(r.optString("label"))
                                            .font(GMFontLoader.shared.font(13))
                                            .foregroundColor(GM.ink2(dark))
                                        Spacer()
                                        Text("\(used) / \(limit)")
                                            .font(GMFontLoader.shared.font(13, weight: .bold))
                                            .monospacedDigit()
                                            .foregroundColor(GM.ink(dark))
                                    }
                                    AnimBar(
                                        progress: Double(used) / Double(limit),
                                        colors: used >= limit ? [GM.rose(dark), GM.rose(dark)] : nil
                                    )
                                    Text("Reset \(r.optString("reset"))")
                                        .font(GMFontLoader.shared.font(11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                .padding(.top, 12)
                            }
                        }
                        .gmRise(2)
                    }

                    if !locked {
                        GCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    SectionTitle(text: "Form Setoran")
                                    Spacer()
                                    Text("\(formatRp(d.optInt64("price"))) / setoran")
                                        .font(GMFontLoader.shared.font(11, weight: .bold))
                                        .foregroundColor(GM.tileGreen(dark).fg)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(GM.tileGreen(dark).bg)
                                        .clipShape(Capsule())
                                }
                                let note = d.optString("note")
                                if !note.isEmpty {
                                    NoticeView(text: note, tile: GM.tileBlue(dark))
                                }
                                GField(
                                    text: Binding(
                                        get: { email },
                                        set: { email = $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                                    ),
                                    label: "Email pengajuan",
                                    icon: "envelope.fill",
                                    keyboard: .emailAddress
                                )
                                GField(text: $secret, label: "Password setoran", icon: "lock.fill", secure: true, showToggle: true, startRevealed: true)
                                Text("Password terlihat saat diketik dan dapat dilihat Owner, Admin, dan Reseller untuk verifikasi. Minimal 8 karakter.")
                                    .font(GMFontLoader.shared.font(12))
                                    .foregroundColor(GM.mute(dark))
                                GButton(
                                    text: "Kirim Pengajuan",
                                    enabled: !vm.busy && email.contains("@") && secret.count >= 8
                                ) {
                                    vm.act(
                                        "stor_submit",
                                        body: ["email": email, "secret": secret],
                                        refresh: ["stor_info", "history"],
                                        successTitle: "Setoran terkirim"
                                    ) { _ in
                                        email = ""
                                        secret = ""
                                    }
                                }
                            }
                        }
                        .gmRise(3)
                    }

                    if d.isNull("bulk_maintenance") {
                        GhostButton(text: "Setor banyak sekaligus", color: GM.brand(dark)) {
                            vm.open(.storBulk)
                        }
                        .gmRise(4)
                    }

                    GCard {
                        SectionTitle(text: "Setoran terakhir")
                        Spacer().frame(height: 10)
                        let recent = d.objs("recent")
                        if recent.isEmpty {
                            EmptyStateView(icon: "envelope.fill", text: "Belum ada setoran. Pengajuan pertamamu akan muncul di sini.")
                        } else {
                            VStack(spacing: 10) {
                                ForEach(Array(recent.enumerated()), id: \.offset) { idx, r in
                                    SubmissionRowView(email: r.optString("email"), time: r.optString("time"), status: r.optString("status"))
                                        .gmRise(min(idx, 5))
                                }
                            }
                        }
                    }
                    .gmRise(5)
                } else {
                    SkeletonBlock(height: 120).gmRise(1)
                    SkeletonBlock(height: 300).gmRise(2)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .padding(.bottom, 12)
        }
        .gmLuxAmbient(dark: dark)
    }
}

struct StorBulkScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var text: String = ""

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["stor_info"]
        let maxLines = d?.optInt("bulk_max", 30) ?? 30
        let mt = d?.optObj("bulk_maintenance")

        SubScaffold(title: "Setor Massal", onBack: onBack) {
            HeroView(icon: "square.stack.3d.up.fill", title: "Setor Massal", sub: "Tempel banyak email sekaligus, satu baris satu akun.", tile: GM.tileBlue(dark))
                .gmRise(0)

            if let mt = mt {
                MaintPanelJsonView(j: mt) {
                    vm.load("stor_info")
                }
                .gmRise(1)
            }

            if let report = vm.bulkReport {
                let okList = report.strs("ok_list")
                let badList = report.objs("bad_list")
                GCard {
                    VStack(alignment: .leading, spacing: 8) {
                        NoticeView(
                            text: "\(okList.count) berhasil dikirim, \(badList.count) gagal.",
                            tile: badList.isEmpty ? GM.tileGreen(dark) : GM.tileAmber(dark)
                        )
                        ForEach(Array(badList.enumerated()), id: \.offset) { _, b in
                            Text("\(b.optString("item")) — \(b.optString("why"))")
                                .font(GMFontLoader.shared.font(12))
                                .foregroundColor(GM.rose(dark))
                        }
                    }
                }
                .gmRise(2)
            }

            GCard {
                VStack(alignment: .leading, spacing: 10) {
                    GField(text: $text, label: "Daftar email & password (maks. \(maxLines) baris)", multiline: true)
                    Text("Satu akun per baris: email lalu password, dipisah spasi, koma, atau |. Password minimal 8 karakter. Email yang sudah pernah disetor dan melebihi kuota akan dilewati.")
                        .font(GMFontLoader.shared.font(12))
                        .foregroundColor(GM.mute(dark))
                    GButton(
                        text: "Kirim Semua",
                        enabled: !vm.busy && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && mt == nil
                    ) {
                        vm.act("stor_bulk", body: ["bulk": text], refresh: ["stor_info", "history"], showDialog: false) { j in
                            vm.bulkReport = j
                            let bad = j.objs("bad_list").map { $0.optString("item") }.joined(separator: "\n")
                            text = bad
                        }
                    }
                }
            }
            .gmRise(3)
        }
    }
}

// MARK: - History & Wallet Screens

struct HistoryScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var seg: Int = 0
    @State private var appealForId: Int? = nil
    @State private var appealMsg: String = ""
    @State private var proofURL: String? = nil

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["history"]

        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HeroView(icon: "clock.arrow.circlepath", title: "Riwayat", sub: "Semua riwayat setoran dan penarikan saldo kamu.", tile: GM.tileIndigo(dark))
                        .gmRise(0)
                    SegmentedView(options: ["Setoran Gmail", "Penarikan"], selected: $seg)
                        .gmRise(1)

                    if let d = d {
                        Group {
                            if seg == 0 {
                                let subs = d.objs("submissions")
                                if subs.isEmpty {
                                    GCard { EmptyStateView(icon: "envelope.fill", text: "Belum ada riwayat setoran.") }
                                        .gmRise(2)
                                } else {
                                    ForEach(Array(subs.enumerated()), id: \.offset) { idx, r in
                                        GCard {
                                            VStack(alignment: .leading, spacing: 6) {
                                                SubmissionRowView(email: r.optString("email"), time: r.optString("time"), status: r.optString("status"))
                                                if let reason = r.str("reason"), !reason.isEmpty {
                                                    Text("Alasan: \(reason)")
                                                        .font(GMFontLoader.shared.font(12))
                                                        .foregroundColor(GM.rose(dark))
                                                        .padding(.top, 2)
                                                }
                                                if let appeal = r.str("appeal"), !appeal.isEmpty {
                                                    Text("Banding: \(appeal)")
                                                        .font(GMFontLoader.shared.font(12))
                                                        .foregroundColor(GM.tileAmber(dark).fg)
                                                }
                                                if r.optBool("can_appeal") {
                                                    Button("Ajukan banding") {
                                                        appealMsg = ""
                                                        withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) {
                                                            appealForId = r.optInt("id")
                                                        }
                                                    }
                                                    .font(GMFontLoader.shared.font(13, weight: .bold))
                                                    .foregroundColor(GM.brand(dark))
                                                    .padding(.top, 4)
                                                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                                                }
                                            }
                                        }
                                        .gmRise(min(idx, 6))
                                    }
                                }
                            } else {
                                let wds = d.objs("withdrawals")
                                if wds.isEmpty {
                                    GCard { EmptyStateView(icon: "banknote.fill", text: "Belum ada penarikan.") }
                                        .gmRise(2)
                                } else {
                                    ForEach(Array(wds.enumerated()), id: \.offset) { idx, r in
                                        GCard {
                                            VStack(alignment: .leading, spacing: 6) {
                                                HStack(spacing: 12) {
                                                    TileView(icon: "banknote.fill", tile: GM.tileGreen(dark), size: 40)
                                                    VStack(alignment: .leading, spacing: 2) {
                                                        Text(r.optString("method"))
                                                            .font(GMFontLoader.shared.font(15, weight: .bold))
                                                            .foregroundColor(GM.ink(dark))
                                                        if !r.optString("account_name").isEmpty {
                                                            Text("a.n. \(r.optString("account_name"))")
                                                                .font(GMFontLoader.shared.font(12))
                                                                .foregroundColor(GM.ink2(dark))
                                                        }
                                                        Text(r.optString("account"))
                                                            .font(.system(size: 12, design: .monospaced))
                                                            .foregroundColor(GM.ink2(dark))
                                                        Text(r.optString("time"))
                                                            .font(GMFontLoader.shared.font(11))
                                                            .foregroundColor(GM.mute(dark))
                                                    }
                                                    Spacer()
                                                    VStack(alignment: .trailing, spacing: 4) {
                                                        Text(formatRp(r.optInt64("amount")))
                                                            .font(GMFontLoader.shared.font(15, weight: .heavy))
                                                            .monospacedDigit()
                                                            .foregroundColor(GM.ink(dark))
                                                        StatusPill(status: r.optString("status"))
                                                    }
                                                }
                                                if let reason = r.str("reason"), !reason.isEmpty {
                                                    Text("Alasan: \(reason)")
                                                        .font(GMFontLoader.shared.font(12))
                                                        .foregroundColor(GM.rose(dark))
                                                }
                                                if let u = r.str("proof_url"), !u.isEmpty {
                                                    Button("Lihat bukti transfer") {
                                                        withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) {
                                                            proofURL = u
                                                        }
                                                    }
                                                    .font(GMFontLoader.shared.font(13, weight: .bold))
                                                    .foregroundColor(GM.brand(dark))
                                                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                                                }
                                            }
                                        }
                                        .gmRise(min(idx, 6))
                                    }
                                }
                            }
                        }
                        .animation(.easeInOut(duration: 0.22), value: seg)
                    } else {
                        SkeletonList(count: 4)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .padding(.bottom, 12)
            }
            .gmLuxAmbient(dark: dark)

            if let id = appealForId {
                Color.black.opacity(0.5).ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeOut(duration: 0.2)) { appealForId = nil }
                    }
                    .transition(.opacity)
                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ajukan banding")
                            .font(GMFontLoader.shared.font(18, weight: .heavy))
                            .foregroundColor(GM.ink(dark))
                        Text("Jelaskan kenapa setoran ini seharusnya diterima.")
                            .font(GMFontLoader.shared.font(13))
                            .foregroundColor(GM.mute(dark))
                        GField(
                            text: Binding(
                                get: { appealMsg },
                                set: { appealMsg = String($0.prefix(300)) }
                            ),
                            label: "Alasan banding",
                            multiline: true
                        )
                        GButton(
                            text: "Kirim banding",
                            enabled: !vm.busy && appealMsg.trimmingCharacters(in: .whitespacesAndNewlines).count >= 5
                        ) {
                            vm.act("appeal", body: ["id": id, "message": appealMsg], refresh: ["history"], successTitle: "Banding terkirim") { _ in
                                withAnimation(.easeOut(duration: 0.2)) { appealForId = nil }
                            }
                        }
                        Button("Batal") {
                            GMHaptic.selection()
                            withAnimation(.easeOut(duration: 0.2)) { appealForId = nil }
                        }
                        .font(GMFontLoader.shared.font(14, weight: .semibold))
                        .foregroundColor(GM.mute(dark))
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(24)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            if let pUrl = proofURL {
                Color.black.opacity(0.6).ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeOut(duration: 0.2)) { proofURL = nil }
                    }
                    .transition(.opacity)
                VStack(spacing: 10) {
                    AuthAsyncImage(urlString: pUrl, token: vm.authToken(), fallbackText: "Bukti", contentMode: .fit)
                        .frame(maxHeight: 420)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Button("Tutup") {
                        GMHaptic.selection()
                        withAnimation(.easeOut(duration: 0.2)) { proofURL = nil }
                    }
                    .font(GMFontLoader.shared.font(15, weight: .bold))
                    .foregroundColor(GM.brand(dark))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .padding(14)
                .background(GM.card(dark))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: Color.black.opacity(0.28), radius: 26, x: 0, y: 12)
                .padding(24)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.8), value: appealForId != nil)
        .animation(.spring(response: 0.34, dampingFraction: 0.8), value: proofURL != nil)
    }
}

struct WalletScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var showWd: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["wallet"]

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let d = d {
                    let bal = d.optInt64("balance")
                    let minWd = d.optInt64("min_withdraw")
                    let held = d.optInt64("held")
                    let kurang = max(0, minWd - bal)

                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: Lux.nightColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .gmAuroraSheen()
                            .overlay(
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.08))
                                        .frame(width: 210, height: 210)
                                        .offset(x: 130, y: -70)
                                    Circle()
                                        .fill(Color.white.opacity(0.06))
                                        .frame(width: 140, height: 140)
                                        .offset(x: -130, y: 75)
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color(hex: 0xF6D06F).opacity(0.85), Color.white.opacity(0.08), Color(hex: 0xF6D06F).opacity(0.55)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.2
                                    )
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text("SALDO UTAMA")
                                .font(.system(size: 11, weight: .heavy))
                                .tracking(2.0)
                                .foregroundColor(Color(hex: 0xF6D06F))
                            AnimatedCurrencyText(target: bal)
                                .font(GMFontLoader.shared.font(34, weight: .heavy))
                                .foregroundColor(.white)
                            let note = d.optString("note")
                            if !note.isEmpty {
                                Text("Proses penarikan: \(note)")
                                    .font(GMFontLoader.shared.font(12))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                        }
                        .padding(20)
                    }
                    .shadow(color: GM.brand(dark).opacity(0.42), radius: 18, x: 0, y: 10)
                    .gmRise(0)

                    if let em = d.str("emergency"), !em.isEmpty {
                        NoticeView(text: em, tile: GM.tileRose(dark), icon: "exclamationmark.triangle.fill")
                            .gmRise(1)
                    }

                    GCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionTitle(text: "Status penarikan")
                            if kurang > 0 {
                                AnimBar(progress: minWd > 0 ? Double(bal) / Double(minWd) : 1.0)
                                Text("Kurang \(formatRp(kurang)) lagi untuk bisa tarik saldo (minimal \(formatRp(minWd))).")
                                    .font(GMFontLoader.shared.font(13))
                                    .foregroundColor(GM.ink2(dark))
                            } else {
                                Text("Saldo sudah memenuhi minimal penarikan \(formatRp(minWd)).")
                                    .font(GMFontLoader.shared.font(13))
                                    .foregroundColor(GM.ink2(dark))
                                if held > 0 {
                                    NoticeView(
                                        text: "\(formatRp(held)) masih ditahan \(d.optInt("hold_hours")) jam setelah setoran disetujui.",
                                        tile: GM.tileAmber(dark)
                                    )
                                }
                                GButton(text: "Tarik Saldo", color: GM.green(dark)) { showWd = true }
                                    .padding(.top, 4)
                            }
                        }
                    }
                    .gmRise(1)

                    let refBal = d.optInt64("ref_balance")
                    if refBal > 0 {
                        GCard {
                            HStack(spacing: 12) {
                                TileView(icon: "gift.fill", tile: GM.tileViolet(dark))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Saldo referral belum diklaim")
                                        .font(GMFontLoader.shared.font(12))
                                        .foregroundColor(GM.mute(dark))
                                    AnimatedCurrencyText(target: refBal)
                                        .font(GMFontLoader.shared.font(18, weight: .heavy))
                                        .foregroundColor(GM.ink(dark))
                                }
                                Spacer()
                                Button("Klaim") { vm.open(.referral) }
                                    .font(GMFontLoader.shared.font(13, weight: .bold))
                                    .foregroundColor(GM.tileViolet(dark).fg)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(GM.tileViolet(dark).bg)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                            }
                        }
                        .gmRise(2)
                    }

                    GCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(text: "Mutasi saldo")
                            let tx = d.objs("transactions")
                            if tx.isEmpty {
                                EmptyStateView(icon: "doc.text.fill", text: "Belum ada mutasi saldo.")
                            } else {
                                ForEach(Array(tx.enumerated()), id: \.offset) { idx, t in
                                    let amt = t.optInt64("amount")
                                    let pair: (String, GMTile) = {
                                        switch t.optString("type") {
                                        case "deposit": return ("arrow.down.circle.fill", GM.tileGreen(dark))
                                        case "withdrawal": return ("arrow.up.circle.fill", GM.tileRose(dark))
                                        case "referral_claim": return ("gift.fill", GM.tileViolet(dark))
                                        case "refund": return ("arrow.uturn.backward.circle.fill", GM.tileAmber(dark))
                                        default: return ("circle.fill", GM.tileSlate(dark))
                                        }
                                    }()
                                    HStack(spacing: 12) {
                                        TileView(icon: pair.0, tile: pair.1, size: 40)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(t.optString("detail"))
                                                .font(GMFontLoader.shared.font(14, weight: .semibold))
                                                .foregroundColor(GM.ink(dark))
                                            Text(t.optString("time"))
                                                .font(GMFontLoader.shared.font(11))
                                                .foregroundColor(GM.mute(dark))
                                        }
                                        Spacer()
                                        Text((amt >= 0 ? "+" : "−") + formatRp(abs(amt)))
                                            .font(GMFontLoader.shared.font(14, weight: .heavy))
                                            .monospacedDigit()
                                            .foregroundColor(amt >= 0 ? GM.green(dark) : GM.rose(dark))
                                    }
                                    .gmRise(min(idx, 6))
                                }
                            }
                        }
                    }
                    .gmRise(3)
                } else {
                    SkeletonBlock(height: 130).gmRise(0)
                    SkeletonBlock(height: 120).gmRise(1)
                    SkeletonList(count: 3, height: 64)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .padding(.bottom, 12)
        }
        .gmLuxAmbient(dark: dark)
        .sheet(isPresented: $showWd) {
            if let d = d {
                WithdrawSheet(vm: vm, d: d) { showWd = false }
            }
        }
    }
}

private struct WithdrawSheet: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let d: JObj
    let onClose: () -> Void

    @State private var method: String = ""
    @State private var accountName: String = ""
    @State private var account: String = ""
    @State private var amount: String = ""

    var body: some View {
        let dark = scheme == .dark
        let methods = d.strs("methods")
        let avail = max(0, d.optInt64("balance") - d.optInt64("held"))
        let minWd = d.optInt64("min_withdraw")
        let amt = Int64(amount) ?? 0
        let canSubmit = !vm.busy
            && account.count >= 5
            && accountName.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
            && amt >= minWd
            && amt > 0
            && !method.isEmpty

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Bisa ditarik sekarang: \(formatRp(avail))")
                        .font(.system(size: 13))
                        .foregroundColor(GM.mute(dark))

                    GDropdownView(
                        selection: $method,
                        options: methods,
                        label: "Bank / e-wallet tujuan"
                    )

                    GField(
                        text: Binding(get: { accountName }, set: { accountName = String($0.prefix(100)) }),
                        label: "Atas nama (sesuai rekening / e-wallet)"
                    )
                    GField(
                        text: Binding(
                            get: { account },
                            set: { account = String($0.filter { $0.isNumber || $0 == "+" }.prefix(30)) }
                        ),
                        label: "Nomor rekening / e-wallet",
                        keyboard: .numberPad
                    )
                    GField(
                        text: Binding(
                            get: { amount },
                            set: { amount = String($0.filter(\.isNumber).prefix(12)) }
                        ),
                        label: "Nominal (Rp)",
                        keyboard: .numberPad
                    )
                    HStack(spacing: 8) {
                        ChoiceChip(text: "Minimal", selected: false) { amount = "\(minWd)" }
                        ChoiceChip(text: "Semua", selected: false) { amount = "\(avail)" }
                    }

                    GButton(text: "Ajukan Penarikan", enabled: canSubmit, color: GM.green(dark)) {
                        vm.act(
                            "withdraw",
                            body: [
                                "method": method,
                                "account": account,
                                "account_name": accountName.trimmingCharacters(in: .whitespacesAndNewlines),
                                "amount": amt
                            ],
                            refresh: ["wallet", "history"],
                            successTitle: "Penarikan diajukan"
                        ) { _ in onClose() }
                    }
                    .padding(.top, 6)
                }
                .padding(20)
            }
            .background(GM.bg(dark))
            .navigationTitle("Tarik Saldo")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Batal") { onClose() }
                }
            }
            .onAppear {
                if method.isEmpty { method = methods.first ?? "" }
            }
        }
    }
}

// MARK: - Profile Screen

struct ProfileScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    @State private var confirmLogout = false
    @State private var showViews = false
    @State private var showTheme = false
    @State private var pickedAvatar: PhotosPickerItem? = nil

    var body: some View {
        let dark = scheme == .dark
        let h = vm.home
        let u = h?.optObj("user")
        let role = u?.optString("role") ?? "member"
        let myViews = u?.strs("views") ?? []
        let authToken = vm.authToken()

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let u = u {
                    GCard {
                        HStack(spacing: 14) {
                            PhotosPicker(selection: $pickedAvatar, matching: .images) {
                                ZStack(alignment: .bottomTrailing) {
                                    AvatarView(name: u.optString("name"), url: u.str("avatar_url"), token: authToken, size: 64)
                                    ZStack {
                                        Circle().fill(GM.card(dark))
                                        Circle().fill(GM.brand(dark)).padding(2)
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 10))
                                            .foregroundColor(.white)
                                    }
                                    .frame(width: 24, height: 24)
                                    .shadow(color: GM.brand(dark).opacity(0.35), radius: 5, x: 0, y: 2)
                                }
                            }
                            .onChange(of: pickedAvatar) { item in
                                guard let item = item else { return }
                                GMHaptic.light()
                                Task {
                                    if let data = try? await item.loadTransferable(type: Data.self) {
                                        vm.upload(ep: "staff.php", action: "avatar", fields: [:], fileField: "avatar", imageData: data, successTitle: "Foto profil diperbarui")
                                    }
                                    pickedAvatar = nil
                                }
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(u.optString("name", "-"))
                                    .font(GMFontLoader.shared.font(18, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                                Text(u.optString("email"))
                                    .font(GMFontLoader.shared.font(13))
                                    .foregroundColor(GM.mute(dark))
                                Text(role.capitalized)
                                    .font(GMFontLoader.shared.font(12, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                            }
                            Spacer()
                        }
                    }
                    .gmRise(0)

                    if role != "member" {
                        NoticeView(
                            text: "Akun staf: buka Panel Staf (ikon perisai di atas) untuk ACC setoran, withdraw, live chat, dan kelola.",
                            tile: GM.tileBlue(dark)
                        )
                        .gmRise(1)
                    }
                } else {
                    SkeletonBlock(height: 100).gmRise(0)
                }

                GCard {
                    SectionTitle(text: "Menu")
                    Spacer().frame(height: 12)
                    let base: [MenuItem] = [
                        MenuItem(icon: "clock.arrow.circlepath", tile: GM.tileIndigo(dark), label: "Riwayat") { vm.selectTab(1) },
                        MenuItem(icon: "wallet.pass.fill", tile: GM.tileGreen(dark), label: "Dompet") { vm.selectTab(3) },
                        MenuItem(icon: "tag.fill", tile: GM.tileAmber(dark), label: "Harga") { vm.open(.harga) },
                        MenuItem(icon: "book.fill", tile: GM.tileSky(dark), label: "Rules") { vm.open(.rules) },
                        MenuItem(icon: "trophy.fill", tile: GM.tileRose(dark), label: "Leaderboard") { vm.open(.leaderboard) },
                        MenuItem(icon: "questionmark.circle.fill", tile: GM.tileTeal(dark), label: "FAQ") { vm.open(.faq) },
                        MenuItem(icon: "target", tile: GM.tileAmber(dark), label: "Misi") { vm.open(.misi) },
                        MenuItem(icon: "person.2.fill", tile: GM.tileViolet(dark), label: "Referral") { vm.open(.referral) },
                        MenuItem(icon: "calendar", tile: GM.tileGreen(dark), label: "Tarik Jadwal") { vm.open(.autoWd) },
                        MenuItem(icon: "envelope.badge.shield.half.filled", tile: GM.tileSky(dark), label: "Verifikasi") { vm.open(.verify) },
                        MenuItem(icon: "paperplane.fill", tile: GM.tileBlue(dark), label: "Telegram") { vm.open(.telegram) },
                        MenuItem(icon: "bell.fill", tile: GM.tileIndigo(dark), label: "Notifikasi") { vm.open(.notifs) }
                    ]
                    let roleItem: [MenuItem] = vm.isStaff
                        ? [MenuItem(icon: "shield.lefthalf.filled", tile: GM.tileIndigo(dark), label: "Panel Staf") { vm.open(.staff) }]
                        : [MenuItem(icon: "bubble.left.and.bubble.right.fill", tile: GM.tileBlue(dark), label: "Live Chat") { vm.open(.memberChat) }]
                    let extraItems: [MenuItem] = [
                        MenuItem(icon: "moon.fill", tile: GM.tileSlate(dark), label: "Tema") { showTheme = true }
                    ] + (myViews.count > 1 ? [
                        MenuItem(icon: "arrow.left.arrow.right", tile: GM.tileViolet(dark), label: "Tampilan") { showViews = true }
                    ] : [])

                    MenuGridView(items: base + roleItem + extraItems)
                }
                .gmRise(2)

                if let channel = h?.str("channel_url"), !channel.isEmpty {
                    GhostButton(text: "Buka Channel", color: GM.brand(dark)) {
                        if let u = URL(string: channel) { UIApplication.shared.open(u) }
                    }
                    .gmRise(3)
                }

                GhostButton(text: "Keluar", color: GM.rose(dark), borderColor: GM.rose(dark)) {
                    confirmLogout = true
                }
                .gmRise(4)

                Text("Versi \(GMConfig.versionName) (\(GMConfig.versionCode)) · BY: FAIZ_FAHMI_ID")
                    .font(GMFontLoader.shared.font(12))
                    .foregroundColor(GM.mute(dark))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .padding(.bottom, 12)
        }
        .gmLuxAmbient(dark: dark)
        .confirmationDialog("Tema", isPresented: $showTheme, titleVisibility: .visible) {
            Button("Otomatis (ikut sistem)") { vm.setTheme("auto") }
            Button("Gelap") { vm.setTheme("dark") }
            Button("Terang") { vm.setTheme("light") }
            Button("Tutup", role: .cancel) {}
        }
        .confirmationDialog("Ganti Tampilan", isPresented: $showViews, titleVisibility: .visible) {
            ForEach(myViews, id: \.self) { v in
                Button(v.capitalized + (v == role ? " ✓" : "")) {
                    if v != role { vm.switchView(v) }
                }
            }
            Button("Tutup", role: .cancel) {}
        } message: {
            Text("Menu dan fitur mengikuti tampilan yang dipilih, sama seperti di website.")
        }
        .alert("Keluar dari akun?", isPresented: $confirmLogout) {
            Button("Keluar", role: .destructive) { vm.logout() }
            Button("Batal", role: .cancel) {}
        } message: {
            Text("Kamu perlu masuk lagi untuk memakai aplikasi.")
        }
    }
}


// MARK: - Member Sub-Screens

private enum GMShareCardRenderer {
    static func render(name: String, code: String, link: String) -> UIImage {
        let size = CGSize(width: 800, height: 440)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let colors = [
                UIColor(red: 0.227, green: 0.388, blue: 0.910, alpha: 1).cgColor,
                UIColor(red: 0.545, green: 0.361, blue: 0.965, alpha: 1).cgColor
            ] as CFArray
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                cg.drawLinearGradient(grad, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            }

            cg.setFillColor(UIColor.white.withAlphaComponent(0.12).cgColor)
            cg.fillEllipse(in: CGRect(x: 550, y: -90, width: 300, height: 300))
            cg.fillEllipse(in: CGRect(x: -40, y: 300, width: 240, height: 240))

            let brandAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 26, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            NSString(string: "Glitch Mail").draw(at: CGPoint(x: 50, y: 42), withAttributes: brandAttrs)

            let heroAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 52, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            NSString(string: "Setor Gmail,").draw(at: CGPoint(x: 50, y: 110), withAttributes: heroAttrs)
            NSString(string: "dapat saldo!").draw(at: CGPoint(x: 50, y: 172), withAttributes: heroAttrs)

            let displayName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Sahabat Glitch Mail" : String(name.prefix(28))
            let subAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .medium),
                .foregroundColor: UIColor.white.withAlphaComponent(0.95)
            ]
            NSString(string: "Diundang oleh \(displayName)").draw(at: CGPoint(x: 50, y: 248), withAttributes: subAttrs)

            let boxRect = CGRect(x: 50, y: 310, width: 700, height: 86)
            let boxPath = UIBezierPath(roundedRect: boxRect, cornerRadius: 22)
            cg.setFillColor(UIColor.white.cgColor)
            cg.addPath(boxPath.cgPath)
            cg.fillPath()

            let ink = UIColor(red: 0.169, green: 0.227, blue: 0.561, alpha: 1)
            let codeAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                .foregroundColor: ink
            ]
            NSString(string: "Kode: \(code.isEmpty ? "GLITCH" : code)").draw(at: CGPoint(x: 76, y: 322), withAttributes: codeAttrs)

            let shownLink = link.count > 52 ? String(link.prefix(50)) + "…" : link
            let linkAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 19, weight: .medium),
                .foregroundColor: ink
            ]
            NSString(string: shownLink).draw(at: CGPoint(x: 76, y: 354), withAttributes: linkAttrs)
        }
    }
}

@MainActor
private final class GMPhotoSaver: NSObject {
    static let shared = GMPhotoSaver()
    private var completion: (@MainActor (Bool) -> Void)?

    func save(_ image: UIImage, completion: @escaping @MainActor (Bool) -> Void) {
        self.completion = completion
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(done(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc nonisolated private func done(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeMutableRawPointer?) {
        let ok = (error == nil)
        Task { @MainActor [weak self] in
            self?.completion?(ok)
            self?.completion = nil
        }
    }
}

private struct GiftHeroView: View {
    @Environment(\.colorScheme) private var scheme
    let pct: Int
    @State private var startDate = Date()

    var body: some View {
        let dark = scheme == .dark
        let vio = GM.violet(dark)
        VStack(spacing: 12) {
            ZStack {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
                    let elapsed = tl.date.timeIntervalSince(startDate)
                    let p1 = elapsed.truncatingRemainder(dividingBy: 2.8) / 2.8
                    let p2 = (elapsed + 1.4).truncatingRemainder(dividingBy: 2.8) / 2.8
                    let tw1 = 0.25 + 0.75 * abs(sin(elapsed * Double.pi / 0.8))
                    let tw2 = 0.25 + 0.75 * abs(sin((elapsed + 0.5) * Double.pi / 0.9))

                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(vio.opacity(max(0, 1.0 - p1) * 0.45), lineWidth: 2)
                            .frame(width: 62, height: 62)
                            .scaleEffect(CGFloat(1.0 + p1 * 1.1))

                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(GM.brand(dark).opacity(max(0, 1.0 - p2) * 0.40), lineWidth: 2)
                            .frame(width: 62, height: 62)
                            .scaleEffect(CGFloat(1.0 + p2 * 1.1))

                        Image(systemName: "sparkle")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color(hex: 0xF59E0B).opacity(tw1))
                            .offset(x: -50, y: -32)
                        Image(systemName: "sparkle")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(GM.brand(dark).opacity(tw2))
                            .offset(x: 52, y: -26)
                        Image(systemName: "sparkle")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(vio.opacity(tw1))
                            .offset(x: -54, y: 24)
                        Image(systemName: "sparkle")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color(hex: 0xF59E0B).opacity(tw2))
                            .offset(x: 48, y: 28)

                        TileView(icon: "gift.fill", tile: GM.tileViolet(dark), size: 62)
                            .rotationEffect(.degrees(sin(elapsed * Double.pi / 1.4) * 5.0))
                            .offset(y: CGFloat(-4.0 + 4.0 * cos(elapsed * Double.pi / 1.4)))
                    }
                }
            }
            .frame(height: 118)
            .frame(maxWidth: .infinity)

            Text("PROGRAM REFERRAL REWARD")
                .font(.system(size: 11, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(GM.vioLabel)

            Text("Dapatkan \(pct)% Bonus dari\nSetoran Pertama Teman!")
                .font(GMFontLoader.shared.font(22, weight: .heavy))
                .foregroundColor(GM.ink(dark))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .onAppear { startDate = Date() }
    }
}

private struct StepCardView: View {
    @Environment(\.colorScheme) private var scheme
    let n: Int
    let title: String
    let text: String

    var body: some View {
        let dark = scheme == .dark
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x3A63E8), Color(hex: 0x8B5CF6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text("\(n)")
                    .font(GMFontLoader.shared.font(14, weight: .heavy))
                    .foregroundColor(.white)
            }
            .frame(width: 30, height: 30)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(GMFontLoader.shared.font(15, weight: .bold))
                    .foregroundColor(GM.ink(dark))
                Text(text)
                    .font(GMFontLoader.shared.font(13))
                    .foregroundColor(GM.ink2(dark))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(GM.soft(dark))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(GM.stepLine(dark), lineWidth: 1.5)
        )
    }
}

private struct RefBoxView<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    var vio: Bool = false
    let content: Content

    init(title: String, vio: Bool = false, @ViewBuilder content: () -> Content) {
        self.title = title
        self.vio = vio
        self.content = content()
    }

    var body: some View {
        let dark = scheme == .dark
        VStack(spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold))
                .tracking(0.8)
                .foregroundColor(GM.mute(dark))
                .multilineTextAlignment(.center)
            content
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(vio ? GM.vioSoft(dark) : GM.soft(dark))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(vio ? GM.vioLine(dark) : GM.softLine(dark), lineWidth: 1.5)
        )
    }
}

private struct ActionPillButton: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let label: String
    var gradient: [Color]? = nil
    var foreground: Color? = nil
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let fg = foreground ?? GM.ink(dark)
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                Text(label)
                    .font(GMFontLoader.shared.font(13, weight: .bold))
                    .lineLimit(1)
            }
            .foregroundColor(fg)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(
                Group {
                    if let g = gradient {
                        LinearGradient(colors: g, startPoint: .leading, endPoint: .trailing)
                    } else {
                        GM.card(dark)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(gradient == nil ? GM.line(dark) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
    }
}

struct ReferralScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var shareItems: [Any]? = nil
    @State private var copied = false

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["referral"]
        let userName = vm.home?.optObj("user")?.optString("name") ?? ""

        SubScaffold(title: "Referral", onBack: onBack) {
            if let d = d {
                let pct = d.optInt("percent")
                let ref = d.optInt64("ref_balance")
                let link = d.optString("link")
                let shareMsg = d.optString("share_text").isEmpty ? link : d.optString("share_text")
                let cardImage = GMShareCardRenderer.render(name: userName, code: d.optString("code"), link: link)
                let minDep = d.optInt("min_deposits", 1)
                let minAge = d.optInt("min_age_days")
                let dailyMax = d.optInt("daily_max")
                let paid = d.optInt("paid")

                VStack(alignment: .leading, spacing: 0) {
                    GiftHeroView(pct: pct)
                        .gmRise(0)

                    Spacer().frame(height: 16)
                    StepCardView(n: 1, title: "Bagikan Link", text: "Undang teman lewat link referral kamu.")
                        .gmRise(1)
                    Spacer().frame(height: 12)
                    StepCardView(
                        n: 2,
                        title: "Teman Stor Gmail",
                        text: "Teman daftar & mengirim stor Gmail sampai \(minDep) setoran di-ACC" + (minAge > 0 ? " (akun minimal \(minAge) hari)." : ".")
                    )
                    .gmRise(2)
                    Spacer().frame(height: 12)
                    StepCardView(
                        n: 3,
                        title: "Bonus Otomatis",
                        text: "\(pct)% hasil stor teman masuk ke saldo referral kamu (sekali per teman, setelah syarat terpenuhi). Stor selanjutnya milik teman 100%."
                    )
                    .gmRise(3)

                    Text(
                        "Bonus tidak diberikan untuk akun ganda: perangkat, jaringan/IP, atau email yang sama dengan pengundang atau teman lain."
                            + (dailyMax > 0 ? " Maksimal \(dailyMax) bonus per 24 jam." : "")
                    )
                    .font(GMFontLoader.shared.font(12))
                    .foregroundColor(GM.mute(dark))
                    .padding(.top, 10)

                    Spacer().frame(height: 22)
                    RefBoxView(title: "Saldo referral (belum diklaim)") {
                        AnimatedCurrencyText(target: ref)
                            .font(GMFontLoader.shared.font(34, weight: .heavy))
                            .foregroundColor(GM.ink(dark))
                        Text("Klaim untuk masukkan ke saldo utama, baru bisa ditarik ke e-wallet.")
                            .font(GMFontLoader.shared.font(13))
                            .foregroundColor(GM.mute(dark))
                            .multilineTextAlignment(.center)
                        GButton(
                            text: "Klaim ke Saldo Utama",
                            enabled: ref > 0 && !vm.busy,
                            color: GM.violet(dark)
                        ) {
                            vm.act("claim_referral", refresh: ["referral", "wallet"], successTitle: "Bonus diklaim")
                        }
                        .padding(.top, 8)
                    }
                    .gmRise(4)

                    Spacer().frame(height: 20)
                    RefBoxView(title: "Total bonus referral (sepanjang waktu)", vio: true) {
                        AnimatedCurrencyText(target: d.optInt64("total"))
                            .font(GMFontLoader.shared.font(27, weight: .heavy))
                            .foregroundColor(GM.violet(dark))
                        Text(paid > 0 ? "\(paid) teman sudah memberi bonus." : "Belum ada teman yang menyetor.")
                            .font(GMFontLoader.shared.font(13))
                            .foregroundColor(GM.mute(dark))
                            .multilineTextAlignment(.center)
                    }
                    .gmRise(5)

                    Spacer().frame(height: 24)
                    SectionTitle(text: "Link referral anda")
                        .gmRise(6)
                    Spacer().frame(height: 10)
                    HStack(spacing: 10) {
                        Text(link)
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(GM.violet(dark))
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .padding(.horizontal, 14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 48)
                            .background(GM.card(dark))
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .stroke(GM.line(dark), lineWidth: 1.5)
                            )

                        Button(action: {
                            copyToClipboard(link, vm: vm)
                            copied = true
                            Task {
                                try? await Task.sleep(nanoseconds: 1_600_000_000)
                                copied = false
                            }
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: copied ? "checkmark" : "doc.on.doc.fill")
                                    .font(.system(size: 13, weight: .bold))
                                Text(copied ? "Tersalin" : "Salin")
                                    .font(GMFontLoader.shared.font(13, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 48)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: 0x3A63E8), Color(hex: 0x8B5CF6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(GMPressableStyle(scale: 0.94, haptic: false))
                    }
                    .gmRise(6)

                    Spacer().frame(height: 24)
                    SectionTitle(text: "Kartu bagikan")
                        .gmRise(7)
                    Spacer().frame(height: 10)
                    Image(uiImage: cardImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .gmShineOnce(delay: 0.9, duration: 1.3)
                        .shadow(color: GM.cardShadow(dark), radius: 10, x: 0, y: 4)
                        .gmRise(7)

                    Spacer().frame(height: 12)
                    HStack(spacing: 10) {
                        ActionPillButton(
                            icon: "bubble.left.fill",
                            label: "WhatsApp",
                            gradient: [Color(hex: 0x10B981), Color(hex: 0x059669)],
                            foreground: .white
                        ) {
                            let q = shareMsg.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                            if let u = URL(string: "https://wa.me/?text=\(q)") {
                                UIApplication.shared.open(u)
                            }
                        }
                        ActionPillButton(
                            icon: "paperplane.fill",
                            label: "Telegram",
                            gradient: [Color(hex: 0x2B7DF2), Color(hex: 0x4B47DC)],
                            foreground: .white
                        ) {
                            let uEnc = link.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                            let tEnc = "Ayo gabung Glitch Mail, setor Gmail dapat saldo!".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                            if let u = URL(string: "https://t.me/share/url?url=\(uEnc)&text=\(tEnc)") {
                                UIApplication.shared.open(u)
                            }
                        }
                    }
                    .gmRise(8)

                    Spacer().frame(height: 10)
                    HStack(spacing: 10) {
                        ActionPillButton(icon: "square.and.arrow.up", label: "Bagikan") {
                            shareItems = [cardImage, shareMsg]
                        }
                        ActionPillButton(icon: "arrow.down.circle.fill", label: "Unduh gambar") {
                            GMPhotoSaver.shared.save(cardImage) { ok in
                                if ok {
                                    GMHaptic.notify(true)
                                    vm.showToast("Gambar disimpan di Galeri Foto.")
                                } else {
                                    shareItems = [cardImage, shareMsg]
                                }
                            }
                        }
                    }
                    .gmRise(8)

                    Spacer().frame(height: 24)
                    SectionTitle(text: "Daftar undangan teman")
                        .gmRise(9)
                    Spacer().frame(height: 10)
                    let friends = d.objs("friends")
                    if friends.isEmpty {
                        Text("Belum ada teman bergabung.")
                            .font(GMFontLoader.shared.font(13.5).italic())
                            .foregroundColor(GM.mute(dark))
                            .frame(maxWidth: .infinity)
                            .padding(22)
                            .background(GM.soft(dark))
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .stroke(GM.softLine(dark), lineWidth: 1.5)
                            )
                    } else {
                        ForEach(Array(friends.enumerated()), id: \.offset) { idx, f in
                            if idx > 0 {
                                Rectangle().fill(GM.line(dark)).frame(height: 1)
                            }
                            HStack(spacing: 14) {
                                AvatarView(name: f.optString("name"), url: nil, token: vm.authToken(), size: 44)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(f.optString("name"))
                                        .font(GMFontLoader.shared.font(14, weight: .heavy))
                                        .foregroundColor(GM.ink(dark))
                                    Text("Bergabung \(f.optString("joined"))")
                                        .font(GMFontLoader.shared.font(11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                Spacer()
                                if f.isNull("bonus") {
                                    let statusLabel = f.optInt("acc") > 0 ? "Menunggu syarat" : "Belum stor"
                                    Text(statusLabel)
                                        .font(GMFontLoader.shared.font(12, weight: .bold))
                                        .foregroundColor(GM.tileAmber(dark).fg)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 5)
                                        .background(GM.tileAmber(dark).bg)
                                        .clipShape(Capsule())
                                } else {
                                    Text("+\(formatRp(f.optInt64("bonus")))")
                                        .font(GMFontLoader.shared.font(12, weight: .bold))
                                        .monospacedDigit()
                                        .foregroundColor(GM.tileGreen(dark).fg)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 5)
                                        .background(GM.tileGreen(dark).bg)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.vertical, 12)
                            .gmRise(min(idx, 5))
                        }
                    }
                }
                .padding(18)
                .background(GM.card(dark))
                .gmAuroraSheen(GM.violet(dark).opacity(0.10), GM.brand(dark).opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(GM.line(dark), lineWidth: 1)
                )
            } else {
                SkeletonBlock(height: 230).gmRise(0)
                SkeletonBlock(height: 120).gmRise(1)
                SkeletonBlock(height: 150).gmRise(2)
            }
        }
        .sheet(isPresented: Binding(
            get: { shareItems != nil },
            set: { if !$0 { shareItems = nil } }
        )) {
            if let items = shareItems {
                ShareSheet(items: items)
            }
        }
    }
}

struct LeaderboardScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var idx: Int = 1
    private let keys = ["week", "month", "all"]

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["leaderboard"]

        SubScaffold(title: "Leaderboard", onBack: onBack) {
            HeroView(icon: "trophy.fill", title: "Leaderboard", sub: "Penyetor dan referrer terbaik Glitch Mail.", tile: GM.tileRose(dark))
                .gmRise(0)

            SegmentedView(options: ["Mingguan", "Bulanan", "Semua waktu"], selected: $idx)
                .gmRise(1)
                .onChange(of: idx) { newIdx in
                    vm.load("leaderboard", extra: "&p=\(keys[newIdx])")
                }

            if let d = d {
                let rw = d.int64s("reward")
                if rw.count >= 3 {
                    NoticeView(
                        text: "Hadiah: juara 1 \(formatRp(rw[0])), juara 2 \(formatRp(rw[1])), juara 3 \(formatRp(rw[2])). Dibayar Owner ke saldo setelah periode berakhir.",
                        tile: GM.tileAmber(dark),
                        icon: "gift.fill"
                    )
                    .gmRise(1)
                }

                let top = d.objs("top")
                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Top Penyetor Gmail")
                        Text(d.optString("period_note"))
                            .font(GMFontLoader.shared.font(12))
                            .foregroundColor(GM.mute(dark))

                        if top.isEmpty {
                            EmptyStateView(icon: "trophy.fill", text: "Belum ada setoran disetujui pada periode ini.")
                        } else {
                            if top.count >= 3 {
                                LeaderboardPodium(top: Array(top.prefix(3)), token: vm.authToken())
                                    .padding(.vertical, 6)
                            }
                            let rest = top.count >= 3 ? Array(top.dropFirst(3)) : top
                            ForEach(Array(rest.enumerated()), id: \.offset) { rowIdx, r in
                                RankRowView(
                                    rank: r.optInt("rank"),
                                    name: r.optString("name"),
                                    avatar: r.str("avatar_url"),
                                    token: vm.authToken(),
                                    sub: "\(r.optInt("count")) setoran",
                                    me: r.optBool("me"),
                                    level: r.str("level")
                                )
                                .gmRise(min(rowIdx, 6))
                            }
                        }
                    }
                }
                .gmRise(2)

                let refs = d.objs("referrers")
                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Top Referrer")
                        if refs.isEmpty {
                            EmptyStateView(icon: "person.2.fill", text: "Belum ada referrer.")
                        } else {
                            ForEach(Array(refs.enumerated()), id: \.offset) { rowIdx, r in
                                RankRowView(
                                    rank: r.optInt("rank"),
                                    name: r.optString("name"),
                                    avatar: r.str("avatar_url"),
                                    token: vm.authToken(),
                                    sub: "\(formatRp(r.optInt64("total"))) · \(r.optInt("friends")) teman",
                                    me: r.optBool("me"),
                                    level: nil
                                )
                                .gmRise(min(rowIdx, 6))
                            }
                        }
                    }
                }
                .gmRise(3)
            } else {
                SkeletonList(count: 4, height: 70)
            }
        }
    }
}

private struct LeaderboardPodium: View {
    @Environment(\.colorScheme) private var scheme
    let top: [JObj]
    let token: String?
    @State private var risen: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let order = [top[1], top[0], top[2]]
        let heights: [CGFloat] = [74, 108, 56]
        let grads: [LinearGradient] = [GM.podiumSilver, GM.podiumGold, GM.podiumBronze]

        HStack(alignment: .bottom, spacing: 10) {
            ForEach(0..<3, id: \.self) { i in
                let r = order[i]
                VStack(spacing: 5) {
                    if i == 1 {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: 0xF59E0B))
                            .offset(y: risen ? 0 : 6)
                            .opacity(risen ? 1 : 0)
                            .animation(.spring(response: 0.55, dampingFraction: 0.65).delay(0.24), value: risen)
                    }

                    AvatarView(name: r.optString("name"), url: r.str("avatar_url"), token: token, size: i == 1 ? 58 : 46)
                        .overlay(
                            RoundedRectangle(cornerRadius: (i == 1 ? 58 : 46) / 3, style: .continuous)
                                .stroke(i == 1 ? Color(hex: 0xF59E0B) : Color.clear, lineWidth: i == 1 ? 2.5 : 0)
                        )
                        .shadow(color: i == 1 ? Color(hex: 0xF59E0B).opacity(0.35) : Color.clear, radius: 8, x: 0, y: 3)

                    Text(r.optString("name"))
                        .font(GMFontLoader.shared.font(12, weight: .bold))
                        .foregroundColor(GM.ink(dark))
                        .lineLimit(1)
                    HStack(spacing: 3) {
                        AnimatedIntText(target: Int64(r.optInt("count")))
                        Text("setoran")
                    }
                    .font(GMFontLoader.shared.font(11))
                    .foregroundColor(GM.mute(dark))

                    ZStack(alignment: .bottom) {
                        Color.clear.frame(height: heights[i])
                        ZStack(alignment: .top) {
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .fill(grads[i])
                                .overlay(
                                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .stroke(Color.white.opacity(0.32), lineWidth: 1)
                                )
                            Text("\(r.optInt("rank"))")
                                .font(GMFontLoader.shared.font(22, weight: .heavy))
                                .foregroundColor(.white)
                                .padding(.top, 8)
                        }
                        .frame(height: risen ? heights[i] : 14)
                        .animation(.spring(response: 0.68, dampingFraction: 0.76).delay(Double(i) * 0.12), value: risen)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            risen = true
        }
    }
}

private struct RankRowView: View {
    @Environment(\.colorScheme) private var scheme
    let rank: Int
    let name: String
    let avatar: String?
    let token: String?
    let sub: String
    let me: Bool
    let level: String?

    var body: some View {
        let dark = scheme == .dark
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(GMFontLoader.shared.font(14, weight: .heavy))
                .monospacedDigit()
                .foregroundColor(GM.mute(dark))
                .frame(width: 26)
            AvatarView(name: name, url: avatar, token: token, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(name + (me ? "  (kamu)" : ""))
                    .font(GMFontLoader.shared.font(14, weight: .bold))
                    .foregroundColor(GM.ink(dark))
                let parts = [level, sub].compactMap { $0 }.filter { !$0.isEmpty }
                Text(parts.joined(separator: " · "))
                    .font(GMFontLoader.shared.font(11))
                    .foregroundColor(GM.mute(dark))
            }
            Spacer()
        }
        .padding(8)
        .background(me ? GM.tileBlue(dark).bg : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct HargaScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["harga"]

        SubScaffold(title: "Harga", onBack: onBack) {
            if let d = d {
                GCard {
                    VStack(spacing: 8) {
                        TileView(icon: "tag.fill", tile: GM.tileAmber(dark), size: 62)
                            .shadow(color: GM.tileAmber(dark).fg.opacity(dark ? 0.35 : 0.2), radius: 12, x: 0, y: 5)
                        Text("HARGA PER AKUN" + (d.optBool("level_on") ? " · LEVEL \(d.optString("level_name").uppercased())" : ""))
                            .font(GMFontLoader.shared.font(12, weight: .bold))
                            .foregroundColor(GM.mute(dark))
                        AnimatedCurrencyText(target: d.optInt64("price"))
                            .font(GMFontLoader.shared.font(36, weight: .heavy))
                            .foregroundColor(GM.brand(dark))
                        Text("Berapa pun jumlah setoranmu")
                            .font(GMFontLoader.shared.font(12))
                            .foregroundColor(GM.mute(dark))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 12)

                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(d.objs("tiers").enumerated()), id: \.offset) { _, t in
                            FactRowView(text: "\(t.optString("name")): \(t.optInt("at")) setoran disetujui → harga +\(t.optInt("pct"))%")
                        }
                        FactRowView(text: "Saldo bertambah otomatis setelah setoran di-ACC.")
                        FactRowView(text: "Minimal penarikan \(formatRp(d.optInt64("min_withdraw"))).")
                        FactRowView(text: "Undang teman, dapat \(d.optInt("referral_percent"))% bonus dari setoran pertamanya.")
                    }

                    GButton(text: "Stor Gmail Sekarang") { vm.selectTab(2) }
                        .padding(.top, 14)
                }
                .gmRise(0)
            } else {
                SkeletonBlock(height: 220).gmRise(0)
            }
        }
    }
}

private struct FactRowView: View {
    @Environment(\.colorScheme) private var scheme
    let text: String

    var body: some View {
        let dark = scheme == .dark
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(GM.green(dark))
            Text(text)
                .font(GMFontLoader.shared.font(13))
                .foregroundColor(GM.ink2(dark))
            Spacer(minLength: 0)
        }
    }
}

private func ruleIcon(_ name: String) -> String {
    switch name {
    case "envelope": return "envelope.fill"
    case "money-bill-wave": return "banknote.fill"
    case "shield-halved": return "shield.lefthalf.filled"
    case "triangle-exclamation": return "exclamationmark.triangle.fill"
    case "ban": return "nosign"
    case "clock": return "clock.fill"
    case "check": return "checkmark.circle.fill"
    case "user-group": return "person.2.fill"
    case "gift": return "gift.fill"
    case "headset": return "headphones"
    case "lock": return "lock.fill"
    case "star": return "star.fill"
    case "wallet": return "wallet.pass.fill"
    case "scroll": return "book.fill"
    case "bullhorn": return "megaphone.fill"
    default: return "info.circle.fill"
    }
}

private func cleanRuleLine(_ raw: String) -> String {
    var s = raw.replacingOccurrences(of: "&nbsp;", with: " ", options: .caseInsensitive)
    s = s.replacingOccurrences(of: "\u{00A0}", with: " ")
    let invisibles: [Character] = [
        "\u{200B}", "\u{200C}", "\u{200D}", "\u{200E}", "\u{200F}",
        "\u{2028}", "\u{2029}", "\u{202A}", "\u{202B}", "\u{202C}", "\u{202D}", "\u{202E}", "\u{202F}",
        "\u{2060}", "\u{2061}", "\u{2062}", "\u{2063}", "\u{2064}",
        "\u{2800}", "\u{3164}", "\u{FEFF}", "\u{00AD}"
    ]
    s = String(s.filter { !invisibles.contains($0) })
    s = s.replacingOccurrences(of: "[ \\t]{2,}", with: " ", options: .regularExpression)
    return s.trimmingCharacters(in: .whitespacesAndNewlines)
}

private func boldRuleText(_ s: String, base: Color, bold: Color) -> Text {
    let parts = s.components(separatedBy: "**")
    let paired = parts.count % 2 == 1
    var result = Text("")
    for (i, part) in parts.enumerated() {
        let isBold = paired && (i % 2 == 1)
        let chunk = (!paired && i > 0) ? "**\(part)" : part
        let piece = Text(chunk)
            .font(GMFontLoader.shared.font(14, weight: isBold ? .heavy : .regular))
            .foregroundColor(isBold ? bold : base)
        result = result + piece
    }
    return result
}

struct RulesScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["rules"]

        SubScaffold(title: "Rules", onBack: onBack) {
            if let d = d {
                let rules = d.objs("rules")
                let validSections: [(idx: Int, title: String, icon: String, lines: [String])] = rules.enumerated().compactMap { idx, r in
                    let raw = r.strs("rich").isEmpty ? r.strs("lines") : r.strs("rich")
                    let cleaned = raw.map(cleanRuleLine).filter { !$0.isEmpty }
                    guard !cleaned.isEmpty else { return nil }
                    return (idx, r.optString("title"), r.optString("icon"), cleaned)
                }

                VStack(spacing: 8) {
                    TileView(icon: "book.fill", tile: GM.tileSky(dark), size: 60)
                    Text("Rules")
                        .font(GMFontLoader.shared.font(24, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 4)
                .gmRise(0)

                if validSections.isEmpty {
                    GCard { EmptyStateView(icon: "book.fill", text: "Rules belum diisi oleh Owner.") }
                        .gmRise(1)
                } else {
                    ForEach(Array(validSections.enumerated()), id: \.offset) { itemIdx, sec in
                        let dot = (sec.idx % 2 == 0) ? GM.brand(dark) : GM.green(dark)
                        GCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 10) {
                                    Image(systemName: ruleIcon(sec.icon))
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(dot)
                                    Text(sec.title)
                                        .font(GMFontLoader.shared.font(16, weight: .heavy))
                                        .foregroundColor(GM.ink(dark))
                                }
                                ForEach(Array(sec.lines.enumerated()), id: \.offset) { _, line in
                                    HStack(alignment: .top, spacing: 12) {
                                        Circle()
                                            .fill(dot)
                                            .frame(width: 8, height: 8)
                                            .padding(.top, 6)
                                        boldRuleText(line, base: GM.ink2(dark), bold: GM.ink(dark))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                        .gmRise(min(itemIdx + 1, 6))
                    }
                }
            } else {
                SkeletonList(count: 3, height: 130)
            }
        }
    }
}

struct FaqScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var openIdx: Int = -1

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["faq"]

        SubScaffold(title: "FAQ", onBack: onBack) {
            if let d = d {
                let rows = d.objs("faq")
                if rows.isEmpty {
                    GCard { EmptyStateView(icon: "questionmark.circle.fill", text: "FAQ belum diisi oleh Owner.") }
                        .gmRise(0)
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { idx, f in
                        GCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Button(action: {
                                    GMHaptic.selection()
                                    withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) {
                                        openIdx = (openIdx == idx) ? -1 : idx
                                    }
                                }) {
                                    HStack {
                                        Text(f.optString("q"))
                                            .font(GMFontLoader.shared.font(15, weight: .bold))
                                            .foregroundColor(GM.ink(dark))
                                            .multilineTextAlignment(.leading)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .foregroundColor(openIdx == idx ? GM.brand(dark) : GM.mute(dark))
                                            .rotationEffect(.degrees(openIdx == idx ? 180 : 0))
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(GMPressableStyle(scale: 0.985, haptic: false))
                                if openIdx == idx {
                                    Rectangle()
                                        .fill(GM.line(dark).opacity(0.6))
                                        .frame(height: 1)
                                    Text(f.optString("a"))
                                        .font(GMFontLoader.shared.font(13))
                                        .foregroundColor(GM.ink2(dark))
                                        .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }
                        }
                        .gmRise(min(idx, 6))
                    }
                }
            } else {
                SkeletonList(count: 4, height: 70)
            }
        }
    }
}

struct MisiScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let m = vm.data["misi"]?.optObj("mission")

        SubScaffold(title: "Misi & Streak", onBack: onBack) {
            if let m = m {
                let dailyOn = m.optBool("daily_on")
                let streakOn = m.optBool("streak_on")
                if !dailyOn && !streakOn {
                    GCard { EmptyStateView(icon: "target", text: "Belum ada misi aktif. Nantikan dari Owner!") }
                        .gmRise(0)
                }
                if dailyOn {
                    let n = max(1, m.optInt("daily_n"))
                    let today = m.optInt("today")
                    let done = m.optBool("daily_done")
                    GCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                TileView(icon: "calendar", tile: GM.tileBlue(dark), size: 40)
                                Text("Misi harian")
                                    .font(GMFontLoader.shared.font(16, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                            }
                            Text("Dapatkan \(n) setoran disetujui hari ini → bonus \(formatRp(m.optInt64("daily_bonus")))")
                                .font(GMFontLoader.shared.font(13))
                                .foregroundColor(GM.ink2(dark))
                            AnimBar(progress: Double(today) / Double(n))
                            Text("\(today) / \(n) hari ini")
                                .font(GMFontLoader.shared.font(12))
                                .monospacedDigit()
                                .foregroundColor(GM.mute(dark))
                            GButton(
                                text: done ? "Sudah diklaim hari ini" : "Klaim bonus",
                                enabled: !done && today >= n && !vm.busy
                            ) {
                                vm.act("misi_claim", body: ["claim": "daily"], refresh: ["misi"], successTitle: "Bonus diklaim")
                            }
                        }
                    }
                    .gmRise(0)
                }
                if streakOn {
                    let days = max(1, m.optInt("streak_days"))
                    let streak = m.optInt("streak")
                    let r = streak % days
                    let cur = r != 0 ? r : (streak >= days ? days : 0)
                    GCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                TileView(icon: "flame.fill", tile: GM.tileAmber(dark), size: 40)
                                Text("Streak harian")
                                    .font(GMFontLoader.shared.font(16, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                            }
                            Text("Ada setoran disetujui \(days) hari berturut-turut → bonus \(formatRp(m.optInt64("streak_bonus")))")
                                .font(GMFontLoader.shared.font(13))
                                .foregroundColor(GM.ink2(dark))
                            AnimBar(progress: Double(cur) / Double(days))
                            Text("Streak kamu sekarang: \(streak) hari. Streak putus kalau satu hari tanpa setoran disetujui.")
                                .font(GMFontLoader.shared.font(12))
                                .foregroundColor(GM.mute(dark))
                            GButton(
                                text: m.optBool("streak_can") ? "Klaim bonus streak" : "Belum tercapai",
                                enabled: m.optBool("streak_can") && !vm.busy
                            ) {
                                vm.act("misi_claim", body: ["claim": "streak"], refresh: ["misi"], successTitle: "Bonus diklaim")
                            }
                        }
                    }
                    .gmRise(1)
                }
            } else {
                SkeletonList(count: 2, height: 160)
            }
        }
    }
}

struct AutoWdScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["autowd"]

        SubScaffold(title: "Tarik Terjadwal", onBack: onBack) {
            HeroView(icon: "calendar", title: "Tarik Terjadwal", sub: "Saldo otomatis diajukan tarik tiap tanggal pilihanmu.", tile: GM.tileGreen(dark))
                .gmRise(0)
            if let d = d {
                if !d.optBool("feature_on") {
                    NoticeView(text: "Fitur ini sedang dimatikan oleh Owner.", tile: GM.tileAmber(dark))
                        .gmRise(1)
                }
                AutoWdFormView(vm: vm, d: d)
                    .gmRise(2)
            } else {
                SkeletonBlock(height: 300).gmRise(1)
            }
        }
    }
}

private struct AutoWdFormView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let d: JObj
    @State private var method: String = ""
    @State private var account: String = ""
    @State private var accountName: String = ""
    @State private var day: String = "1"
    @State private var minAmt: String = ""
    @State private var initialized: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let methods = d.strs("methods")
        let cfg = d.optObj("config")

        GCard {
            VStack(alignment: .leading, spacing: 10) {
                if let cfg = cfg, cfg.optBool("is_on") {
                    let an = cfg.optString("account_name")
                    let anSuffix = an.isEmpty ? "" : " a.n. \(an)"
                    NoticeView(
                        text: "Aktif: tiap tanggal \(cfg.optInt("day")) bila saldo ≥ \(formatRp(cfg.optInt64("min_amount"))) ke \(cfg.optString("method")) \(cfg.optString("account"))\(anSuffix).",
                        tile: GM.tileGreen(dark)
                    )
                }
                GDropdownView(
                    selection: $method,
                    options: methods,
                    label: "Bank / e-wallet tujuan"
                )
                GField(
                    text: Binding(get: { accountName }, set: { accountName = String($0.prefix(100)) }),
                    label: "Atas nama (sesuai rekening / e-wallet)"
                )
                GField(
                    text: Binding(
                        get: { account },
                        set: { account = String($0.filter { $0.isNumber || $0 == "+" }.prefix(30)) }
                    ),
                    label: "Nomor rekening / e-wallet",
                    keyboard: .numberPad
                )
                GField(
                    text: Binding(get: { day }, set: { day = String($0.filter(\.isNumber).prefix(2)) }),
                    label: "Tanggal tiap bulan (1-28)",
                    keyboard: .numberPad
                )
                GField(
                    text: Binding(get: { minAmt }, set: { minAmt = String($0.filter(\.isNumber).prefix(10)) }),
                    label: "Saldo minimal (Rp)",
                    keyboard: .numberPad
                )
                GButton(
                    text: "Simpan",
                    enabled: !vm.busy && account.count >= 5 && accountName.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 && !method.isEmpty
                ) {
                    vm.act(
                        "autowd_save",
                        body: [
                            "method": method,
                            "account": account,
                            "account_name": accountName.trimmingCharacters(in: .whitespacesAndNewlines),
                            "day": Int(day) ?? 1,
                            "min_amount": Int64(minAmt) ?? 0
                        ],
                        refresh: ["autowd"],
                        successTitle: "Tersimpan"
                    )
                }
                if let cfg = cfg, cfg.optBool("is_on") {
                    Button("Matikan tarik terjadwal") {
                        vm.act("autowd_off", refresh: ["autowd"], successTitle: "Dimatikan")
                    }
                    .font(GMFontLoader.shared.font(14, weight: .bold))
                    .foregroundColor(GM.rose(dark))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
                    .buttonStyle(GMPressableStyle(scale: 0.95, haptic: true))
                }
            }
        }
        .onAppear {
            guard !initialized else { return }
            initialized = true
            let cfgMethod = cfg?.optString("method") ?? ""
            method = methods.contains(cfgMethod) ? cfgMethod : (methods.first ?? "")
            account = cfg?.optString("account") ?? ""
            accountName = cfg?.optString("account_name") ?? ""
            day = "\(cfg?.optInt("day", 1) ?? 1)"
            minAmt = "\(cfg?.optInt("min_amount", d.optInt("min_withdraw")) ?? d.optInt("min_withdraw"))"
        }
    }
}

struct VerifyEmailScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var code: String = ""

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["verify_status"]

        SubScaffold(title: "Verifikasi Email", onBack: onBack) {
            HeroView(icon: "envelope.badge.shield.half.filled", title: "Verifikasi Email", sub: d?.optString("email") ?? "", tile: GM.tileSky(dark))
                .gmRise(0)
            if let d = d {
                if d.optBool("verified") {
                    GCard { NoticeView(text: "Email kamu sudah terverifikasi.", tile: GM.tileGreen(dark)) }
                        .gmRise(1)
                } else {
                    GCard {
                        VStack(alignment: .leading, spacing: 12) {
                            if d.optBool("required") {
                                NoticeView(text: "Owner mewajibkan verifikasi email sebelum menarik saldo.", tile: GM.tileAmber(dark))
                            }
                            Text("Kami kirim kode 6 digit ke \(d.optString("email")). Cek juga folder spam.")
                                .font(GMFontLoader.shared.font(13))
                                .foregroundColor(GM.ink2(dark))
                            GButton(text: "Kirim kode ke email", enabled: !vm.busy) {
                                vm.act("verify_send", successTitle: "Kode dikirim")
                            }
                            GField(
                                text: Binding(get: { code }, set: { code = String($0.filter(\.isNumber).prefix(6)) }),
                                label: "Kode 6 digit",
                                keyboard: .numberPad
                            )
                            GButton(text: "Verifikasi", enabled: !vm.busy && code.count == 6, color: GM.green(dark)) {
                                vm.act("verify_check", body: ["code": code], refresh: ["verify_status"], successTitle: "Terverifikasi") { _ in
                                    code = ""
                                }
                            }
                        }
                    }
                    .gmRise(1)
                }
            } else {
                SkeletonBlock(height: 180).gmRise(1)
            }
        }
    }
}

struct TelegramScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["telegram"]

        SubScaffold(title: "Telegram", onBack: onBack) {
            HeroView(icon: "paperplane.fill", title: "Telegram", sub: "Terima kabar setoran & withdraw langsung di Telegram.", tile: GM.tileIndigo(dark))
                .gmRise(0)
            if let d = d {
                if !d.optBool("feature_on") {
                    GCard { NoticeView(text: "Fitur ini belum diaktifkan oleh Owner.", tile: GM.tileAmber(dark)) }
                        .gmRise(1)
                } else if d.optBool("linked") {
                    GCard {
                        VStack(spacing: 12) {
                            NoticeView(text: "Terhubung. Notifikasi dikirim ke Telegram kamu.", tile: GM.tileGreen(dark))
                            GhostButton(text: "Putuskan Telegram", color: GM.rose(dark), borderColor: GM.rose(dark)) {
                                vm.act("tg_unlink", refresh: ["telegram"], successTitle: "Terputus")
                            }
                        }
                    }
                    .gmRise(1)
                } else {
                    GCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tekan tombol, lalu di Telegram tekan Start.")
                                .font(GMFontLoader.shared.font(13))
                                .foregroundColor(GM.ink2(dark))
                            if let link = d.str("link"), let u = URL(string: link) {
                                GButton(text: "Hubungkan Telegram") { UIApplication.shared.open(u) }
                            }
                            Text("Atau kirim manual ke bot:")
                                .font(GMFontLoader.shared.font(12))
                                .foregroundColor(GM.mute(dark))
                            let cmd = "/start \(d.optString("code"))"
                            Text(cmd)
                                .font(.system(size: 13, design: .monospaced))
                                .foregroundColor(GM.ink2(dark))
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(GM.bg(dark))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            HStack(spacing: 16) {
                                Button("Salin") { copyToClipboard(cmd, vm: vm) }
                                    .font(GMFontLoader.shared.font(14, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                                Button("Buat kode baru") {
                                    vm.act("tg_newcode", refresh: ["telegram"], successTitle: "Kode baru dibuat")
                                }
                                .font(GMFontLoader.shared.font(14, weight: .bold))
                                .foregroundColor(GM.brand(dark))
                                .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                            }
                        }
                    }
                    .gmRise(1)
                }
            } else {
                SkeletonBlock(height: 180).gmRise(1)
            }
        }
    }
}

struct NotifScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        SubScaffold(title: "Notifikasi", onBack: onBack) {
            if vm.unread > 0 {
                Button("Tandai semua dibaca") { vm.markAllRead() }
                    .font(GMFontLoader.shared.font(14, weight: .bold))
                    .foregroundColor(GM.brand(dark))
                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                    .gmRise(0)
            }
            if vm.notifs.isEmpty {
                GCard { EmptyStateView(icon: "bell.fill", text: "Belum ada notifikasi.") }
                    .gmRise(0)
            } else {
                ForEach(Array(vm.notifs.enumerated()), id: \.element.id) { idx, n in
                    GCard {
                        HStack(alignment: .top, spacing: 12) {
                            TileView(icon: "bell.fill", tile: n.read ? GM.tileSlate(dark) : GM.tileBlue(dark), size: 40)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(n.title)
                                    .font(GMFontLoader.shared.font(15, weight: n.read ? .medium : .heavy))
                                    .foregroundColor(GM.ink(dark))
                                if !n.body.isEmpty {
                                    Text(n.body)
                                        .font(GMFontLoader.shared.font(13))
                                        .foregroundColor(GM.ink2(dark))
                                }
                                Text(n.time)
                                    .font(GMFontLoader.shared.font(11))
                                    .foregroundColor(GM.mute(dark))
                            }
                            Spacer(minLength: 0)
                        }
                    }
                    .gmRise(min(idx, 6))
                }
            }
        }
    }
}

// MARK: - Live Chat Helpers & Voice Recording

private func fmtChatMs(_ ms: Int) -> String {
    let s = max(0, ms / 1000)
    let m = s / 60
    let r = s % 60
    return String(format: "%d:%02d", m, r)
}

private func chatDayLabel(_ d: String) -> String {
    let key = String(d.prefix(10))
    guard key.count == 10 else { return "" }
    let iso = DateFormatter()
    iso.locale = Locale(identifier: "en_US_POSIX")
    iso.timeZone = TimeZone(identifier: "Asia/Jakarta") ?? .current
    iso.dateFormat = "yyyy-MM-dd"
    let now = Date()
    let today = iso.string(from: now)
    let yesterday = iso.string(from: now.addingTimeInterval(-86400))
    if key == today { return "Hari ini" }
    if key == yesterday { return "Kemarin" }
    if let parsed = iso.date(from: key) {
        let out = DateFormatter()
        out.locale = Locale(identifier: "id_ID")
        out.timeZone = TimeZone(identifier: "Asia/Jakarta") ?? .current
        out.dateFormat = "d MMMM yyyy"
        return out.string(from: parsed)
    }
    return key
}

private func chatSameSender(_ a: JObj, _ b: JObj) -> Bool {
    b.optString("who") != "sys"
        && a.optString("who") == b.optString("who")
        && a.optString("name") == b.optString("name")
        && a.optString("d") == b.optString("d")
}

private func chatFieldBg(_ dark: Bool) -> Color {
    dark ? GM.soft(dark) : Color(hex: 0xF1F4FB)
}

@MainActor
final class VoicePlaybackManager {
    static let shared = VoicePlaybackManager()
    var stopCurrent: (() -> Void)? = nil
}

@MainActor
final class VoiceRecorder: ObservableObject {
    static let maxSec = 120
    static let minMs = 700

    @Published var isRecording: Bool = false
    @Published var elapsedMs: Int = 0
    @Published var levels: [Float] = []

    private var recorder: AVAudioRecorder? = nil
    private var fileURL: URL? = nil
    private var startedAt: Date? = nil
    private var timer: Timer? = nil
    private var onAutoMax: (() -> Void)? = nil

    deinit {
        timer?.invalidate()
        recorder?.stop()
        if let url = fileURL {
            try? FileManager.default.removeItem(at: url)
        }
    }

    func requestAndStart(
        onAutoMax: @escaping () -> Void,
        onDenied: @escaping () -> Void,
        onFail: @escaping () -> Void
    ) {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            if start(onAutoMax: onAutoMax) {
                // started
            } else {
                onFail()
            }
        case .denied:
            onDenied()
        case .undetermined:
            session.requestRecordPermission { [weak self] granted in
                Task { @MainActor [weak self] in
                    guard let self = self else { return }
                    if granted {
                        if !self.start(onAutoMax: onAutoMax) {
                            onFail()
                        }
                    } else {
                        onDenied()
                    }
                }
            }
        @unknown default:
            onDenied()
        }
    }

    @discardableResult
    func start(onAutoMax: @escaping () -> Void) -> Bool {
        cancel()
        VoicePlaybackManager.shared.stopCurrent?()
        self.onAutoMax = onAutoMax
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("vn_\(Int(Date().timeIntervalSince1970 * 1000)).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderBitRateKey: 64000
        ]
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
            let rec = try AVAudioRecorder(url: url, settings: settings)
            rec.isMeteringEnabled = true
            guard rec.record() else {
                cancel()
                return false
            }
            recorder = rec
            fileURL = url
            startedAt = Date()
            elapsedMs = 0
            levels = []
            isRecording = true

            timer = Timer.scheduledTimer(withTimeInterval: 0.09, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.tick()
                }
            }
            return true
        } catch {
            cancel()
            return false
        }
    }

    private func tick() {
        guard isRecording, let rec = recorder, let started = startedAt else { return }
        let ms = max(0, Int(Date().timeIntervalSince(started) * 1000))
        elapsedMs = ms
        rec.updateMeters()
        let power = rec.averagePower(forChannel: 0) // -160..0 dB
        let norm = max(0, min(1, Float((power + 52) / 52)))
        levels.append(norm)
        if levels.count > 80 {
            levels.removeFirst(levels.count - 80)
        }
        if ms >= Self.maxSec * 1000 {
            onAutoMax?()
        }
    }

    func finish() -> (Data, Int)? {
        timer?.invalidate()
        timer = nil
        let rec = recorder
        let url = fileURL
        let ms: Int
        if let started = startedAt {
            ms = max(elapsedMs, Int(Date().timeIntervalSince(started) * 1000))
        } else {
            ms = elapsedMs
        }
        recorder = nil
        fileURL = nil
        startedAt = nil
        isRecording = false
        rec?.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        guard let fileUrl = url else { return nil }
        defer { try? FileManager.default.removeItem(at: fileUrl) }
        guard ms >= Self.minMs, let data = try? Data(contentsOf: fileUrl), !data.isEmpty else {
            return nil
        }
        let sec = min(180, max(1, (ms + 500) / 1000))
        return (data, sec)
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        recorder?.stop()
        recorder = nil
        if let url = fileURL {
            try? FileManager.default.removeItem(at: url)
        }
        fileURL = nil
        startedAt = nil
        elapsedMs = 0
        levels = []
        isRecording = false
        onAutoMax = nil
    }
}

@MainActor
final class AudioBubblePlayer: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isPlaying: Bool = false
    @Published var isLoading: Bool = false
    @Published var isReady: Bool = false
    @Published var posMs: Int = 0
    @Published var totalMs: Int = 1000
    @Published var speed: Float = 1.0

    private var player: AVAudioPlayer? = nil
    private var timer: Timer? = nil

    deinit {
        timer?.invalidate()
        player?.stop()
    }

    func configureInitialDuration(_ durSec: Int) {
        if !isReady {
            totalMs = max(1, durSec) * 1000
        }
    }

    func toggle(msgId: Int64, vm: AppViewModel) {
        if let p = player, isReady {
            if isPlaying {
                pause()
            } else {
                begin(p)
            }
            return
        }
        guard !isLoading else { return }
        isLoading = true
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            guard let fileURL = await vm.chatAudioFile(msgId: msgId) else {
                self.isLoading = false
                vm.showToast("Pesan suara tidak bisa diunduh.")
                return
            }
            do {
                let p = try AVAudioPlayer(contentsOf: fileURL)
                p.delegate = self
                p.enableRate = true
                p.prepareToPlay()
                if p.duration > 0 {
                    self.totalMs = max(1000, Int(p.duration * 1000))
                }
                self.player = p
                self.isReady = true
                self.isLoading = false
                self.begin(p)
            } catch {
                self.isLoading = false
                self.isReady = false
                vm.showToast("Pesan suara tidak bisa diputar.")
            }
        }
    }

    func seek(fraction: Double) {
        guard let p = player, isReady else { return }
        let clamped = max(0, min(1, fraction))
        let targetSec = clamped * (p.duration > 0 ? p.duration : Double(totalMs) / 1000.0)
        p.currentTime = targetSec
        posMs = Int(targetSec * 1000)
    }

    func cycleSpeed() {
        if speed == 1.0 { speed = 1.5 }
        else if speed == 1.5 { speed = 2.0 }
        else { speed = 1.0 }
        if isPlaying {
            player?.rate = speed
        }
    }

    func pause() {
        player?.pause()
        isPlaying = false
        stopProgressTimer()
    }

    private func begin(_ p: AVAudioPlayer) {
        let stopBlock: () -> Void = { [weak self] in
            self?.pause()
        }
        if let prev = VoicePlaybackManager.shared.stopCurrent {
            prev()
        }
        VoicePlaybackManager.shared.stopCurrent = stopBlock
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {
            // Best-effort audio session activation
        }
        if posMs >= totalMs - 150 {
            p.currentTime = 0
            posMs = 0
        }
        p.enableRate = true
        p.rate = speed
        if p.play() {
            isPlaying = true
            startProgressTimer()
        }
    }

    private func startProgressTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self, let p = self.player, self.isPlaying else { return }
                self.posMs = Int(p.currentTime * 1000)
            }
        }
    }

    private func stopProgressTimer() {
        timer?.invalidate()
        timer = nil
    }

    @objc nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            self.isPlaying = false
            self.posMs = 0
            self.player?.currentTime = 0
            self.stopProgressTimer()
        }
    }
}

private struct ChatWaveformView: View {
    let seed: Int64
    let progress: Double
    let playedColor: Color
    let restColor: Color
    let onSeek: (Double) -> Void

    private var heights: [CGFloat] {
        var state = UInt64(bitPattern: seed &* 7919 &+ 17)
        if state == 0 { state = 0x9E3779B97F4A7C15 }
        var prev: CGFloat = 0.5
        var out: [CGFloat] = []
        out.reserveCapacity(30)
        for _ in 0..<30 {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            let unit = CGFloat((state >> 32) & 0xFFFF) / 65535.0
            prev = min(1.0, max(0.18, prev * 0.45 + unit * 0.55))
            out.append(prev)
        }
        return out
    }

    var body: some View {
        let bars = heights
        GeometryReader { geo in
            Canvas { ctx, size in
                let count = bars.count
                let gap: CGFloat = 3
                let w = max(1.5, (size.width - gap * CGFloat(count - 1)) / CGFloat(count))
                for i in 0..<count {
                    let h = size.height * bars[i]
                    let x = CGFloat(i) * (w + gap)
                    let y = (size.height - h) / 2
                    let rect = CGRect(x: x, y: y, width: w, height: h)
                    let active = (Double(i) + 0.5) / Double(count) <= progress
                    ctx.fill(
                        Path(roundedRect: rect, cornerRadius: w / 2),
                        with: .color(active ? playedColor : restColor)
                    )
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { v in
                        let w = max(1, geo.size.width)
                        onSeek(Double(v.location.x / w))
                    }
            )
        }
    }
}

private struct AudioBubbleView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let msgId: Int64
    let dur: Int
    let mine: Bool
    let time: String
    let read: Bool
    @StateObject private var audio = AudioBubblePlayer()

    var body: some View {
        let dark = scheme == .dark
        let fg: Color = mine ? .white : GM.brand(dark)
        let restBar: Color = mine ? Color.white.opacity(0.38) : GM.brand(dark).opacity(0.28)
        let btnBg: Color = mine ? Color.white.opacity(0.22) : GM.tileBlue(dark).bg
        let progress = audio.totalMs > 0 ? min(1.0, max(0.0, Double(audio.posMs) / Double(audio.totalMs))) : 0.0
        let speedLabel: String = audio.speed == 1.0 ? "1x" : (audio.speed == 1.5 ? "1,5x" : "2x")

        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 10) {
                Button(action: {
                    GMHaptic.light()
                    audio.toggle(msgId: msgId, vm: vm)
                }) {
                    ZStack {
                        Circle()
                            .fill(btnBg)
                        if audio.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: fg))
                                .scaleEffect(0.75)
                        } else {
                            Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(fg)
                        }
                    }
                    .frame(width: 42, height: 42)
                }
                .buttonStyle(GMPressableStyle(scale: 0.92, haptic: false))

                ChatWaveformView(
                    seed: msgId,
                    progress: progress,
                    playedColor: fg,
                    restColor: restBar
                ) { frac in
                    audio.seek(fraction: frac)
                }
                .frame(height: 30)
            }

            HStack(spacing: 8) {
                Spacer().frame(width: 44)
                Text(fmtChatMs((audio.isPlaying || audio.posMs > 0) ? audio.posMs : audio.totalMs))
                    .font(GMFontLoader.shared.font(11, weight: .semibold))
                    .monospacedDigit()
                    .foregroundColor(fg.opacity(0.85))
                if audio.isReady {
                    Button(action: {
                        GMHaptic.selection()
                        audio.cycleSpeed()
                    }) {
                        Text(speedLabel)
                            .font(GMFontLoader.shared.font(10, weight: .bold))
                            .foregroundColor(fg)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(btnBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(GMPressableStyle(scale: 0.92, haptic: false))
                }
                Spacer(minLength: 8)
                ChatMetaView(time: time, mine: mine, read: read)
            }
        }
        .frame(minWidth: 210, maxWidth: 250)
        .onAppear {
            audio.configureInitialDuration(dur)
        }
        .onDisappear {
            audio.pause()
        }
    }
}

private struct ChatMetaView: View {
    @Environment(\.colorScheme) private var scheme
    let time: String
    let mine: Bool
    let read: Bool
    var onMedia: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let baseColor: Color = onMedia ? .white : (mine ? Color.white.opacity(0.78) : GM.mute(dark))
        let content = HStack(spacing: 3) {
            Text(time)
                .font(GMFontLoader.shared.font(10))
                .foregroundColor(baseColor)
            if mine {
                ZStack(alignment: .leading) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                    if read {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .bold))
                            .offset(x: 3.5)
                    }
                }
                .frame(width: read ? 14 : 10, height: 11, alignment: .leading)
                .foregroundColor(read ? Color(hex: 0x9FF2FF) : baseColor)
            }
        }
        if onMedia {
            content
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(Color.black.opacity(0.47))
                .clipShape(Capsule())
        } else {
            content
        }
    }
}

private struct DayChipView: View {
    @Environment(\.colorScheme) private var scheme
    let label: String

    var body: some View {
        let dark = scheme == .dark
        HStack {
            Spacer()
            Text(label)
                .font(GMFontLoader.shared.font(11, weight: .semibold))
                .foregroundColor(GM.mute(dark))
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(GM.card(dark))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(GM.line(dark), lineWidth: 1))
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

private struct TypingBubbleView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var active: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let shape = ChatBubbleShape(tl: 20, tr: 20, br: 20, bl: 6)
        HStack(alignment: .bottom, spacing: 0) {
            Spacer().frame(width: 38)
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(GM.mute(dark))
                        .frame(width: 7, height: 7)
                        .offset(y: active ? -5 : 0)
                        .animation(
                            .easeInOut(duration: 0.38)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.13),
                            value: active
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(GM.card(dark))
            .clipShape(shape)
            .overlay(shape.stroke(GM.line(dark), lineWidth: 1))
            Spacer()
        }
        .padding(.top, 2)
        .padding(.bottom, 6)
        .onAppear {
            active = true
        }
    }
}

private struct EmptyChatView: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let text: String

    var body: some View {
        let dark = scheme == .dark
        VStack(spacing: 0) {
            Spacer()
            ZStack {
                Circle()
                    .fill(GM.grad)
                    .frame(width: 88, height: 88)
                    .shadow(color: GM.heroGlow(dark), radius: 14, x: 0, y: 6)
                Image(systemName: "headphones")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundColor(.white)
            }
            .gmRise(0)

            Spacer().frame(height: 18)
            Text(title)
                .font(GMFontLoader.shared.font(18, weight: .heavy))
                .foregroundColor(GM.ink(dark))
                .multilineTextAlignment(.center)
                .gmRise(1)

            Spacer().frame(height: 6)
            Text(text)
                .font(GMFontLoader.shared.font(13))
                .foregroundColor(GM.mute(dark))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .gmRise(2)

            Spacer().frame(height: 14)
            HStack(spacing: 6) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(GM.tileBlue(dark).fg)
                Text("Bisa kirim teks, foto, dan pesan suara")
                    .font(GMFontLoader.shared.font(12, weight: .semibold))
                    .foregroundColor(GM.tileBlue(dark).fg)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(GM.tileBlue(dark).bg)
            .clipShape(Capsule())
            .gmRise(3)
            Spacer()
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ChatImagePreviewOverlay: View {
    @ObservedObject var vm: AppViewModel
    let url: String
    let onClose: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.opacity(0.95)
                .ignoresSafeArea()
                .onTapGesture { onClose() }

            AuthAsyncImage(urlString: url, token: vm.authToken(), fallbackText: "Foto", contentMode: .fit)
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onTapGesture { onClose() }

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.16))
                    .clipShape(Circle())
            }
            .padding(.top, 14)
            .padding(.trailing, 16)
        }
    }
}

private struct ChatBubbleShape: Shape {
    let tl: CGFloat
    let tr: CGFloat
    let br: CGFloat
    let bl: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        let topL = min(min(tl, w / 2), h / 2)
        let topR = min(min(tr, w / 2), h / 2)
        let botR = min(min(br, w / 2), h / 2)
        let botL = min(min(bl, w / 2), h / 2)

        p.move(to: CGPoint(x: rect.minX + topL, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - topR, y: rect.minY))
        p.addRelativeArc(center: CGPoint(x: rect.maxX - topR, y: rect.minY + topR), radius: topR, startAngle: .degrees(-90), delta: .degrees(90))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - botR))
        p.addRelativeArc(center: CGPoint(x: rect.maxX - botR, y: rect.maxY - botR), radius: botR, startAngle: .degrees(0), delta: .degrees(90))
        p.addLine(to: CGPoint(x: rect.minX + botL, y: rect.maxY))
        p.addRelativeArc(center: CGPoint(x: rect.minX + botL, y: rect.maxY - botL), radius: botL, startAngle: .degrees(90), delta: .degrees(90))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + topL))
        p.addRelativeArc(center: CGPoint(x: rect.minX + topL, y: rect.minY + topL), radius: topL, startAngle: .degrees(180), delta: .degrees(90))
        p.closeSubpath()
        return p
    }
}

private struct ChatBubbleView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let m: JObj
    var showAvatar: Bool = true
    var tail: Bool = true
    var readUpto: Int64 = 0
    var animateEntrance: Bool = false
    var onPreview: (String) -> Void = { _ in }
    @State private var appeared: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let who = m.optString("who")
        if who == "sys" {
            HStack {
                Spacer()
                Text(m.optString("body"))
                    .font(GMFontLoader.shared.font(11))
                    .foregroundColor(GM.mute(dark))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(GM.soft(dark))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(GM.softLine(dark), lineWidth: 1)
                    )
                    .frame(maxWidth: 300)
                Spacer()
            }
            .padding(.vertical, 6)
        } else {
            let mine = who == "me"
            let kind = m.optString("kind")
            let msgId = m.optInt64("id")
            let read = mine && msgId > 0 && msgId <= readUpto
            let time = m.optString("t")
            let big: CGFloat = 20
            let small: CGFloat = tail ? 6 : big
            let bubbleShape = ChatBubbleShape(
                tl: big,
                tr: big,
                br: mine ? small : big,
                bl: mine ? big : small
            )
            let popActive = animateEntrance ? appeared : true

            HStack(alignment: .bottom, spacing: 8) {
                if mine { Spacer(minLength: 48) }
                if !mine {
                    if showAvatar {
                        let avName = m.optString("name").isEmpty ? m.optString("ini") : m.optString("name")
                        AvatarView(name: avName, url: siteUrl(m.optString("av")), token: vm.authToken(), size: 30)
                    } else {
                        Spacer().frame(width: 30)
                    }
                }
                Group {
                    if kind == "image", let u = siteUrl(m.optString("url")) {
                        ZStack(alignment: .bottomTrailing) {
                            AuthAsyncImage(urlString: u, token: vm.authToken(), fallbackText: "Foto", contentMode: .fit)
                                .frame(maxWidth: 240, maxHeight: 300)
                                .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                                .onTapGesture {
                                    onPreview(u)
                                }
                            ChatMetaView(time: time, mine: mine, read: read, onMedia: true)
                                .padding(6)
                        }
                        .padding(3)
                    } else if kind == "audio" {
                        AudioBubbleView(
                            vm: vm,
                            msgId: msgId,
                            dur: m.optInt("dur"),
                            mine: mine,
                            time: time,
                            read: read
                        )
                        .padding(12)
                    } else {
                        VStack(alignment: .trailing, spacing: 3) {
                            Text(m.optString("body"))
                                .font(GMFontLoader.shared.font(15))
                                .foregroundColor(mine ? .white : GM.ink(dark))
                                .fixedSize(horizontal: false, vertical: true)
                            ChatMetaView(time: time, mine: mine, read: read)
                        }
                        .padding(12)
                    }
                }
                .frame(maxWidth: 290, alignment: mine ? .trailing : .leading)
                .background(
                    Group {
                        if mine { GM.grad } else { GM.card(dark) }
                    }
                )
                .clipShape(bubbleShape)
                .overlay(
                    bubbleShape
                        .stroke(mine ? Color.white.opacity(0.18) : GM.line(dark), lineWidth: 1)
                )
                .shadow(color: mine ? GM.heroGlow(dark).opacity(0.55) : GM.cardShadow(dark), radius: 7, x: 0, y: 3)
                if !mine { Spacer(minLength: 48) }
            }
            .padding(.top, tail ? 1 : 0)
            .padding(.bottom, tail ? 5 : 2)
            .opacity(popActive ? 1 : 0)
            .scaleEffect(popActive ? 1 : 0.86, anchor: mine ? .bottomTrailing : .bottomLeading)
            .offset(y: popActive ? 0 : 18)
            .onAppear {
                if animateEntrance && !appeared {
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.72)) {
                        appeared = true
                    }
                }
            }
        }
    }
}

private struct RoundChatIconBtn: View {
    @Environment(\.colorScheme) private var scheme
    let systemName: String
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(enabled ? GM.tileBlue(dark).bg : GM.line(dark))
                Image(systemName: systemName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(enabled ? GM.tileBlue(dark).fg : GM.mute(dark))
            }
            .frame(width: 46, height: 46)
        }
        .buttonStyle(GMPressableStyle(scale: 0.9, haptic: true))
        .disabled(!enabled)
    }
}

private struct RecordingBarView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var recorder: VoiceRecorder
    let onCancel: () -> Void
    let onSend: () -> Void
    @State private var dotPulse: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let barColor = GM.brand(dark)
        HStack(spacing: 8) {
            Button(action: {
                GMHaptic.light()
                onCancel()
            }) {
                ZStack {
                    Circle().fill(GM.tileRose(dark).bg)
                    Image(systemName: "trash.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(GM.rose(dark))
                }
                .frame(width: 46, height: 46)
            }
            .buttonStyle(GMPressableStyle(scale: 0.9, haptic: false))

            HStack(spacing: 10) {
                Circle()
                    .fill(GM.rose(dark))
                    .frame(width: 10, height: 10)
                    .opacity(dotPulse ? 1.0 : 0.25)
                    .onAppear {
                        withAnimation(.linear(duration: 0.65).repeatForever(autoreverses: true)) {
                            dotPulse = true
                        }
                    }

                Text(fmtChatMs(recorder.elapsedMs))
                    .font(GMFontLoader.shared.font(14, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(GM.ink(dark))

                Canvas { ctx, size in
                    let n = 34
                    let gap: CGFloat = 3
                    let w = max(1.5, (size.width - gap * CGFloat(n - 1)) / CGFloat(n))
                    let data = Array(recorder.levels.suffix(n))
                    for k in 0..<n {
                        let idx = k - (n - data.count)
                        let lv = idx >= 0 ? data[idx] : 0
                        let amp = CGFloat(0.12 + 0.88 * sqrt(Double(max(0, lv))))
                        let h = min(size.height, size.height * amp)
                        let rect = CGRect(
                            x: CGFloat(k) * (w + gap),
                            y: (size.height - h) / 2,
                            width: w,
                            height: h
                        )
                        ctx.fill(
                            Path(roundedRect: rect, cornerRadius: w / 2),
                            with: .color(idx >= 0 ? barColor : barColor.opacity(0.25))
                        )
                    }
                }
                .frame(height: 28)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 46)
            .background(chatFieldBg(dark))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(GM.line(dark), lineWidth: 1)
            )

            Button(action: {
                GMHaptic.light()
                onSend()
            }) {
                ZStack {
                    Circle().fill(GM.grad)
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: 46, height: 46)
                .shadow(color: GM.heroGlow(dark), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(GMPressableStyle(scale: 0.88, haptic: false))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
    }
}

private struct ChatInputBarView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let enabled: Bool
    let hint: String
    let onSend: (String) -> Void
    let onImage: (Data) -> Void
    let onVoice: (Data, Int) -> Void
    let onTyping: () -> Void

    @State private var inputText: String = ""
    @State private var pickedPhoto: PhotosPickerItem? = nil
    @StateObject private var recorder = VoiceRecorder()

    var body: some View {
        let dark = scheme == .dark
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        let canSend = enabled && !trimmed.isEmpty

        VStack(spacing: 0) {
            Rectangle().fill(GM.line(dark)).frame(height: 1)
            if recorder.isRecording {
                RecordingBarView(
                    recorder: recorder,
                    onCancel: { recorder.cancel() },
                    onSend: {
                        if let res = recorder.finish() {
                            onVoice(res.0, res.1)
                        } else {
                            vm.showToast("Rekaman terlalu pendek.")
                        }
                    }
                )
                .transition(.opacity)
            } else {
                HStack(alignment: .bottom, spacing: 8) {
                    PhotosPicker(selection: $pickedPhoto, matching: .images) {
                        ZStack {
                            Circle()
                                .fill(enabled ? GM.tileBlue(dark).bg : GM.line(dark))
                            Image(systemName: "photo.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(enabled ? GM.tileBlue(dark).fg : GM.mute(dark))
                        }
                        .frame(width: 46, height: 46)
                    }
                    .disabled(!enabled)
                    .onChange(of: pickedPhoto) { item in
                        guard let item = item else { return }
                        GMHaptic.light()
                        Task {
                            if let data = try? await item.loadTransferable(type: Data.self) {
                                onImage(data)
                            }
                            pickedPhoto = nil
                        }
                    }

                    TextField(hint, text: Binding(
                        get: { inputText },
                        set: { val in
                            let clipped = String(val.prefix(1000))
                            inputText = clipped
                            if !clipped.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                onTyping()
                            }
                        }
                    ), axis: .vertical)
                    .lineLimit(1...5)
                    .disabled(!enabled)
                    .font(GMFontLoader.shared.font(15))
                    .foregroundColor(GM.ink(dark))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .frame(minHeight: 46)
                    .background(chatFieldBg(dark))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(GM.line(dark), lineWidth: 1)
                    )

                    if canSend {
                        Button(action: {
                            let msg = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !msg.isEmpty else { return }
                            inputText = ""
                            onSend(msg)
                        }) {
                            ZStack {
                                Circle().fill(GM.grad)
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .frame(width: 46, height: 46)
                            .shadow(color: GM.heroGlow(dark), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(GMPressableStyle(scale: 0.88, haptic: true))
                        .transition(.scale.combined(with: .opacity))
                    } else {
                        Button(action: {
                            guard enabled else { return }
                            GMHaptic.light()
                            recorder.requestAndStart(
                                onAutoMax: {
                                    if let res = recorder.finish() {
                                        onVoice(res.0, res.1)
                                    }
                                },
                                onDenied: {
                                    vm.showToast("Izin mikrofon dibutuhkan untuk mengirim pesan suara.")
                                },
                                onFail: {
                                    vm.showToast("Mikrofon tidak bisa dipakai saat ini.")
                                }
                            )
                        }) {
                            ZStack {
                                Circle().fill(enabled ? AnyShapeStyle(GM.grad) : AnyShapeStyle(GM.line(dark)))
                                Image(systemName: "mic.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(enabled ? .white : GM.mute(dark))
                            }
                            .frame(width: 46, height: 46)
                            .shadow(color: enabled ? GM.heroGlow(dark) : Color.clear, radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(GMPressableStyle(scale: 0.88, haptic: false))
                        .disabled(!enabled)
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .animation(.easeInOut(duration: 0.18), value: canSend)
            }
        }
        .background(GM.card(dark))
        .animation(.easeInOut(duration: 0.2), value: recorder.isRecording)
        .onChange(of: enabled) { isEn in
            if !isEn && recorder.isRecording {
                recorder.cancel()
            }
        }
        .onDisappear {
            recorder.cancel()
        }
    }
}

private struct ChatFrameView<MenuContent: View, MaintContent: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let sub: String
    let subTyping: Bool
    let online: Bool
    let avatarName: String
    let avatarUrl: String?
    let onBack: () -> Void
    let notice: String?
    let emptyTitle: String
    let emptyText: String
    @ObservedObject var st: ChatState
    @ObservedObject var vm: AppViewModel
    let inputEnabled: Bool
    let hint: String
    let typing: Bool
    let readUpto: Int64
    let onSend: (String) -> Void
    let onImage: (Data) -> Void
    let onVoice: (Data, Int) -> Void
    let onTyping: () -> Void
    let showMaint: Bool
    let menuContent: MenuContent
    let maintContent: MaintContent

    @State private var baseline: Int64 = -1
    @State private var animatedIds: Set<Int64> = []
    @State private var nearBottom: Bool = true
    @State private var firstScroll: Bool = true
    @State private var previewUrl: String? = nil

    init(
        title: String,
        sub: String,
        subTyping: Bool = false,
        online: Bool = false,
        avatarName: String,
        avatarUrl: String?,
        onBack: @escaping () -> Void,
        notice: String?,
        emptyTitle: String = "Halo! Ada yang bisa kami bantu?",
        emptyText: String = "Tulis pesan atau kirim pesan suara untuk memulai chat dengan tim kami.",
        st: ChatState,
        vm: AppViewModel,
        inputEnabled: Bool,
        hint: String,
        typing: Bool = false,
        readUpto: Int64 = 0,
        onSend: @escaping (String) -> Void,
        onImage: @escaping (Data) -> Void,
        onVoice: @escaping (Data, Int) -> Void,
        onTyping: @escaping () -> Void,
        showMaint: Bool = false,
        @ViewBuilder menuContent: () -> MenuContent,
        @ViewBuilder maintContent: () -> MaintContent
    ) {
        self.title = title
        self.sub = sub
        self.subTyping = subTyping
        self.online = online
        self.avatarName = avatarName
        self.avatarUrl = avatarUrl
        self.onBack = onBack
        self.notice = notice
        self.emptyTitle = emptyTitle
        self.emptyText = emptyText
        self.st = st
        self.vm = vm
        self.inputEnabled = inputEnabled
        self.hint = hint
        self.typing = typing
        self.readUpto = readUpto
        self.onSend = onSend
        self.onImage = onImage
        self.onVoice = onVoice
        self.onTyping = onTyping
        self.showMaint = showMaint
        self.menuContent = menuContent()
        self.maintContent = maintContent()
    }

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    HStack(spacing: 10) {
                        Button(action: onBack) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(GM.ink(dark))
                                .frame(width: 36, height: 36)
                                .background(GM.bg(dark).opacity(0.75))
                                .clipShape(Circle())
                        }
                        .buttonStyle(GMPressableStyle(scale: 0.9, haptic: true))

                        ZStack(alignment: .bottomTrailing) {
                            AvatarView(name: avatarName, url: avatarUrl, token: vm.authToken(), size: 44)
                            if online {
                                Circle()
                                    .fill(GM.green(dark))
                                    .frame(width: 11, height: 11)
                                    .padding(2)
                                    .background(GM.card(dark))
                                    .clipShape(Circle())
                            }
                        }
                        .frame(width: 44, height: 44)

                        VStack(alignment: .leading, spacing: 1) {
                            Text(title)
                                .font(GMFontLoader.shared.font(16, weight: .heavy))
                                .foregroundColor(GM.ink(dark))
                                .lineLimit(1)
                            Text(sub)
                                .font(GMFontLoader.shared.font(12, weight: subTyping ? .semibold : .regular))
                                .foregroundColor(subTyping ? GM.brand(dark) : GM.mute(dark))
                                .lineLimit(1)
                        }
                        Spacer()
                        menuContent
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)

                    LinearGradient(
                        colors: [
                            GM.brand(dark).opacity(0),
                            GM.brand(dark).opacity(0.55),
                            Lux.gold(dark).opacity(0.75),
                            GM.tileViolet(dark).fg.opacity(0.55),
                            GM.tileViolet(dark).fg.opacity(0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(height: 2)
                }
                .background(GM.card(dark))

                if showMaint {
                    ScrollView {
                        VStack {
                            Spacer(minLength: 24)
                            maintContent
                            Spacer(minLength: 24)
                        }
                        .padding(14)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    if let notice = notice, !notice.isEmpty {
                        NoticeView(text: notice, tile: GM.tileAmber(dark))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                    }
                    if vm.chatUploading {
                        TopProgressView(dark: dark)
                    }

                    ScrollViewReader { proxy in
                        ZStack(alignment: .bottomTrailing) {
                            if st.msgs.isEmpty && st.error == nil {
                                EmptyChatView(title: emptyTitle, text: emptyText)
                            }
                            ScrollView {
                                LazyVStack(spacing: 0) {
                                    let msgs = st.msgs
                                    ForEach(Array(msgs.enumerated()), id: \.offset) { idx, m in
                                        let prev: JObj? = idx > 0 ? msgs[idx - 1] : nil
                                        let next: JObj? = (idx + 1 < msgs.count) ? msgs[idx + 1] : nil
                                        let d = m.optString("d")
                                        let id = m.optInt64("id")
                                        let shouldPop = (baseline >= 0 && id > baseline && !animatedIds.contains(id))
                                        let grouped = next != nil && chatSameSender(m, next!)

                                        VStack(spacing: 0) {
                                            if !d.isEmpty && (prev == nil || prev?.optString("d") != d) {
                                                DayChipView(label: chatDayLabel(d))
                                            }
                                            ChatBubbleView(
                                                vm: vm,
                                                m: m,
                                                showAvatar: !grouped,
                                                tail: !grouped,
                                                readUpto: readUpto,
                                                animateEntrance: shouldPop
                                            ) { url in
                                                previewUrl = url
                                            }
                                        }
                                        .onAppear {
                                            if shouldPop { animatedIds.insert(id) }
                                        }
                                    }
                                    if typing {
                                        TypingBubbleView()
                                            .id("chat_typing")
                                    }
                                    Color.clear
                                        .frame(height: 2)
                                        .id("chat_bottom")
                                        .onAppear { nearBottom = true }
                                        .onDisappear { nearBottom = false }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                            }
                            .onAppear {
                                if st.raw != nil && baseline < 0 {
                                    baseline = st.msgs.map { $0.optInt64("id") }.max() ?? 0
                                }
                            }
                            .onChange(of: st.raw != nil) { hasRaw in
                                if hasRaw && baseline < 0 {
                                    baseline = st.msgs.map { $0.optInt64("id") }.max() ?? 0
                                }
                            }
                            .onChange(of: st.msgs.count) { count in
                                guard count > 0 else { return }
                                let mineLast = st.msgs.last?.optString("who") == "me"
                                if firstScroll {
                                    firstScroll = false
                                    proxy.scrollTo("chat_bottom", anchor: .bottom)
                                } else if nearBottom || mineLast {
                                    withAnimation(.easeOut(duration: 0.28)) {
                                        proxy.scrollTo("chat_bottom", anchor: .bottom)
                                    }
                                }
                            }
                            .onChange(of: typing) { isTyp in
                                if isTyp && nearBottom {
                                    withAnimation(.easeOut(duration: 0.24)) {
                                        proxy.scrollTo("chat_bottom", anchor: .bottom)
                                    }
                                }
                            }

                            if !nearBottom && !st.msgs.isEmpty {
                                Button(action: {
                                    GMHaptic.light()
                                    withAnimation(.easeOut(duration: 0.28)) {
                                        proxy.scrollTo("chat_bottom", anchor: .bottom)
                                    }
                                }) {
                                    ZStack {
                                        Circle()
                                            .fill(GM.card(dark))
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(GM.brand(dark))
                                    }
                                    .frame(width: 42, height: 42)
                                    .overlay(Circle().stroke(GM.line(dark), lineWidth: 1))
                                    .shadow(color: GM.cardShadow(dark), radius: 8, x: 0, y: 3)
                                }
                                .buttonStyle(GMPressableStyle(scale: 0.9, haptic: false))
                                .padding(14)
                                .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }

                    ChatInputBarView(
                        vm: vm,
                        enabled: inputEnabled,
                        hint: hint,
                        onSend: onSend,
                        onImage: onImage,
                        onVoice: onVoice,
                        onTyping: onTyping
                    )
                }
            }
            .background(GM.bg(dark).ignoresSafeArea())

            if let u = previewUrl {
                ChatImagePreviewOverlay(vm: vm, url: u) {
                    previewUrl = nil
                }
                .transition(.opacity)
                .zIndex(50)
            }
        }
    }
}

struct MemberChatScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var confirmEnd: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let st = vm.memberChat
        let info = st.info
        let status = info?.optString("status") ?? ""
        let raw = st.raw
        let maint = raw?.optBool("maint") == true
        let mInfo = raw?.optObj("maint_info")
        let typing = status == "active" && (info?.optBool("typing") == true)
        let sub: String = {
            if st.error != nil { return "Tidak tersedia" }
            if status == "waiting" { return "Antrean ke-\(info?.optInt("position") ?? 0) · estimasi \(info?.optInt("est_min") ?? 0) menit" }
            if status == "active" {
                return typing ? "sedang mengetik…" : "Terhubung dengan \(info?.optString("staff_name") ?? "")"
            }
            let online = raw?.optInt("online") ?? 0
            return online > 0 ? "\(online) staf online" : "Tim support"
        }()
        let greeting = raw?.optString("greeting") ?? ""
        let online = status == "active" || (raw?.optInt("online") ?? 0) > 0
        let notice: String? = st.error ?? (maint
            ? "Live chat sedang maintenance. Coba lagi nanti."
            : (status == "waiting"
                ? "Kamu dalam antrean. Boleh kirim pesan, foto, atau pesan suara sambil menunggu; tim kami akan membalas segera."
                : nil))

        ChatFrameView(
            title: status == "active" ? (info?.optString("staff_name") ?? "Live Chat") : "Live Chat Support",
            sub: sub,
            subTyping: typing,
            online: online,
            avatarName: info?.optString("staff_name") ?? "S",
            avatarUrl: siteUrl(info?.optString("staff_av")),
            onBack: onBack,
            notice: notice,
            emptyTitle: "Halo! Ada yang bisa kami bantu?",
            emptyText: greeting.isEmpty ? "Tulis pesan atau kirim pesan suara untuk memulai chat dengan tim kami." : greeting,
            st: st,
            vm: vm,
            inputEnabled: st.error == nil && !maint,
            hint: "Tulis pesan…",
            typing: typing,
            readUpto: info?.optInt64("read_upto") ?? 0,
            onSend: { vm.chatSend(staff: false, text: $0) },
            onImage: { vm.chatImage(staff: false, imageData: $0) },
            onVoice: { data, dur in vm.chatVoice(staff: false, data: data, durSec: dur) },
            onTyping: { vm.chatTyping(staff: false) },
            showMaint: maint
        ) {
            if status == "active" || status == "waiting" {
                Menu {
                    Button("Akhiri chat", role: .destructive) { confirmEnd = true }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(GM.ink(dark))
                        .frame(width: 36, height: 36)
                }
            }
        } maintContent: {
            if let mj = mInfo {
                MaintPanelJsonView(j: mj)
                    .gmRise(0)
            } else {
                MaintPanelView(
                    title: "Live chat sedang maintenance",
                    message: "Live chat sementara ditutup dan akan dibuka kembali segera.",
                    untilTs: nil,
                    nowTs: Int64(Date().timeIntervalSince1970),
                    countdown: false,
                    tag: "LIVE CHAT MAINTENANCE"
                )
                .gmRise(0)
            }
        }
        .task {
            vm.chatPoll(staff: false, open: true)
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_500_000_000)
                vm.chatPoll(staff: false, open: true)
            }
        }
        .alert("Akhiri chat?", isPresented: $confirmEnd) {
            Button("Akhiri", role: .destructive) { vm.chatEnd() }
            Button("Batal", role: .cancel) {}
        } message: {
            Text("Riwayat chat ini akan dihapus dan percakapan baru mulai dari nol.")
        }
    }
}


// MARK: - Staff Helper Views & Screens

private func panelTone(_ t: String, dark: Bool) -> GMTile {
    switch t {
    case "ok", "green": return GM.tileGreen(dark)
    case "bad", "rose", "danger": return GM.tileRose(dark)
    case "warn", "amber", "gold": return GM.tileAmber(dark)
    case "teal": return GM.tileTeal(dark)
    case "sky": return GM.tileSky(dark)
    case "violet": return GM.tileViolet(dark)
    case "indigo": return GM.tileIndigo(dark)
    case "slate", "off": return GM.tileSlate(dark)
    default: return GM.tileBlue(dark)
    }
}

private func faIcon(_ n: String) -> String {
    switch n {
    case "clipboard-check": return "checkmark.shield.fill"
    case "hand-holding-dollar", "money-bill-transfer": return "banknote.fill"
    case "comments": return "bubble.left.and.bubble.right.fill"
    case "shield-halved": return "shield.lefthalf.filled"
    case "tags", "tag": return "tag.fill"
    case "ban": return "nosign"
    case "gauge-high": return "speedometer"
    case "paper-plane": return "paperplane.fill"
    case "scale-balanced": return "scalemass.fill"
    case "chart-line": return "chart.line.uptrend.xyaxis"
    case "user-shield": return "person.badge.shield.checkmark.fill"
    case "magnifying-glass-chart": return "chart.bar.doc.horizontal.fill"
    case "hard-drive", "database": return "externaldrive.fill"
    case "server": return "server.rack"
    case "trophy": return "trophy.fill"
    case "circle-question": return "questionmark.circle.fill"
    case "gear", "screwdriver-wrench", "wrench": return "wrench.and.screwdriver.fill"
    case "circle-check", "check": return "checkmark.circle.fill"
    case "power-off", "right-from-bracket": return "power"
    case "layer-group": return "square.stack.3d.up.fill"
    case "sliders", "sliders-h": return "slider.horizontal.3"
    case "clock", "calendar-day", "clock-rotate-left": return "clock.fill"
    case "envelope": return "envelope.fill"
    case "users": return "person.2.fill"
    case "user", "right-to-bracket": return "person.fill"
    case "download": return "arrow.down.doc.fill"
    case "eye": return "eye.fill"
    case "bullhorn": return "megaphone.fill"
    case "pen-to-square": return "square.and.pencil"
    case "note-sticky": return "note.text"
    case "dice": return "die.face.5.fill"
    case "laptop": return "laptopcomputer"
    case "mobile-screen": return "iphone"
    case "key": return "key.fill"
    case "lock": return "lock.fill"
    case "unlock": return "lock.open.fill"
    case "rotate", "rotate-left": return "arrow.clockwise"
    case "trash": return "trash.fill"
    case "triangle-exclamation": return "exclamationmark.triangle.fill"
    case "bell": return "bell.fill"
    case "wallet": return "wallet.pass.fill"
    case "gift": return "gift.fill"
    case "folder", "folder-open": return "folder.fill"
    case "file", "file-csv", "file-excel": return "doc.fill"
    case "list-check": return "checklist"
    case "chart-pie": return "chart.pie.fill"
    case "broom", "compress": return "sparkles"
    case "medal": return "medal.fill"
    case "bullseye": return "target"
    case "wand-magic-sparkles": return "wand.and.stars"
    case "calculator": return "plus.forwardslash.minus"
    case "plus": return "plus"
    case "crown": return "crown.fill"
    case "comments-dollar", "forum": return "bubble.left.and.bubble.right.fill"
    case "circle-xmark": return "xmark.circle.fill"
    case "arrow-up": return "arrow.up"
    default: return "info.circle.fill"
    }
}

private struct PillBtn: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    let color: Color
    var enabled: Bool = true
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            Text(text)
                .font(GMFontLoader.shared.font(12, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(enabled ? color : GM.line(dark))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: enabled ? color.opacity(dark ? 0.28 : 0.18) : Color.clear, radius: 5, x: 0, y: 2)
        }
        .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
        .disabled(!enabled)
    }
}

private struct FilterRow: View {
    let options: [(String, String)]
    let selected: String
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(options, id: \.0) { k, label in
                    ChoiceChip(text: label, selected: selected == k) { onSelect(k) }
                }
            }
        }
    }
}

private struct CopyTextRow: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let text: String
    var mono: Bool = true
    var label: String? = nil

    var body: some View {
        let dark = scheme == .dark
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if let label = label {
                    Text(label)
                        .font(.system(size: 10))
                        .foregroundColor(GM.mute(dark))
                }
                Text(text)
                    .font(.system(size: 13, weight: .semibold, design: mono ? .monospaced : .default))
                    .foregroundColor(GM.ink(dark))
            }
            Spacer()
            Button(action: { copyToClipboard(text, vm: vm) }) {
                Image(systemName: "doc.on.doc")
                    .foregroundColor(GM.mute(dark))
                    .padding(6)
            }
        }
    }
}

private struct FlagTag: View {
    let text: String
    let tone: GMTile

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(tone.fg)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(tone.bg)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct HistoryDeleteBar: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selected: Set<Int>
    let finalIds: [Int]
    let noun: String
    let doneWord: String
    let onDelSelected: ([Int]) -> Void
    let onDelAll: (String) -> Void

    @State private var scopeSheet = false
    @State private var pendingScope: String? = nil
    @State private var confirmSel = false

    var body: some View {
        let dark = scheme == .dark
        GCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Hapus riwayat \(noun) (khusus Owner)")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(GM.ink(dark))
                Text("Hilang juga dari riwayat member dan tidak bisa dikembalikan. Saldo member tidak berubah.")
                    .font(.system(size: 12))
                    .foregroundColor(GM.mute(dark))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        if !finalIds.isEmpty {
                            let allSelected = selected.count == finalIds.count
                            PillBtn(text: allSelected ? "Batal pilih" : "Pilih semua yang selesai", color: GM.mute(dark)) {
                                if allSelected { selected.removeAll() } else { selected = Set(finalIds) }
                            }
                        }
                        if !selected.isEmpty {
                            PillBtn(text: "Hapus \(selected.count) terpilih", color: GM.rose(dark)) { confirmSel = true }
                        }
                        PillBtn(text: "Hapus semua…", color: GM.rose(dark)) { scopeSheet = true }
                    }
                }
            }
        }
        .alert("Konfirmasi", isPresented: $confirmSel) {
            Button("Ya", role: .destructive) { onDelSelected(Array(selected)) }
            Button("Batal", role: .cancel) {}
        } message: {
            Text("Hapus \(selected.count) riwayat \(noun) yang dipilih? Tidak bisa dikembalikan. Saldo member tidak berubah.")
        }
        .confirmationDialog("Hapus semua riwayat \(noun)", isPresented: $scopeSheet, titleVisibility: .visible) {
            Button("Semua \(doneWord)") { pendingScope = "approved" }
            Button("Semua Ditolak") { pendingScope = "rejected" }
            Button("\(doneWord) + Ditolak") { pendingScope = "both" }
            Button("Batal", role: .cancel) {}
        } message: {
            Text("Pilih status yang dihapus. Berlaku untuk SEMUA data, bukan hanya yang tampil di layar ini.")
        }
        .alert("Konfirmasi", isPresented: Binding(
            get: { pendingScope != nil },
            set: { if !$0 { pendingScope = nil } }
        )) {
            Button("Ya", role: .destructive) {
                if let sc = pendingScope {
                    pendingScope = nil
                    onDelAll(sc)
                }
            }
            Button("Batal", role: .cancel) { pendingScope = nil }
        } message: {
            Text("Hapus SEMUA riwayat \(noun) dengan status yang dipilih? Tidak bisa dikembalikan. Saldo member tidak berubah.")
        }
    }
}

private struct ReasonSheet: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let templates: [String]
    let withBlacklist: Bool
    let onConfirm: (String, Bool) -> Void
    let onDismiss: () -> Void

    @State private var reason: String = ""
    @State private var blacklist: Bool = false

    var body: some View {
        let dark = scheme == .dark
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if !templates.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(templates, id: \.self) { t in
                                    ChoiceChip(text: t, selected: reason == t) { reason = t }
                                }
                            }
                        }
                    }
                    GField(
                        text: Binding(get: { reason }, set: { reason = String($0.prefix(200)) }),
                        label: "Alasan (opsional)"
                    )
                    if withBlacklist {
                        Toggle("Masukkan email ke daftar hitam", isOn: $blacklist)
                            .font(.system(size: 13))
                            .foregroundColor(GM.ink2(dark))
                    }
                    GButton(text: "Tolak", color: GM.rose(dark)) {
                        onDismiss()
                        onConfirm(reason.trimmingCharacters(in: .whitespacesAndNewlines), blacklist)
                    }
                }
                .padding(20)
            }
            .background(GM.bg(dark))
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Batal") { onDismiss() }
                }
            }
        }
    }
}

struct StaffCardView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel

    var body: some View {
        let dark = scheme == .dark
        let c = vm.data["s_overview"]?.optObj("counts")
        Button(action: { vm.open(.staff) }) {
            GCard {
                HStack(spacing: 12) {
                    TileView(icon: "shield.lefthalf.filled", tile: GM.tileIndigo(dark))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Panel Staf")
                            .font(GMFontLoader.shared.font(15, weight: .heavy))
                            .foregroundColor(GM.ink(dark))
                        Text(c == nil
                            ? "Ketuk untuk membuka"
                            : "\(c?.optInt("review") ?? 0) setoran · \(c?.optInt("withdrawals") ?? 0) withdraw · \(c?.optInt("chat_waiting") ?? 0) chat menunggu")
                            .font(GMFontLoader.shared.font(12))
                            .foregroundColor(GM.mute(dark))
                    }
                    Spacer()
                    if vm.staffBadge > 0 {
                        Text("\(vm.staffBadge)")
                            .font(GMFontLoader.shared.font(12, weight: .bold))
                            .monospacedDigit()
                            .foregroundColor(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(GM.rose(dark))
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .buttonStyle(GMPressableStyle(scale: 0.97, haptic: true))
    }
}

struct StaffHubScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let o = vm.data["s_overview"]

        SubScaffold(title: "Panel Staf", onBack: onBack) {
            HeroView(icon: "shield.lefthalf.filled", title: "Panel Staf", sub: "Masuk sebagai \(vm.staffRole.capitalized)", tile: GM.tileIndigo(dark))
                .gmRise(0)

            if let o = o {
                let perms = o.strs("perms")
                let c = o.optObj("counts")
                let t = o.optObj("today")

                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Perlu ditangani")
                        HStack(spacing: 10) {
                            if perms.contains("review") {
                                StatBoxView(label: "Setoran", n: c?.optInt("review") ?? 0, tile: GM.tileAmber(dark)) { vm.open(.staffReview) }
                            }
                            if perms.contains("withdrawals") {
                                StatBoxView(label: "Withdraw", n: c?.optInt("withdrawals") ?? 0, tile: GM.tileGreen(dark)) { vm.open(.staffWd) }
                            }
                        }
                        HStack(spacing: 10) {
                            if perms.contains("banding") {
                                StatBoxView(label: "Banding", n: c?.optInt("appeals") ?? 0, tile: GM.tileRose(dark)) { vm.open(.staffAppeals) }
                            }
                            if perms.contains("chat_admin") {
                                StatBoxView(label: "Chat menunggu", n: c?.optInt("chat_waiting") ?? 0, tile: GM.tileBlue(dark)) { vm.open(.staffChat) }
                            }
                        }
                    }
                }
                .gmRise(1)

                GCard {
                    Text("Hari ini: \(t?.optInt("approved") ?? 0) setoran disetujui · \(t?.optInt("new_members") ?? 0) member baru · \(formatRp(t?.optInt64("paid") ?? 0)) dibayar")
                        .font(GMFontLoader.shared.font(13))
                        .foregroundColor(GM.ink2(dark))
                }
                .gmRise(2)

                GCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionTitle(text: "Menu staf")
                        let menus = o.objs("menus")
                        let items: [MenuItem] = {
                            if !menus.isEmpty {
                                return menus.map { m in
                                    MenuItem(
                                        icon: faIcon(m.optString("icon")),
                                        tile: panelTone(m.optString("color"), dark: dark),
                                        label: m.optString("label")
                                    ) { vm.openMenu(m.optString("key")) }
                                }
                            } else {
                                var fb: [MenuItem] = []
                                if perms.contains("review") { fb.append(MenuItem(icon: "checkmark.shield.fill", tile: GM.tileAmber(dark), label: "Review") { vm.open(.staffReview) }) }
                                if perms.contains("withdrawals") { fb.append(MenuItem(icon: "banknote.fill", tile: GM.tileGreen(dark), label: "Withdraw") { vm.open(.staffWd) }) }
                                if perms.contains("chat_admin") { fb.append(MenuItem(icon: "bubble.left.and.bubble.right.fill", tile: GM.tileBlue(dark), label: "Live Chat") { vm.open(.staffChat) }) }
                                if perms.contains("banding") { fb.append(MenuItem(icon: "scalemass.fill", tile: GM.tileRose(dark), label: "Banding") { vm.open(.staffAppeals) }) }
                                if perms.contains("users") { fb.append(MenuItem(icon: "person.2.fill", tile: GM.tileViolet(dark), label: "Pengguna") { vm.open(.staffUsers) }) }
                                if perms.contains("pengumuman") { fb.append(MenuItem(icon: "megaphone.fill", tile: GM.tileSky(dark), label: "Pengumuman") { vm.open(.staffAnn) }) }
                                if perms.contains("stats") { fb.append(MenuItem(icon: "chart.bar.fill", tile: GM.tileIndigo(dark), label: "Statistik") { vm.open(.staffStats) }) }
                                if perms.contains("kelola_blacklist") { fb.append(MenuItem(icon: "nosign", tile: GM.tileSlate(dark), label: "Daftar Hitam") { vm.open(.staffBlacklist) }) }
                                if perms.contains("audit") { fb.append(MenuItem(icon: "clock.arrow.circlepath", tile: GM.tileTeal(dark), label: "Log") { vm.open(.staffAudit) }) }
                                return fb
                            }
                        }()
                        MenuGridView(items: items)
                    }
                }
                .gmRise(3)
            } else {
                SkeletonBlock(height: 140).gmRise(1)
                SkeletonBlock(height: 200).gmRise(2)
            }
        }
    }
}

private struct StatBoxView: View {
    @Environment(\.colorScheme) private var scheme
    let label: String
    let n: Int
    let tile: GMTile
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                AnimatedIntText(target: Int64(n))
                    .font(GMFontLoader.shared.font(26, weight: .heavy))
                    .foregroundColor(tile.fg)
                Text(label)
                    .font(GMFontLoader.shared.font(12))
                    .foregroundColor(GM.ink2(dark))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tile.bg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(tile.fg.opacity(dark ? 0.22 : 0.14), lineWidth: 1)
            )
        }
        .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
    }
}

struct StaffReviewScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    @State private var filter: String = "pending"
    @State private var q: String = ""
    @State private var selected: Set<Int> = []
    @State private var delSel: Set<Int> = []
    @State private var rejectFor: [Int]? = nil
    @State private var confirmInfo: (String, () -> Void)? = nil

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_review"]
        let cnt = d?.optObj("counts")

        SubScaffold(title: "Review Setoran", onBack: onBack) {
            FilterRow(
                options: [
                    ("pending", "Menunggu (\(cnt?.optInt("pending") ?? 0))"),
                    ("approved", "Disetujui (\(cnt?.optInt("approved") ?? 0))"),
                    ("rejected", "Ditolak (\(cnt?.optInt("rejected") ?? 0))"),
                    ("all", "Semua")
                ],
                selected: filter
            ) { filter = $0 }

            GField(text: $q, label: "Cari nama atau email", icon: "magnifyingglass")

            if !selected.isEmpty {
                GCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(selected.count) dipilih")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                        HStack(spacing: 8) {
                            PillBtn(text: "ACC terpilih", color: GM.green(dark)) {
                                let ids = Array(selected)
                                confirmInfo = ("ACC \(ids.count) setoran sekaligus?", {
                                    vm.sact("review_act", body: ["action": "bulk_approve", "ids": ids], refresh: ["review"])
                                    selected.removeAll()
                                })
                            }
                            PillBtn(text: "Tolak terpilih", color: GM.rose(dark)) {
                                rejectFor = Array(selected)
                            }
                        }
                    }
                }
            }

            if let d = d {
                let rows = d.objs("rows")
                if rows.isEmpty {
                    GCard { EmptyStateView(icon: "checkmark.shield.fill", text: "Tidak ada setoran pada filter ini.") }
                }
                let pendingIds = rows.filter { $0.optString("status") == "pending" }.map { $0.optInt("id") }
                if pendingIds.count > 1 {
                    let allPicked = selected.count == pendingIds.count
                    Button(allPicked ? "Batal pilih semua" : "Pilih semua menunggu") {
                        if allPicked { selected.removeAll() } else { selected = Set(pendingIds) }
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(GM.brand(dark))
                }

                if d.optBool("can_delete") && filter != "pending" {
                    let doneIds = rows.filter { $0.optString("status") != "pending" }.map { $0.optInt("id") }
                    HistoryDeleteBar(
                        selected: $delSel,
                        finalIds: doneIds,
                        noun: "setoran",
                        doneWord: "Disetujui",
                        onDelSelected: { ids in
                            vm.sact("review_act", body: ["action": "del_selected", "del_ids": ids], refresh: ["review"])
                            delSel.removeAll()
                        },
                        onDelAll: { sc in
                            vm.sact("review_act", body: ["action": "del_all", "scope": sc], refresh: ["review"])
                            delSel.removeAll()
                        }
                    )
                }

                ForEach(Array(rows.enumerated()), id: \.offset) { rowIdx, r in
                    let id = r.optInt("id")
                    let isPending = r.optString("status") == "pending"
                    GCard {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                if isPending {
                                    Button(action: {
                                        GMHaptic.selection()
                                        if selected.contains(id) { selected.remove(id) } else { selected.insert(id) }
                                    }) {
                                        Image(systemName: selected.contains(id) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(selected.contains(id) ? GM.brand(dark) : GM.mute(dark))
                                    }
                                } else if d.optBool("can_delete") {
                                    Button(action: {
                                        GMHaptic.selection()
                                        if delSel.contains(id) { delSel.remove(id) } else { delSel.insert(id) }
                                    }) {
                                        Image(systemName: delSel.contains(id) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(delSel.contains(id) ? GM.rose(dark) : GM.mute(dark))
                                    }
                                }
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(r.optString("name"))
                                        .font(GMFontLoader.shared.font(14, weight: .bold))
                                        .foregroundColor(GM.ink(dark))
                                    let rev = r.str("reviewer").map { " · oleh \($0)" } ?? ""
                                    Text(r.optString("time") + rev)
                                        .font(GMFontLoader.shared.font(11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                Spacer()
                                StatusPill(status: r.optString("status"))
                            }

                            CopyTextRow(vm: vm, text: r.optString("email"), label: "EMAIL")
                            CopyTextRow(vm: vm, text: r.optString("password"), label: "PASSWORD")

                            if let reason = r.str("reason"), !reason.isEmpty {
                                Text("Alasan: \(reason)")
                                    .font(GMFontLoader.shared.font(12))
                                    .foregroundColor(GM.rose(dark))
                            }

                            if isPending {
                                HStack(spacing: 8) {
                                    PillBtn(text: "ACC", color: GM.green(dark)) {
                                        confirmInfo = ("ACC \(r.optString("email"))? Saldo pengaju bertambah.", {
                                            vm.sact("review_act", body: ["action": "approve", "id": id], refresh: ["review"])
                                        })
                                    }
                                    PillBtn(text: "Tolak", color: GM.rose(dark)) { rejectFor = [id] }
                                    if r.optInt("user_id") > 0 {
                                        PillBtn(text: "Catatan", color: GM.mute(dark)) {
                                            vm.openPanel("catatan", query: "&u=\(r.optInt("user_id"))")
                                        }
                                    }
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                    .gmRise(min(rowIdx, 6))
                }
            } else {
                SkeletonList(count: 4, height: 120)
            }
        }
        .task(id: "\(filter)|\(q)") {
            if !q.isEmpty { try? await Task.sleep(nanoseconds: 350_000_000) }
            if Task.isCancelled { return }
            selected.removeAll()
            delSel.removeAll()
            vm.sload("review", extra: "&status=\(filter)&q=\(urlEncode(q))")
        }
        .sheet(isPresented: Binding(
            get: { rejectFor != nil },
            set: { if !$0 { rejectFor = nil } }
        )) {
            if let ids = rejectFor {
                ReasonSheet(
                    title: "Tolak \(ids.count) setoran",
                    templates: d?.strs("templates") ?? [],
                    withBlacklist: ids.count == 1,
                    onConfirm: { reason, bl in
                        if ids.count == 1 {
                            vm.sact("review_act", body: ["action": bl ? "reject_bl" : "reject", "id": ids[0], "reason": reason], refresh: ["review"])
                        } else {
                            vm.sact("review_act", body: ["action": "bulk_reject", "ids": ids, "reason": reason], refresh: ["review"])
                        }
                        selected.removeAll()
                    },
                    onDismiss: { rejectFor = nil }
                )
            }
        }
        .alert("Konfirmasi", isPresented: Binding(
            get: { confirmInfo != nil },
            set: { if !$0 { confirmInfo = nil } }
        )) {
            Button("Ya") {
                let act = confirmInfo?.1
                confirmInfo = nil
                act?()
            }
            Button("Batal", role: .cancel) { confirmInfo = nil }
        } message: {
            Text(confirmInfo?.0 ?? "")
        }
    }
}

struct StaffWdScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    @State private var filter: String = "open"
    @State private var delSel: Set<Int> = []
    @State private var rejectFor: Int? = nil
    @State private var confirmInfo: (String, () -> Void)? = nil
    @State private var proofView: String? = nil
    @State private var proofs: [Int: Data] = [:]
    @State private var targetId: Int = 0
    @State private var pickedProof: PhotosPickerItem? = nil

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_wd"]
        let cnt = d?.optObj("counts")

        SubScaffold(title: "Withdraw", onBack: onBack) {
            FilterRow(
                options: [
                    ("open", "Perlu diproses"),
                    ("paid", "Dibayar (\(cnt?.optInt("paid") ?? 0))"),
                    ("rejected", "Ditolak (\(cnt?.optInt("rejected") ?? 0))"),
                    ("all", "Semua")
                ],
                selected: filter
            ) {
                filter = $0
                delSel.removeAll()
            }

            if let d = d {
                let rows = d.objs("rows").filter { r in
                    let s = r.optString("status")
                    switch filter {
                    case "open": return s == "pending" || s == "processing"
                    case "all": return true
                    default: return s == filter
                    }
                }
                if rows.isEmpty {
                    GCard { EmptyStateView(icon: "banknote.fill", text: "Tidak ada withdraw pada filter ini.") }
                }

                if d.optBool("can_delete") && filter != "open" {
                    let doneIds = rows.filter { $0.optString("status") == "paid" || $0.optString("status") == "rejected" }.map { $0.optInt("id") }
                    HistoryDeleteBar(
                        selected: $delSel,
                        finalIds: doneIds,
                        noun: "withdraw",
                        doneWord: "Dibayar",
                        onDelSelected: { ids in
                            vm.sact("wd_act", body: ["action": "del_selected", "del_ids": ids], refresh: ["wd"])
                            delSel.removeAll()
                        },
                        onDelAll: { sc in
                            vm.sact("wd_act", body: ["action": "del_all", "scope": sc], refresh: ["wd"])
                            delSel.removeAll()
                        }
                    )
                }

                ForEach(Array(rows.enumerated()), id: \.offset) { rowIdx, r in
                    let id = r.optInt("id")
                    let ui = r.optString("ui")
                    let st = r.optString("status")
                    let isOpen = st == "pending" || st == "processing"

                    GCard {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 10) {
                                if d.optBool("can_delete") && (st == "paid" || st == "rejected") {
                                    Button(action: {
                                        GMHaptic.selection()
                                        if delSel.contains(id) { delSel.remove(id) } else { delSel.insert(id) }
                                    }) {
                                        Image(systemName: delSel.contains(id) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(delSel.contains(id) ? GM.rose(dark) : GM.mute(dark))
                                    }
                                }
                                TileView(icon: "wallet.pass.fill", tile: GM.tileGreen(dark), size: 40)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(r.optString("name"))
                                        .font(GMFontLoader.shared.font(14, weight: .bold))
                                        .foregroundColor(GM.ink(dark))
                                    let rev = r.str("reviewer").map { " · \($0)" } ?? ""
                                    Text(r.optString("time") + rev)
                                        .font(GMFontLoader.shared.font(11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text(formatRp(r.optInt64("amount")))
                                        .font(GMFontLoader.shared.font(15, weight: .heavy))
                                        .monospacedDigit()
                                        .foregroundColor(GM.ink(dark))
                                    StatusPill(status: st)
                                }
                            }

                            if !r.optString("account_name").isEmpty {
                                CopyTextRow(vm: vm, text: r.optString("account_name"), mono: false, label: "ATAS NAMA")
                            }
                            CopyTextRow(vm: vm, text: r.optString("account"), label: "\(r.optString("method").uppercased()) · NO. REKENING")

                            if r.optBool("needs_owner") {
                                Text("Perlu persetujuan Owner")
                                    .font(GMFontLoader.shared.font(12, weight: .bold))
                                    .foregroundColor(GM.tileAmber(dark).fg)
                            }
                            if r.optBool("two_step") {
                                let app = r.str("approver").map { " (tahap 1: \($0))" } ?? ""
                                Text("Nominal besar: perlu persetujuan 2 tahap\(app)")
                                    .font(GMFontLoader.shared.font(12))
                                    .foregroundColor(GM.tileAmber(dark).fg)
                            }
                            if let reason = r.str("reason"), !reason.isEmpty {
                                Text("Alasan: \(reason)")
                                    .font(GMFontLoader.shared.font(12))
                                    .foregroundColor(GM.rose(dark))
                            }
                            if let pUrl = r.str("proof_url"), !pUrl.isEmpty {
                                Button("Lihat bukti transfer") { proofView = pUrl }
                                    .font(GMFontLoader.shared.font(13, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                            }

                            if isOpen {
                                Group {
                                    if ui == "wait_owner" {
                                        Text("Menunggu persetujuan Owner.")
                                            .font(GMFontLoader.shared.font(12))
                                            .foregroundColor(GM.mute(dark))
                                    } else if ui == "wait_other" {
                                        Text("Menunggu staf lain/Owner untuk membayar.")
                                            .font(GMFontLoader.shared.font(12))
                                            .foregroundColor(GM.mute(dark))
                                    } else if ui == "approve1" {
                                        HStack(spacing: 8) {
                                            PillBtn(text: "Setujui tahap 1", color: GM.green(dark)) {
                                                vm.sact("wd_act", body: ["id": id, "action": "approve1"], refresh: ["wd"])
                                            }
                                            PillBtn(text: "Tolak", color: GM.rose(dark)) { rejectFor = id }
                                        }
                                    } else {
                                        VStack(alignment: .leading, spacing: 8) {
                                            ScrollView(.horizontal, showsIndicators: false) {
                                                HStack(spacing: 8) {
                                                    if r.optBool("owner_ok") {
                                                        PillBtn(text: "Setujui (Owner)", color: GM.brand(dark)) {
                                                            vm.sact("wd_act", body: ["id": id, "action": "owner_ok"], refresh: ["wd"])
                                                        }
                                                    }
                                                    if st == "pending" && !r.optBool("owner_ok") {
                                                        PillBtn(text: "Proses", color: GM.tileSky(dark).fg) {
                                                            vm.sact("wd_act", body: ["id": id, "action": "processing"], refresh: ["wd"])
                                                        }
                                                    }
                                                    PhotosPicker(selection: $pickedProof, matching: .images) {
                                                        Text(proofs[id] != nil ? "Bukti dipilih ✓" : "Pilih bukti")
                                                            .font(GMFontLoader.shared.font(12, weight: .bold))
                                                            .foregroundColor(.white)
                                                            .padding(.horizontal, 14)
                                                            .padding(.vertical, 9)
                                                            .background(GM.mute(dark))
                                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                                    }
                                                    .simultaneousGesture(TapGesture().onEnded { targetId = id })
                                                }
                                            }
                                            HStack(spacing: 8) {
                                                PillBtn(text: "Dibayar", color: GM.green(dark)) {
                                                    confirmInfo = ("Tandai \(formatRp(r.optInt64("amount"))) untuk \(r.optString("name")) sudah dibayar?", {
                                                        if let imgData = proofs[id] {
                                                            vm.upload(
                                                                ep: "staff.php",
                                                                action: "wd_act",
                                                                fields: ["id": "\(id)", "action": "paid"],
                                                                fileField: "proof",
                                                                imageData: imgData,
                                                                refresh: ["s_wd"],
                                                                successTitle: "Dibayar"
                                                            )
                                                        } else {
                                                            vm.sact("wd_act", body: ["id": id, "action": "paid"], refresh: ["wd"], successTitle: "Dibayar")
                                                        }
                                                        proofs.removeValue(forKey: id)
                                                    })
                                                }
                                                PillBtn(text: "Tolak", color: GM.rose(dark)) { rejectFor = id }
                                            }
                                        }
                                    }
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                    .gmRise(min(rowIdx, 6))
                }
            } else {
                SkeletonList(count: 3, height: 150)
            }
        }
        .onChange(of: pickedProof) { item in
            guard let item = item, targetId > 0 else { return }
            let captureId = targetId
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    proofs[captureId] = data
                }
                pickedProof = nil
            }
        }
        .sheet(isPresented: Binding(
            get: { rejectFor != nil },
            set: { if !$0 { rejectFor = nil } }
        )) {
            if let id = rejectFor {
                ReasonSheet(
                    title: "Tolak withdraw",
                    templates: d?.strs("templates") ?? [],
                    withBlacklist: false,
                    onConfirm: { reason, _ in
                        vm.sact("wd_act", body: ["id": id, "action": "reject", "reason": reason], refresh: ["wd"])
                    },
                    onDismiss: { rejectFor = nil }
                )
            }
        }
        .sheet(isPresented: Binding(
            get: { proofView != nil },
            set: { if !$0 { proofView = nil } }
        )) {
            if let u = proofView {
                NavigationStack {
                    AuthAsyncImage(urlString: GMConfig.baseURL + u, token: vm.authToken(), fallbackText: "Bukti", contentMode: .fit)
                        .padding()
                        .navigationTitle("Bukti Transfer")
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button("Tutup") { proofView = nil }
                            }
                        }
                }
            }
        }
        .alert("Konfirmasi", isPresented: Binding(
            get: { confirmInfo != nil },
            set: { if !$0 { confirmInfo = nil } }
        )) {
            Button("Ya") {
                let act = confirmInfo?.1
                confirmInfo = nil
                act?()
            }
            Button("Batal", role: .cancel) { confirmInfo = nil }
        } message: {
            Text(confirmInfo?.0 ?? "")
        }
    }
}

struct StaffInboxScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_threads"]

        SubScaffold(title: "Live Chat", onBack: onBack) {
            if let d = d {
                NoticeView(text: "\(d.optInt("online")) staf online · maksimal \(d.optInt("max")) chat sekaligus per staf.", tile: GM.tileBlue(dark))
                    .gmRise(0)

                let waiting = d.objs("waiting")
                let mine = d.objs("mine")
                let others = d.objs("others")

                SectionTitle(text: "Menunggu antrean (\(waiting.count))")
                if waiting.isEmpty {
                    GCard { EmptyStateView(icon: "paperplane.fill", text: "Tidak ada antrean. Semua sudah ditangani.") }
                        .gmRise(1)
                } else {
                    ForEach(Array(waiting.enumerated()), id: \.offset) { idx, t in
                        ThreadRowView(vm: vm, t: t, actionLabel: "Ambil", color: GM.brand(dark)) {
                            vm.staffClaim(id: t.optInt("id"), openAfter: true)
                        }
                        .gmRise(min(idx + 1, 6))
                    }
                }

                SectionTitle(text: "Chat saya (\(mine.count))")
                if mine.isEmpty {
                    GCard { EmptyStateView(icon: "paperplane.fill", text: "Belum ada chat yang kamu tangani.") }
                        .gmRise(2)
                } else {
                    ForEach(Array(mine.enumerated()), id: \.offset) { idx, t in
                        ThreadRowView(vm: vm, t: t, actionLabel: "Buka", color: GM.green(dark)) {
                            vm.openChatRoom(t.optInt("id"))
                        }
                        .gmRise(min(idx + 2, 6))
                    }
                }

                if d.optBool("can_all") {
                    SectionTitle(text: "Ditangani staf lain (\(others.count))")
                    ForEach(Array(others.enumerated()), id: \.offset) { idx, t in
                        ThreadRowView(vm: vm, t: t, actionLabel: "Ambil alih", color: GM.tileAmber(dark).fg) {
                            vm.staffClaim(id: t.optInt("id"), openAfter: true)
                        }
                        .gmRise(min(idx + 3, 6))
                    }
                }
            } else {
                SkeletonList(count: 3, height: 80)
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                vm.loadThreads()
            }
        }
    }
}

private struct ThreadRowView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let t: JObj
    let actionLabel: String
    let color: Color
    let onClick: () -> Void

    var body: some View {
        let dark = scheme == .dark
        GCard {
            HStack(spacing: 12) {
                AvatarView(name: t.optString("name"), url: siteUrl(t.optString("av")), token: vm.authToken(), size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(t.optString("name"))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                            .lineLimit(1)
                        if t.optInt("unread") > 0 {
                            Text("\(t.optInt("unread"))")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(GM.rose(dark))
                                .clipShape(Capsule())
                        }
                    }
                    let preview = t.optString("preview")
                    Text(preview.isEmpty ? t.optString("email") : preview)
                        .font(.system(size: 12))
                        .foregroundColor(GM.mute(dark))
                        .lineLimit(1)
                    let staff = t.optString("staff_name")
                    let suffix = (!staff.isEmpty && t.optString("status") == "active") ? " · \(staff)" : ""
                    Text("sejak \(t.optString("since"))\(suffix)")
                        .font(.system(size: 11))
                        .foregroundColor(GM.mute(dark))
                }
                Spacer()
                PillBtn(text: actionLabel, color: color, action: onClick)
            }
        }
    }
}

struct StaffRoomScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var confirmAction: String? = nil

    var body: some View {
        let dark = scheme == .dark
        let st = vm.staffChat
        let info = st.info
        let myId = vm.home?.optObj("user")?.optInt("id") ?? -1
        let status = info?.optString("status") ?? ""
        let mine = info != nil && status == "active" && !(info?.isNull("staff_id") ?? true) && (info?.optInt("staff_id") == myId)
        let typing = info?.optBool("typing") == true
        let sub: String = {
            if info == nil { return "Memuat…" }
            if typing { return "sedang mengetik…" }
            if status == "waiting" { return "Menunggu diambil · \(info?.optString("email") ?? "")" }
            return info?.optString("email") ?? ""
        }()
        let notice: String? = st.error ?? ((info != nil && !mine && status != "waiting")
            ? "Chat ini ditangani staf lain."
            : (status == "waiting" ? "Ambil chat ini dulu untuk membalas." : nil))

        ChatFrameView(
            title: info?.optString("name") ?? "Chat",
            sub: sub,
            subTyping: typing,
            online: status == "active",
            avatarName: info?.optString("name") ?? "?",
            avatarUrl: siteUrl(info?.optString("av")),
            onBack: onBack,
            notice: notice,
            emptyTitle: "Belum ada pesan",
            emptyText: "Percakapan ini masih kosong. Ambil chat lalu balas dengan teks, foto, atau pesan suara.",
            st: st,
            vm: vm,
            inputEnabled: st.error == nil && mine,
            hint: mine ? "Balas pesan…" : "Ambil chat dulu untuk membalas",
            typing: typing,
            readUpto: info?.optInt64("read_upto") ?? 0,
            onSend: { vm.chatSend(staff: true, text: $0) },
            onImage: { vm.chatImage(staff: true, imageData: $0) },
            onVoice: { data, dur in vm.chatVoice(staff: true, data: data, durSec: dur) },
            onTyping: { vm.chatTyping(staff: true) },
            showMaint: false
        ) {
            HStack(spacing: 4) {
                if status == "waiting" {
                    Button("Ambil") { vm.staffClaim(id: vm.staffThreadId, openAfter: false) }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(GM.brand(dark))
                }
                Menu {
                    Button("Kembalikan ke antrean") { confirmAction = "release" }
                    Button("Akhiri chat", role: .destructive) { confirmAction = "close" }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(GM.ink(dark))
                        .frame(width: 36, height: 36)
                }
            }
        } maintContent: {
            EmptyView()
        }
        .task(id: vm.staffThreadId) {
            vm.chatPoll(staff: true, open: true)
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_500_000_000)
                vm.chatPoll(staff: true, open: true)
            }
        }
        .alert(confirmAction == "close" ? "Akhiri chat?" : "Kembalikan ke antrean?", isPresented: Binding(
            get: { confirmAction != nil },
            set: { if !$0 { confirmAction = nil } }
        )) {
            Button("Ya", role: .destructive) {
                if let a = confirmAction {
                    confirmAction = nil
                    vm.staffRoomAction(a)
                }
            }
            Button("Batal", role: .cancel) { confirmAction = nil }
        } message: {
            Text(confirmAction == "close" ? "Semua pesan chat ini dihapus." : "Staf lain bisa mengambil chat ini.")
        }
    }
}

struct StaffAppealsScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var replies: [Int: String] = [:]

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_appeals"]

        SubScaffold(title: "Banding", onBack: onBack) {
            if let d = d {
                let pending = d.objs("pending")
                let done = d.objs("done")
                SectionTitle(text: "Menunggu keputusan (\(pending.count))")
                if pending.isEmpty {
                    GCard { EmptyStateView(icon: "scalemass.fill", text: "Tidak ada banding yang menunggu.") }
                }
                ForEach(Array(pending.enumerated()), id: \.offset) { rowIdx, a in
                    let id = a.optInt("id")
                    GCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(a.optString("name"))
                                .font(GMFontLoader.shared.font(15, weight: .bold))
                                .foregroundColor(GM.ink(dark))
                            CopyTextRow(vm: vm, text: a.optString("email"), label: "EMAIL")
                            let rejBy = a.str("rejected_by").map { " oleh \($0)" } ?? ""
                            let rejReason = a.str("reject_reason").map { ": \($0)" } ?? ""
                            Text("Ditolak\(rejBy)\(rejReason)")
                                .font(GMFontLoader.shared.font(12))
                                .foregroundColor(GM.rose(dark))
                            Text("“\(a.optString("message"))”")
                                .font(GMFontLoader.shared.font(13))
                                .foregroundColor(GM.ink2(dark))
                            Text(a.optString("time"))
                                .font(GMFontLoader.shared.font(11))
                                .foregroundColor(GM.mute(dark))

                            GField(
                                text: Binding(
                                    get: { replies[id] ?? "" },
                                    set: { replies[id] = String($0.prefix(200)) }
                                ),
                                label: "Balasan untuk member (opsional)"
                            )
                            HStack(spacing: 8) {
                                PillBtn(text: "Terima (periksa ulang)", color: GM.green(dark)) {
                                    vm.sact("appeal_decide", body: ["id": id, "decision": "accept", "reply": replies[id] ?? ""], refresh: ["appeals"])
                                }
                                PillBtn(text: "Tolak", color: GM.rose(dark)) {
                                    vm.sact("appeal_decide", body: ["id": id, "decision": "reject", "reply": replies[id] ?? ""], refresh: ["appeals"])
                                }
                            }
                        }
                    }
                    .gmRise(min(rowIdx, 6))
                }
                if !done.isEmpty {
                    SectionTitle(text: "Sudah diputuskan")
                    GCard {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(done.enumerated()), id: \.offset) { _, a in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(a.optString("name")) · \(a.optString("email"))")
                                        .font(GMFontLoader.shared.font(13, weight: .semibold))
                                        .foregroundColor(GM.ink(dark))
                                    let replyPart = a.str("reply").map { " — \($0)" } ?? ""
                                    Text((a.optBool("accepted") ? "Diterima" : "Ditolak") + replyPart + " · " + a.optString("time"))
                                        .font(GMFontLoader.shared.font(11))
                                        .foregroundColor(GM.mute(dark))
                                }
                            }
                        }
                    }
                    .gmRise(3)
                }
            } else {
                SkeletonList(count: 3, height: 150)
            }
        }
    }
}

struct StaffUsersScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    @State private var q: String = ""
    @State private var role: String = ""
    @State private var flag: String = ""
    @State private var selectedUser: JObj? = nil

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_users"]
        let c = d?.optObj("counts")

        SubScaffold(title: "Pengguna", onBack: onBack) {
            FilterRow(
                options: [
                    ("", "Semua"),
                    ("member", "Member (\(c?.optInt("member") ?? 0))"),
                    ("reseller", "Reseller (\(c?.optInt("reseller") ?? 0))"),
                    ("admin", "Admin (\(c?.optInt("admin") ?? 0))"),
                    ("owner", "Owner")
                ],
                selected: role
            ) { role = $0 }

            FilterRow(
                options: [
                    ("", "Semua status"),
                    ("dup", "Terduga ganda (\(c?.optInt("dup") ?? 0))"),
                    ("risk", "Berisiko (\(c?.optInt("risk") ?? 0))"),
                    ("blocked", "Diblokir (\(c?.optInt("blocked") ?? 0))")
                ],
                selected: flag
            ) { flag = $0 }

            GField(text: $q, label: "Cari nama atau email", icon: "magnifyingglass")

            if let d = d {
                let rows = d.objs("rows")
                if rows.isEmpty {
                    GCard { EmptyStateView(icon: "person.2.fill", text: "Pengguna tidak ditemukan.") }
                        .gmRise(0)
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { rowIdx, u in
                        Button(action: { selectedUser = u }) {
                            GCard {
                                HStack(spacing: 12) {
                                    AvatarView(name: u.optString("name"), url: u.str("avatar_url"), token: vm.authToken(), size: 44)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(u.optString("name"))
                                            .font(GMFontLoader.shared.font(14, weight: .bold))
                                            .foregroundColor(GM.ink(dark))
                                            .lineLimit(1)
                                        Text(u.optString("email"))
                                            .font(GMFontLoader.shared.font(12))
                                            .foregroundColor(GM.mute(dark))
                                            .lineLimit(1)
                                        Text("\(u.optString("role").capitalized) · \(formatRp(u.optInt64("balance"))) · referral \(formatRp(u.optInt64("ref_balance"))) · gabung \(u.optString("joined"))")
                                            .font(GMFontLoader.shared.font(11))
                                            .foregroundColor(GM.ink2(dark))
                                            .multilineTextAlignment(.leading)

                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 6) {
                                                if u.optBool("is_root") { FlagTag(text: "Root", tone: GM.tileViolet(dark)) }
                                                if u.optBool("blocked") { FlagTag(text: "Diblokir", tone: GM.tileRose(dark)) }
                                                if u.optInt("dup_dev") > 0 {
                                                    FlagTag(text: "Perangkat sama \(u.optInt("dup_dev")) akun", tone: GM.tileAmber(dark))
                                                } else if u.optInt("dup_ip") > 0 {
                                                    FlagTag(text: "IP daftar sama", tone: GM.tileSky(dark))
                                                }
                                                if u.optBool("totp") { FlagTag(text: "2FA", tone: GM.tileGreen(dark)) }
                                                if let rk = u.optObj("risk") {
                                                    let lbl = rk.optString("label")
                                                    let tone = lbl == "Bahaya" ? GM.tileRose(dark) : (lbl == "Waspada" ? GM.tileAmber(dark) : GM.tileGreen(dark))
                                                    FlagTag(text: "Risiko: \(lbl)", tone: tone)
                                                }
                                                if !u.optBool("verified") { FlagTag(text: "Email belum verifikasi", tone: GM.tileSky(dark)) }
                                            }
                                        }
                                        .padding(.top, 4)
                                    }
                                    Spacer()
                                }
                            }
                        }
                        .buttonStyle(GMPressableStyle(scale: 0.975, haptic: true))
                        .gmRise(min(rowIdx, 6))
                    }
                }
            } else {
                SkeletonList(count: 4, height: 80)
            }
        }
        .task(id: "\(q)|\(role)|\(flag)") {
            if !q.isEmpty { try? await Task.sleep(nanoseconds: 350_000_000) }
            if Task.isCancelled { return }
            vm.sload("users", extra: "&q=\(urlEncode(q))&role=\(role)&f=\(flag)")
        }
        .sheet(isPresented: Binding(
            get: { selectedUser != nil },
            set: { if !$0 { selectedUser = nil } }
        )) {
            if let u = selectedUser {
                StaffUserDetailSheet(vm: vm, d: d, u: u) { selectedUser = nil }
            }
        }
    }
}

private struct StaffUserDetailSheet: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let d: JObj?
    let u: JObj
    let onClose: () -> Void
    @State private var allowedViews: [String] = []
    @State private var loadedViews: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let id = u.optInt("id")
        let why = u.optObj("risk")?.strs("why") ?? []

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(u.optString("name"))
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                    Text(u.optString("email"))
                        .font(.system(size: 12))
                        .foregroundColor(GM.mute(dark))

                    if !why.isEmpty {
                        Text("Indikator risiko: \(why.joined(separator: ", "))")
                            .font(.system(size: 12))
                            .foregroundColor(GM.tileAmber(dark).fg)
                    }

                    if u.optString("role") == "member" {
                        GButton(text: "Catatan member", color: GM.mute(dark)) {
                            onClose()
                            vm.openPanel("catatan", query: "&u=\(id)")
                        }
                    }

                    if u.optBool("editable") {
                        if u.optBool("blocked") {
                            GButton(text: "Buka blokir", color: GM.green(dark)) {
                                onClose()
                                vm.sact("user_act", body: ["id": id, "action": "unblock"], refresh: ["users"])
                            }
                        } else {
                            GButton(text: "Blokir akun", color: GM.rose(dark)) {
                                onClose()
                                vm.sact("user_act", body: ["id": id, "action": "block"], refresh: ["users"])
                            }
                        }

                        if u.optBool("totp") {
                            GButton(text: "Reset 2 langkah (2FA)", color: GM.tileAmber(dark).fg) {
                                onClose()
                                vm.sact("user_act", body: ["id": id, "action": "reset2fa"], refresh: ["users"])
                            }
                        }

                        if d?.optBool("can_role") == true {
                            Text("Ubah role")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(GM.ink2(dark))
                                .padding(.top, 4)
                            HStack(spacing: 8) {
                                ForEach(["member", "reseller", "admin"], id: \.self) { r in
                                    ChoiceChip(text: r.capitalized, selected: u.optString("role") == r) {
                                        onClose()
                                        vm.sact("user_act", body: ["id": id, "action": "role", "role": r], refresh: ["users"])
                                    }
                                }
                            }
                        }
                    }

                    if u.optBool("views_editable") && d?.optBool("can_views") == true {
                        Text("Boleh ganti tampilan ke")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(GM.ink2(dark))
                            .padding(.top, 4)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(["owner", "admin", "reseller", "member"].filter { $0 != u.optString("role") }, id: \.self) { v in
                                    let isSel = allowedViews.contains(v)
                                    ChoiceChip(text: v.capitalized, selected: isSel) {
                                        if isSel { allowedViews.removeAll { $0 == v } } else { allowedViews.append(v) }
                                    }
                                }
                            }
                        }
                        GButton(text: "Simpan tampilan") {
                            onClose()
                            vm.sact("user_act", body: ["id": id, "action": "views", "views": allowedViews], refresh: ["users"])
                        }
                    }
                }
                .padding(20)
            }
            .background(GM.bg(dark))
            .navigationTitle("Detail Pengguna")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Tutup") { onClose() }
                }
            }
            .onAppear {
                if !loadedViews {
                    loadedViews = true
                    allowedViews = u.strs("views")
                }
            }
            .onChange(of: u.optInt("id")) { _ in
                allowedViews = u.strs("views")
            }
        }
    }
}

struct StaffAnnScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    @State private var editItem: JObj? = nil
    @State private var creating: Bool = false
    @State private var confirmInfo: (String, () -> Void)? = nil

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_ann"]

        SubScaffold(title: "Pengumuman", onBack: onBack) {
            GButton(text: "Buat pengumuman baru") { creating = true }

            if let d = d {
                let rows = d.objs("rows")
                if rows.isEmpty {
                    GCard { EmptyStateView(icon: "megaphone.fill", text: "Belum ada pengumuman.") }
                        .gmRise(0)
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { rowIdx, a in
                        let id = a.optInt("id")
                        GCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(a.optString("title"))
                                        .font(GMFontLoader.shared.font(15, weight: .heavy))
                                        .foregroundColor(GM.ink(dark))
                                    Spacer()
                                    Toggle("", isOn: Binding(
                                        get: { a.optBool("active") },
                                        set: { _ in vm.sact("ann_act", body: ["action": "toggle", "id": id], refresh: ["ann"]) }
                                    ))
                                    .labelsHidden()
                                }
                                Text(a.optString("message"))
                                    .font(GMFontLoader.shared.font(13))
                                    .foregroundColor(GM.ink2(dark))
                                    .lineLimit(3)
                                HStack(spacing: 16) {
                                    Button("Ubah") { editItem = a }
                                        .font(GMFontLoader.shared.font(13, weight: .bold))
                                        .foregroundColor(GM.brand(dark))
                                        .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                                    Button("Hapus") {
                                        confirmInfo = ("Hapus pengumuman ini?", {
                                            vm.sact("ann_act", body: ["action": "delete", "id": id], refresh: ["ann"])
                                        })
                                    }
                                    .font(GMFontLoader.shared.font(13, weight: .bold))
                                    .foregroundColor(GM.rose(dark))
                                    .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                                }
                                .padding(.top, 4)
                            }
                        }
                        .gmRise(min(rowIdx, 6))
                    }
                }
            } else {
                SkeletonList(count: 3, height: 110)
            }
        }
        .sheet(isPresented: Binding(
            get: { creating || editItem != nil },
            set: { if !$0 { creating = false; editItem = nil } }
        )) {
            StaffAnnEditorSheet(vm: vm, item: editItem) {
                creating = false
                editItem = nil
            }
        }
        .alert("Konfirmasi", isPresented: Binding(
            get: { confirmInfo != nil },
            set: { if !$0 { confirmInfo = nil } }
        )) {
            Button("Ya", role: .destructive) {
                let act = confirmInfo?.1
                confirmInfo = nil
                act?()
            }
            Button("Batal", role: .cancel) { confirmInfo = nil }
        } message: {
            Text(confirmInfo?.0 ?? "")
        }
    }
}

private struct StaffAnnEditorSheet: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let item: JObj?
    let onClose: () -> Void

    @State private var title: String = ""
    @State private var msg: String = ""
    @State private var bt: String = ""
    @State private var bu: String = ""
    @State private var active: Bool = true
    @State private var initialized: Bool = false

    var body: some View {
        let dark = scheme == .dark
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    GField(text: Binding(get: { title }, set: { title = String($0.prefix(120)) }), label: "Judul")
                    GField(text: Binding(get: { msg }, set: { msg = String($0.prefix(1000)) }), label: "Isi pengumuman", multiline: true)
                    GField(text: Binding(get: { bt }, set: { bt = String($0.prefix(40)) }), label: "Teks tombol (opsional)")
                    GField(text: Binding(get: { bu }, set: { bu = String($0.prefix(300)) }), label: "Link tombol https:// (opsional)", keyboard: .URL)
                    Toggle("Tampilkan ke member", isOn: $active)
                        .font(.system(size: 13))
                        .foregroundColor(GM.ink2(dark))
                    GButton(
                        text: "Simpan",
                        enabled: !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !msg.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ) {
                        var body: [String: Any] = [
                            "action": "save",
                            "title": title,
                            "message": msg,
                            "button_text": bt,
                            "button_url": bu,
                            "active": active
                        ]
                        if let item = item { body["id"] = item.optInt("id") }
                        onClose()
                        vm.sact("ann_act", body: body, refresh: ["ann"])
                    }
                }
                .padding(20)
            }
            .background(GM.bg(dark))
            .navigationTitle(item == nil ? "Pengumuman baru" : "Ubah pengumuman")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Batal") { onClose() }
                }
            }
            .onAppear {
                if !initialized {
                    initialized = true
                    title = item?.optString("title") ?? ""
                    msg = item?.optString("message") ?? ""
                    bt = item?.optString("button_text") ?? ""
                    bu = item?.optString("button_url") ?? ""
                    active = item?.optBool("active", true) ?? true
                }
            }
        }
    }
}

struct StaffBlacklistScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    @State private var email: String = ""
    @State private var reason: String = ""

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_blacklist"]

        SubScaffold(title: "Daftar Hitam", onBack: onBack) {
            GCard {
                VStack(alignment: .leading, spacing: 10) {
                    GField(
                        text: Binding(get: { email }, set: { email = $0.trimmingCharacters(in: .whitespacesAndNewlines) }),
                        label: "Email yang diblokir",
                        keyboard: .emailAddress
                    )
                    GField(
                        text: Binding(get: { reason }, set: { reason = String($0.prefix(120)) }),
                        label: "Alasan (opsional)"
                    )
                    GButton(text: "Tambah ke daftar hitam", enabled: email.contains("@")) {
                        vm.sact("blacklist_act", body: ["email": email, "reason": reason], refresh: ["blacklist"]) { _ in
                            email = ""
                            reason = ""
                        }
                    }
                }
            }

            if let d = d {
                let rows = d.objs("rows")
                if rows.isEmpty {
                    GCard { EmptyStateView(icon: "nosign", text: "Daftar hitam kosong.") }
                        .gmRise(1)
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { rowIdx, r in
                        GCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(r.optString("email"))
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .foregroundColor(GM.ink(dark))
                                    let rs = r.optString("reason")
                                    Text((rs.isEmpty ? "-" : rs) + " · " + r.optString("time"))
                                        .font(GMFontLoader.shared.font(11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                Spacer()
                                Button("Hapus") {
                                    vm.sact("blacklist_act", body: ["action": "remove", "id": r.optInt("id")], refresh: ["blacklist"])
                                }
                                .font(GMFontLoader.shared.font(13, weight: .bold))
                                .foregroundColor(GM.rose(dark))
                                .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
                            }
                        }
                        .gmRise(min(rowIdx, 6))
                    }
                }
            } else {
                SkeletonList(count: 3, height: 70)
            }
        }
    }
}

struct StaffAuditScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    @State private var q: String = ""
    @State private var act: String = ""
    @State private var page: Int = 1

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["s_audit"]

        SubScaffold(title: "Log Aktivitas", onBack: onBack) {
            GField(
                text: Binding(get: { q }, set: { q = $0; page = 1 }),
                label: "Cari aktivitas atau nama",
                icon: "magnifyingglass"
            )
            let actionsList = [("", "Semua aksi")] + (d?.strs("actions").map { ($0, $0.replacingOccurrences(of: "_", with: " ")) } ?? [])
            FilterRow(options: actionsList, selected: act) {
                act = $0
                page = 1
            }

            if let d = d {
                let rows = d.objs("rows")
                if rows.isEmpty {
                    GCard { EmptyStateView(icon: "clock.arrow.circlepath", text: "Belum ada log.") }
                        .gmRise(0)
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { rowIdx, r in
                        GCard {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(r.optString("action").replacingOccurrences(of: "_", with: " "))
                                    .font(GMFontLoader.shared.font(12, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                                let detail = r.optString("detail")
                                if !detail.isEmpty {
                                    Text(detail)
                                        .font(GMFontLoader.shared.font(13))
                                        .foregroundColor(GM.ink2(dark))
                                }
                                Text("\(r.optString("who")) (\(r.optString("role"))) · \(r.optString("time"))")
                                    .font(GMFontLoader.shared.font(11))
                                    .foregroundColor(GM.mute(dark))
                            }
                        }
                        .gmRise(min(rowIdx, 6))
                    }
                    let pages = d.optInt("pages", 1)
                    if pages > 1 {
                        HStack {
                            PillBtn(text: "‹ Sebelumnya", color: GM.brand(dark), enabled: page > 1) { page -= 1 }
                            Spacer()
                            Text("Hal. \(d.optInt("page", page)) / \(pages) · \(d.optInt("total")) log")
                                .font(.system(size: 12))
                                .foregroundColor(GM.mute(dark))
                            Spacer()
                            PillBtn(text: "Berikutnya ›", color: GM.brand(dark), enabled: page < pages) { page += 1 }
                        }
                    }
                }
            } else {
                SkeletonList(count: 5, height: 70)
            }
        }
        .task(id: "\(q)|\(act)|\(page)") {
            if !q.isEmpty { try? await Task.sleep(nanoseconds: 350_000_000) }
            if Task.isCancelled { return }
            vm.sload("audit", extra: "&q=\(urlEncode(q))&a=\(urlEncode(act))&p=\(page)")
        }
    }
}

struct StaffStatsScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let s = vm.data["s_stats"]?.optObj("stats")

        SubScaffold(title: "Statistik", onBack: onBack) {
            if let s = s {
                let items: [(String, Int64, Bool)] = [
                    ("Member", s.optInt64("members"), false),
                    ("Staf", s.optInt64("staff"), false),
                    ("Member baru hari ini", s.optInt64("new_today"), false),
                    ("Setoran menunggu", s.optInt64("sub_pending"), false),
                    ("Disetujui hari ini", s.optInt64("sub_approved_today"), false),
                    ("Disetujui bulan ini", s.optInt64("sub_approved_month"), false),
                    ("Disetujui total", s.optInt64("sub_approved_all"), false),
                    ("Ditolak bulan ini", s.optInt64("sub_rejected_month"), false),
                    ("Withdraw menunggu", s.optInt64("wd_pending_amount"), true),
                    ("Dibayar bulan ini", s.optInt64("wd_paid_month"), true),
                    ("Dibayar total", s.optInt64("wd_paid_all"), true),
                    ("Total saldo member", s.optInt64("balances"), true)
                ]
                let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                        GCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.0)
                                    .font(GMFontLoader.shared.font(12))
                                    .foregroundColor(GM.mute(dark))
                                Group {
                                    if item.2 {
                                        AnimatedCurrencyText(target: item.1)
                                    } else {
                                        AnimatedIntText(target: item.1)
                                    }
                                }
                                .font(GMFontLoader.shared.font(17, weight: .heavy))
                                .foregroundColor(GM.ink(dark))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            }
                        }
                        .gmRise(min(idx, 8))
                    }
                }
            } else {
                SkeletonBlock(height: 300).gmRise(0)
            }
        }
    }
}


// MARK: - Dynamic Native Panel Screen (api/panel.php)

private func panelToneColor(_ t: String, dark: Bool) -> Color {
    switch t {
    case "danger", "bad": return GM.rose(dark)
    case "ok": return GM.green(dark)
    default: return GM.brand(dark)
    }
}

private struct PBtn: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    let tone: String
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let filled = tone == "danger" || tone == "ok" || tone == "primary"
        let bg: Color = {
            switch tone {
            case "danger": return GM.rose(dark)
            case "ok": return GM.green(dark)
            case "primary": return GM.brand(dark)
            default: return GM.line(dark)
            }
        }()
        Button(action: action) {
            Text(text)
                .font(GMFontLoader.shared.font(12, weight: .bold))
                .foregroundColor(filled ? .white : GM.ink(dark))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(bg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: filled ? bg.opacity(dark ? 0.25 : 0.16) : Color.clear, radius: 5, x: 0, y: 2)
        }
        .buttonStyle(GMPressableStyle(scale: 0.94, haptic: true))
    }
}

private struct PillTagView: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    let tone: String

    var body: some View {
        let c = panelTone(tone, dark: scheme == .dark)
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(c.fg)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(c.bg)
            .clipShape(Capsule())
    }
}

private struct PCopyView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let label: String
    let value: String

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 4) {
            if !label.isEmpty {
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(GM.mute(dark))
            }
            HStack {
                Text(value)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundColor(GM.ink(dark))
                Spacer()
                Button(action: { copyToClipboard(value, vm: vm) }) {
                    Image(systemName: "doc.on.doc")
                        .foregroundColor(GM.mute(dark))
                        .padding(6)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GM.card(dark))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(GM.line(dark), lineWidth: 1)
        )
    }
}

struct PanelScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var confirmInfo: (String, () -> Void)? = nil

    var body: some View {
        let dark = scheme == .dark
        guard let ref = vm.panelStack.last else {
            return AnyView(
                SubScaffold(title: "Panel", onBack: onBack) {
                    SkeletonBlock(height: 120)
                }
            )
        }
        let st = vm.panelStore(ref)
        let d = vm.data[st]
        let err = vm.panelErr[st]
        let page = d?.optObj("page")
        let title = page?.optString("title") ?? ""

        let ask: (String, @escaping () -> Void) -> Void = { msg, act in
            if msg.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                act()
            } else {
                confirmInfo = (msg, act)
            }
        }

        return AnyView(
            SubScaffold(title: title.isEmpty ? "Panel" : title, onBack: onBack) {
                if let page = page {
                    let sub = page.optString("subtitle")
                    if !sub.isEmpty {
                        Text(sub)
                            .font(.system(size: 13))
                            .foregroundColor(GM.mute(dark))
                    }
                    let blocks = page.objs("blocks")
                    ForEach(Array(blocks.enumerated()), id: \.offset) { idx, b in
                        PanelBlockView(vm: vm, ref: ref, b: b, verKey: "\(st)-\(blocks.count)", idx: idx, ask: ask)
                            .gmRise(min(idx, 6))
                    }
                } else if let err = err {
                    NoticeView(text: err, tile: GM.tileRose(dark)).gmRise(0)
                    GButton(text: "Coba lagi") { vm.loadPanel(ref) }.gmRise(1)
                } else {
                    SkeletonBlock(height: 110).gmRise(0)
                    SkeletonBlock(height: 220).gmRise(1)
                }
            }
            .alert("Konfirmasi", isPresented: Binding(
                get: { confirmInfo != nil },
                set: { if !$0 { confirmInfo = nil } }
            )) {
                Button("Lanjutkan", role: .destructive) {
                    let act = confirmInfo?.1
                    confirmInfo = nil
                    act?()
                }
                Button("Batal", role: .cancel) { confirmInfo = nil }
            } message: {
                Text(confirmInfo?.0 ?? "")
            }
        )
    }
}

private struct PanelBlockView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let ref: PanelRef
    let b: JObj
    let verKey: String
    let idx: Int
    let ask: (String, @escaping () -> Void) -> Void

    var body: some View {
        let dark = scheme == .dark
        switch b.optString("t") {
        case "status":
            GCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        TileView(icon: faIcon(b.optString("icon")), tile: panelTone(b.optString("tone"), dark: dark))
                        VStack(alignment: .leading, spacing: 2) {
                            if !b.optString("label").isEmpty {
                                Text(b.optString("label"))
                                    .font(GMFontLoader.shared.font(11))
                                    .foregroundColor(GM.mute(dark))
                            }
                            Text(b.optString("title"))
                                .font(GMFontLoader.shared.font(17, weight: .heavy))
                                .foregroundColor(GM.ink(dark))
                        }
                        Spacer()
                        if !b.optString("pill").isEmpty {
                            PillTagView(text: b.optString("pill"), tone: b.optString("tone"))
                        }
                    }
                    if !b.optString("text").isEmpty {
                        Text(b.optString("text"))
                            .font(GMFontLoader.shared.font(12))
                            .foregroundColor(GM.mute(dark))
                    }
                }
            }

        case "text":
            let txt = b.optString("text")
            switch b.optString("tone") {
            case "warn": NoticeView(text: txt, tile: GM.tileAmber(dark), icon: "exclamationmark.triangle.fill")
            case "notice": NoticeView(text: txt, tile: GM.tileBlue(dark))
            case "body":
                Text(txt)
                    .font(GMFontLoader.shared.font(13))
                    .foregroundColor(GM.ink2(dark))
            case "muted":
                Text(txt)
                    .font(GMFontLoader.shared.font(13))
                    .foregroundColor(GM.mute(dark))
            default:
                Text(txt)
                    .font(GMFontLoader.shared.font(11.5))
                    .foregroundColor(GM.mute(dark))
            }

        case "head":
            HStack(spacing: 8) {
                if !b.optString("icon").isEmpty {
                    Image(systemName: faIcon(b.optString("icon")))
                        .font(.system(size: 17))
                        .foregroundColor(GM.brand(dark))
                }
                SectionTitle(text: b.optString("title"))
            }

        case "stats":
            PStatsView(vm: vm, b: b)

        case "bar":
            GCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(b.optString("label"))
                            .font(GMFontLoader.shared.font(14, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                        Spacer()
                        Text(b.optString("text"))
                            .font(GMFontLoader.shared.font(13))
                            .foregroundColor(GM.mute(dark))
                    }
                    let tone = b.optString("tone")
                    let barColors: [Color]? = {
                        if tone == "bad" { return [GM.rose(dark), GM.rose(dark)] }
                        if tone == "warn" { return [Color(hex: 0xE08A00), Color(hex: 0xE08A00)] }
                        return nil
                    }()
                    AnimBar(progress: Double(b.optInt("pct")) / 100.0, colors: barColors)
                }
            }

        case "chips":
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(b.objs("options").enumerated()), id: \.offset) { _, o in
                        ChoiceChip(text: o.optString("label"), selected: o.optBool("on")) {
                            if !o.optBool("on") { vm.panelNavigate(o.optString("q")) }
                        }
                    }
                }
            }

        case "button":
            let tone = b.optString("tone")
            let act: () -> Void = {
                ask(b.optString("confirm")) {
                    vm.panelAct(ref, doName: b.optString("do"), body: b.optObj("params")?.raw ?? [:])
                }
            }
            if tone == "ghost" {
                GhostButton(text: b.optString("label"), action: act)
            } else {
                GButton(text: b.optString("label"), color: panelToneColor(tone, dark: dark), action: act)
            }

        case "download":
            let params: [String: String] = {
                var out: [String: String] = [:]
                if let p = b.optObj("params") {
                    for (k, v) in p.raw where !(v is NSNull) {
                        out[k] = "\(v)"
                    }
                }
                return out
            }()
            let act: () -> Void = {
                vm.panelDownload(ref, kind: b.optString("kind"), params: params)
            }
            if b.optString("tone") == "ghost" {
                GhostButton(text: b.optString("label"), action: act)
            } else {
                GButton(text: b.optString("label"), action: act)
            }

        case "link":
            GhostButton(text: b.optString("label")) {
                if let u = URL(string: b.optString("url")) {
                    UIApplication.shared.open(u)
                } else {
                    vm.showToast("Tidak ada aplikasi authenticator yang bisa membukanya. Salin kuncinya.")
                }
            }

        case "copy":
            PCopyView(vm: vm, label: b.optString("label"), value: b.optString("value"))

        case "list":
            PListView(vm: vm, ref: ref, b: b, verKey: verKey, idx: idx, ask: ask)

        case "form":
            PFormView(vm: vm, ref: ref, b: b, verKey: verKey, formKey: "f\(idx)", ask: ask, bare: false)

        case "upload":
            PUploadView(vm: vm, b: b)

        default:
            EmptyView()
        }
    }
}

private struct PStatsView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let b: JObj

    var body: some View {
        let dark = scheme == .dark
        let items = b.objs("items")
        let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { idx, s in
                let tone = s.optString("tone")
                let tile: GMTile? = {
                    switch tone {
                    case "bad": return GM.tileRose(dark)
                    case "warn": return GM.tileAmber(dark)
                    case "ok": return GM.tileGreen(dark)
                    default: return nil
                    }
                }()
                let go = s.optString("go")
                Button(action: {
                    if !go.isEmpty { vm.openMenu(go) }
                }) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(s.optString("label"))
                            .font(GMFontLoader.shared.font(11))
                            .foregroundColor(GM.mute(dark))
                        Text(s.optString("value"))
                            .font(GMFontLoader.shared.font(16, weight: .heavy))
                            .monospacedDigit()
                            .foregroundColor(tile?.fg ?? GM.ink(dark))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(tile?.bg ?? GM.card(dark))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(tile?.fg.opacity(dark ? 0.4 : 0.25) ?? GM.line(dark), lineWidth: 1)
                    )
                    .shadow(color: GM.cardShadow(dark), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(GMPressableStyle(scale: go.isEmpty ? 1.0 : 0.95, haptic: !go.isEmpty))
                .disabled(go.isEmpty)
                .gmRise(min(idx, 6))
            }
        }
    }
}

private struct PListView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let ref: PanelRef
    let b: JObj
    let verKey: String
    let idx: Int
    let ask: (String, @escaping () -> Void) -> Void

    var body: some View {
        let dark = scheme == .dark
        let items = b.objs("items")
        GCard {
            VStack(alignment: .leading, spacing: 10) {
                if !b.optString("title").isEmpty {
                    HStack(spacing: 8) {
                        if !b.optString("icon").isEmpty {
                            Image(systemName: faIcon(b.optString("icon")))
                                .foregroundColor(GM.brand(dark))
                        }
                        SectionTitle(text: b.optString("title"))
                    }
                }
                if items.isEmpty && !b.optString("empty").isEmpty {
                    EmptyStateView(icon: faIcon(b.optString("icon")), text: b.optString("empty"))
                }
                ForEach(Array(items.enumerated()), id: \.offset) { i, it in
                    if i > 0 {
                        Rectangle().fill(GM.line(dark)).frame(height: 1)
                    }
                    PListItemView(vm: vm, ref: ref, it: it, verKey: verKey, key: "l\(idx)-\(i)", ask: ask)
                }
            }
        }
    }
}

private struct PListItemView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let ref: PanelRef
    let it: JObj
    let verKey: String
    let key: String
    let ask: (String, @escaping () -> Void) -> Void
    @State private var isOpen: Bool = false

    var body: some View {
        let dark = scheme == .dark
        let edit = it.optObj("edit")
        let pill = it.strs("pill")
        let actions = it.objs("actions")
        let dl = it.optObj("dl")

        VStack(alignment: .leading, spacing: 8) {
            Button(action: {
                if edit != nil {
                    GMHaptic.selection()
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) {
                        isOpen.toggle()
                    }
                }
            }) {
                HStack(alignment: .top, spacing: 12) {
                    TileView(icon: faIcon(it.optString("icon")), tile: panelTone(it.optString("tone"), dark: dark), size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(it.optString("title"))
                            .font(GMFontLoader.shared.font(14, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                            .multilineTextAlignment(.leading)
                        if !it.optString("sub").isEmpty {
                            Text(it.optString("sub"))
                                .font(GMFontLoader.shared.font(12))
                                .foregroundColor(GM.mute(dark))
                                .multilineTextAlignment(.leading)
                        }
                    }
                    Spacer()
                    if pill.count >= 2 {
                        PillTagView(text: pill[0], tone: pill[1])
                    }
                    if edit != nil {
                        Image(systemName: "chevron.down")
                            .foregroundColor(isOpen ? GM.brand(dark) : GM.mute(dark))
                            .rotationEffect(.degrees(isOpen ? 180 : 0))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(GMPressableStyle(scale: edit == nil ? 1.0 : 0.985, haptic: false))
            .disabled(edit == nil)

            if !actions.isEmpty || dl != nil {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(actions.enumerated()), id: \.offset) { _, a in
                            PBtn(text: a.optString("label"), tone: a.optString("tone")) {
                                ask(a.optString("confirm")) {
                                    vm.panelAct(ref, doName: a.optString("do"), body: a.optObj("params")?.raw ?? [:])
                                }
                            }
                        }
                        if let dl = dl {
                            let dlParams: [String: String] = {
                                var out: [String: String] = [:]
                                if let p = dl.optObj("params") {
                                    for (k, v) in p.raw where !(v is NSNull) { out[k] = "\(v)" }
                                }
                                return out
                            }()
                            let lbl = dl.optString("label")
                            PBtn(text: lbl.isEmpty ? "Unduh" : lbl, tone: "primary") {
                                vm.panelDownload(ref, kind: dl.optString("kind"), params: dlParams)
                            }
                        }
                    }
                }
            }

            if isOpen, let edit = edit {
                PFormView(vm: vm, ref: ref, b: edit, verKey: verKey, formKey: "\(key)-edit", ask: ask, bare: true)
                    .padding(.top, 4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.vertical, 6)
    }
}

private struct PFormView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let ref: PanelRef
    let b: JObj
    let verKey: String
    let formKey: String
    let ask: (String, @escaping () -> Void) -> Void
    let bare: Bool

    @State private var values: [String: String] = [:]
    @State private var loadedSignature: String = ""

    private var fields: [JObj] { b.objs("fields") }

    private var fieldRows: [[JObj]] {
        var rows: [[JObj]] = []
        var i = 0
        while i < fields.count {
            let f = fields[i]
            if f.optBool("half"), i + 1 < fields.count, fields[i + 1].optBool("half") {
                rows.append([f, fields[i + 1]])
                i += 2
            } else {
                rows.append([f])
                i += 1
            }
        }
        return rows
    }

    private var signature: String {
        verKey + "|" + formKey + "|" + fields.map { "\($0.optString("k"))=\($0.optString("value"))" }.joined(separator: ";")
    }

    private func syncInitialValues() {
        let sig = signature
        guard loadedSignature != sig else { return }
        loadedSignature = sig
        var m: [String: String] = [:]
        for f in fields where f.optString("type") != "heading" {
            m[f.optString("k")] = f.optString("value")
        }
        values = m
    }

    private func buildBody(extra: JObj?) -> [String: Any] {
        var o: [String: Any] = [:]
        for (k, v) in values { o[k] = v }
        if let p = b.optObj("params") {
            for (k, v) in p.raw { o[k] = v }
        }
        if let e = extra {
            for (k, v) in e.raw { o[k] = v }
        }
        return o
    }

    private func validate() -> Bool {
        for f in fields {
            if f.optBool("required") && f.optString("type") != "switch" {
                let v = (values[f.optString("k")] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                if v.isEmpty {
                    vm.showToast("Isi dulu: \(f.optString("label"))")
                    return false
                }
            }
        }
        return true
    }

    var body: some View {
        let dark = scheme == .dark
        let content = VStack(alignment: .leading, spacing: 10) {
            if !bare && !b.optString("title").isEmpty {
                HStack(spacing: 8) {
                    if !b.optString("icon").isEmpty {
                        Image(systemName: faIcon(b.optString("icon")))
                            .foregroundColor(GM.brand(dark))
                    }
                    SectionTitle(text: b.optString("title"))
                    Spacer()
                    let pill = b.strs("pill")
                    if pill.count >= 2 {
                        PillTagView(text: pill[0], tone: pill[1])
                    }
                }
            }
            if !b.optString("intro").isEmpty {
                Text(b.optString("intro"))
                    .font(.system(size: 11.5))
                    .foregroundColor(GM.mute(dark))
            }

            ForEach(Array(fieldRows.enumerated()), id: \.offset) { _, row in
                if row.count == 2 {
                    HStack(alignment: .top, spacing: 10) {
                        PFieldView(vm: vm, f: row[0], values: $values)
                            .frame(maxWidth: .infinity)
                        PFieldView(vm: vm, f: row[1], values: $values)
                            .frame(maxWidth: .infinity)
                    }
                } else if let f = row.first {
                    PFieldView(vm: vm, f: f, values: $values)
                }
            }

            let submitLabel = b.optString("submit")
            if !submitLabel.isEmpty {
                let tone = b.optString("tone")
                let submitAct: () -> Void = {
                    ask(b.optString("confirm")) {
                        if validate() {
                            vm.panelAct(ref, doName: b.optString("do"), body: buildBody(extra: nil))
                        }
                    }
                }
                if tone == "ghost" {
                    GhostButton(text: submitLabel, action: submitAct)
                } else {
                    GButton(text: submitLabel, color: panelToneColor(tone, dark: dark), action: submitAct)
                }
            }

            let secArr = b.rawArray("secondary")
            ForEach(Array(secArr.enumerated()), id: \.offset) { _, item in
                if let arr = item as? [Any], arr.count >= 2 {
                    let label = (arr[0] as? String) ?? ""
                    let doName = (arr[1] as? String) ?? ""
                    let extraDict = arr.count > 2 ? (arr[2] as? [String: Any]).map { JObj($0) } : nil
                    let st = arr.count > 3 ? ((arr[3] as? String) ?? "") : ""
                    let conf = arr.count > 4 ? ((arr[4] as? String) ?? "") : ""
                    let skip = arr.count > 5 ? ((arr[5] as? Bool) ?? false) : false
                    let click: () -> Void = {
                        if doName.hasPrefix("dl:") {
                            var q: [String: String] = [:]
                            for (k, v) in values where !v.isEmpty { q[k] = v }
                            if let p = b.optObj("params") {
                                for (k, v) in p.raw where !(v is NSNull) { q[k] = "\(v)" }
                            }
                            if let e = extraDict {
                                for (k, v) in e.raw where !(v is NSNull) { q[k] = "\(v)" }
                            }
                            vm.panelDownload(ref, kind: String(doName.dropFirst(3)), params: q)
                        } else {
                            ask(conf) {
                                if skip || validate() {
                                    vm.panelAct(ref, doName: doName, body: buildBody(extra: extraDict))
                                }
                            }
                        }
                    }
                    if st == "ghost" {
                        GhostButton(text: label, action: click)
                    } else {
                        GButton(text: label, color: panelToneColor(st, dark: dark), action: click)
                    }
                }
            }

            if !b.optString("outro").isEmpty {
                Text(b.optString("outro"))
                    .font(.system(size: 11.5))
                    .foregroundColor(GM.mute(dark))
            }
        }
        .onAppear { syncInitialValues() }
        .onChange(of: signature) { _ in syncInitialValues() }

        if bare {
            content
        } else {
            GCard { content }
        }
    }
}

private struct PFieldView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let f: JObj
    @Binding var values: [String: String]
    @State private var showDatePicker: Bool = false
    @State private var pickedDate: Date = Date()

    private func setVal(_ k: String, _ x: String, maxLen: Int) {
        values[k] = maxLen > 0 ? String(x.prefix(maxLen)) : x
    }

    private func plusMinutes(_ n: Int) -> String {
        let target = Date().addingTimeInterval(TimeInterval(n * 60))
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd'T'HH:mm"
        return df.string(from: target)
    }

    private func formatDateValue(_ d: Date, withTime: Bool) -> String {
        let df = DateFormatter()
        df.dateFormat = withTime ? "yyyy-MM-dd'T'HH:mm" : "yyyy-MM-dd"
        return df.string(from: d)
    }

    private func parseDateValue(_ s: String, withTime: Bool) -> Date {
        let df = DateFormatter()
        df.dateFormat = withTime ? "yyyy-MM-dd'T'HH:mm" : "yyyy-MM-dd"
        return df.date(from: s) ?? Date()
    }

    var body: some View {
        let dark = scheme == .dark
        let k = f.optString("k")
        let type = f.optString("type")
        let label = f.optString("label")
        let hint = f.optString("hint")
        let v = values[k] ?? ""
        let maxLen = f.optInt("max", 0)

        VStack(alignment: .leading, spacing: 6) {
            switch type {
            case "heading":
                HStack(spacing: 8) {
                    if !f.optString("icon").isEmpty {
                        Image(systemName: faIcon(f.optString("icon")))
                            .foregroundColor(GM.brand(dark))
                    }
                    SectionTitle(text: label)
                }
                .padding(.top, 6)

            case "switch":
                Toggle(isOn: Binding(
                    get: { v == "1" },
                    set: { values[k] = $0 ? "1" : "0" }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(GM.ink(dark))
                        if !hint.isEmpty {
                            Text(hint)
                                .font(.system(size: 11))
                                .foregroundColor(GM.mute(dark))
                        }
                    }
                }

            case "select", "chips":
                let list = f.arrayOfArrays("options")
                if !label.isEmpty {
                    Text(label)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(GM.ink2(dark))
                }
                if list.count <= 4 {
                    ForEach(Array(list.enumerated()), id: \.offset) { _, opt in
                        let val = opt.first ?? ""
                        let lbl = opt.count > 1 ? opt[1] : val
                        Button(action: { values[k] = val }) {
                            HStack(spacing: 8) {
                                Image(systemName: v == val ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(v == val ? GM.brand(dark) : GM.mute(dark))
                                Text(lbl)
                                    .font(.system(size: 13))
                                    .foregroundColor(GM.ink(dark))
                                Spacer()
                            }
                            .padding(.vertical, 3)
                        }
                    }
                } else {
                    let curLabel = list.first(where: { ($0.first ?? "") == v }).flatMap { $0.count > 1 ? $0[1] : $0[0] } ?? v
                    Menu {
                        ForEach(Array(list.enumerated()), id: \.offset) { _, opt in
                            let val = opt.first ?? ""
                            let lbl = opt.count > 1 ? opt[1] : val
                            Button(lbl) { values[k] = val }
                        }
                    } label: {
                        HStack {
                            Text(curLabel.isEmpty ? "Pilih…" : curLabel)
                                .font(.system(size: 14))
                                .foregroundColor(GM.ink(dark))
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(GM.mute(dark))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(GM.line(dark), lineWidth: 1)
                        )
                    }
                }

            case "multi":
                let list = f.arrayOfArrays("options")
                let chosen = Set(v.split(separator: ",").map(String.init).filter { !$0.isEmpty })
                Text(label)
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                HStack(spacing: 8) {
                    PBtn(text: "Pilih semua", tone: "ghost") {
                        values[k] = list.compactMap(\.first).joined(separator: ",")
                    }
                    PBtn(text: "Kosongkan", tone: "ghost") {
                        values[k] = ""
                    }
                }
                ForEach(Array(list.enumerated()), id: \.offset) { _, opt in
                    let val = opt.first ?? ""
                    let lbl = opt.count > 1 ? opt[1] : val
                    let isOn = chosen.contains(val)
                    Button(action: {
                        var next = chosen
                        if isOn { next.remove(val) } else { next.insert(val) }
                        values[k] = list.compactMap(\.first).filter { next.contains($0) }.joined(separator: ",")
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: isOn ? "checkmark.square.fill" : "square")
                                .foregroundColor(isOn ? GM.brand(dark) : GM.mute(dark))
                            Text(lbl)
                                .font(.system(size: 13))
                                .foregroundColor(GM.ink(dark))
                            Spacer()
                        }
                        .padding(.vertical, 2)
                    }
                }

            case "copy":
                PCopyView(vm: vm, label: label, value: v)

            case "datetime", "date":
                let withTime = (type == "datetime")
                HStack(alignment: .bottom, spacing: 8) {
                    GField(
                        text: Binding(get: { v }, set: { setVal(k, $0, maxLen: maxLen) }),
                        label: label + (withTime ? " (AAAA-BB-HHTJJ:MM)" : " (AAAA-BB-HH)"),
                        icon: "clock.fill"
                    )
                    Button(action: {
                        pickedDate = parseDateValue(v, withTime: withTime)
                        showDatePicker = true
                    }) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 18))
                            .foregroundColor(GM.brand(dark))
                            .frame(width: 46, height: 46)
                            .background(GM.tileBlue(dark).bg)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
                if withTime && f.optBool("presets") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach([("+30 menit", 30), ("+1 jam", 60), ("+3 jam", 180), ("+24 jam", 1440)], id: \.0) { lbl, mins in
                                PBtn(text: lbl, tone: "ghost") { values[k] = plusMinutes(mins) }
                            }
                            PBtn(text: "Kosongkan", tone: "ghost") { values[k] = "" }
                        }
                    }
                }

            case "textarea":
                GField(text: Binding(get: { v }, set: { setVal(k, $0, maxLen: maxLen) }), label: label, multiline: true)

            case "number", "code":
                GField(text: Binding(get: { v }, set: { setVal(k, $0, maxLen: maxLen) }), label: label, keyboard: .numberPad)

            case "password":
                GField(text: Binding(get: { v }, set: { setVal(k, $0, maxLen: maxLen) }), label: label, secure: true, showToggle: true)

            default:
                GField(text: Binding(get: { v }, set: { setVal(k, $0, maxLen: maxLen) }), label: label)
            }

            if !hint.isEmpty && type != "switch" {
                Text(hint)
                    .font(.system(size: 11))
                    .foregroundColor(GM.mute(dark))
            }
            let ph = f.optString("placeholder")
            if !ph.isEmpty && v.isEmpty && (type == "password" || type == "text" || type == "textarea") {
                Text(ph)
                    .font(.system(size: 11))
                    .foregroundColor(GM.mute(dark))
            }
        }
        .sheet(isPresented: $showDatePicker) {
            let withTime = (type == "datetime")
            NavigationStack {
                VStack {
                    DatePicker(
                        label,
                        selection: $pickedDate,
                        displayedComponents: withTime ? [.date, .hourAndMinute] : [.date]
                    )
                    .datePickerStyle(.graphical)
                    .padding()
                    Spacer()
                }
                .navigationTitle("Pilih Tanggal")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Batal") { showDatePicker = false }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Pilih") {
                            values[k] = formatDateValue(pickedDate, withTime: withTime)
                            showDatePicker = false
                        }
                    }
                }
            }
        }
    }
}

private struct PUploadView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let b: JObj
    @State private var pw: String = ""
    @State private var showImporter: Bool = false

    var body: some View {
        let dark = scheme == .dark
        GCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(text: b.optString("label"))
                let pl = b.optString("passLabel")
                GField(text: $pw, label: pl.isEmpty ? "Password" : pl, secure: true, showToggle: true)
                GhostButton(text: "Pilih file .gmb lalu buka", color: GM.ink(dark)) {
                    if pw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        vm.showToast("Isi password enkripsi dulu.")
                    } else {
                        showImporter = true
                    }
                }
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.data, .item],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let first = urls.first {
                vm.panelDecrypt(fileURL: first, password: pw)
            }
        }
    }
}
