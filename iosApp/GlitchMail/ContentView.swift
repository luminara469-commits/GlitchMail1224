import SwiftUI
import PhotosUI
import AuthenticationServices
import AVFoundation
import Security
import UniformTypeIdentifiers
import UIKit

// UNIVERSAL MOBILE APP FACTORY — GLITCH MAIL IOS NATIVE
// BY: FAIZ_FAHMI_ID

// MARK: - Config

enum GMConfig {
    static let baseURL = "https://glitchmods.com/Setoremail/"
    static let versionCode = "3"
    static let versionName = "3.0"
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
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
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

@MainActor
func copyToClipboard(_ text: String, vm: AppViewModel? = nil) {
    UIPasteboard.general.string = text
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

    private var extras: [String: String] = [:]
    private var endpoints: [String: String] = [:]
    private var actions: [String: String] = [:]
    private var pendingPushUrl: String? = nil
    private var pendingGoogleKind: String = "ticket"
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
            var tick = 0
            while !Task.isCancelled {
                guard let self = self else { return }
                let delayNs: UInt64 = {
                    if case .maintenance = self.screen { return 15_000_000_000 }
                    return 30_000_000_000
                }()
                try? await Task.sleep(nanoseconds: delayNs)
                if Task.isCancelled { return }
                tick += 1
                await self.checkStatus(initial: false)
                if case .main = self.screen {
                    self.refreshHome()
                    if self.isStaff { self.sload("overview") }
                    if tick % 2 == 0 { self.loadNotifs() }
                }
            }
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
            let curVersion = Int(GMConfig.versionCode) ?? 3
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

    private func finishLogin(_ j: JObj) {
        if let tok = j.str("token") {
            store.token = tok
        }
        need2fa = false
        pendingGoogle = nil
        authMode = .login
        enterApp()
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

    func loginWithGoogle() {
        guard !loginBusy else { return }
        guard let cid = googleClientId, !cid.isEmpty else {
            loginError = "Login Google belum diaktifkan di website."
            return
        }
        guard let authURL = URL(string: GMConfig.baseURL + "google_login.php?app=1") else {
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
        guard url.scheme?.lowercased() == GMConfig.callbackScheme,
              url.host?.lowercased() == "google" else { return }
        let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let ticket = comps?.queryItems?.first(where: { $0.name == "ticket" })?.value
        let errorMsg = comps?.queryItems?.first(where: { $0.name == "error" })?.value
        onGoogleReturn(ticket: ticket, error: errorMsg)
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
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { body["code"] = trimmed }
        let r = await api.call("google_login.php", body: body, auth: false)
        switch r {
        case .ok(let j): finishLogin(j)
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
            if !store.welcomeDone && !isStaff && w?.optBool("on") == true {
                store.welcomeDone = true
                welcomeVisible = true
            } else if !store.welcomeDone && isStaff {
                store.welcomeDone = true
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
            guard let ok = gate(await api.call("notifications.php")) else { return }
            var list: [NotifItem] = []
            for o in ok.objs("items") {
                list.append(NotifItem(
                    id: o.optInt64("id"),
                    title: o.optString("title"),
                    body: o.str("body") ?? "",
                    time: o.optString("created_at"),
                    read: o.optInt("is_read") == 1
                ))
            }
            notifs = list
            unread = ok.optInt("unread")
        }
    }

    func markAllRead() {
        Task {
            _ = gate(await api.call("notifications.php", body: ["action": "read_all"]))
            loadNotifs()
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
            let r = await api.multipart("chat.php", fields: f, fileField: "file", fileName: "foto.jpg", mime: "image/jpeg", data: jpeg)
            chatResult(r, staff: staff)
        }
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

// MARK: - Shared UI Components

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
                .stroke(GM.line(dark), lineWidth: 1)
        )
    }
}

struct TileView: View {
    let icon: String
    let tile: GMTile
    var size: CGFloat = 46

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size / 3, style: .continuous)
                .fill(tile.bg)
            Image(systemName: icon)
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundColor(tile.fg)
        }
        .frame(width: size, height: size)
    }
}

struct GButton: View {
    @Environment(\.colorScheme) private var scheme
    let text: String
    var enabled: Bool = true
    var color: Color? = nil
    let action: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let bg = color ?? GM.brand(dark)
        Button(action: action) {
            Text(text)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(enabled ? bg : GM.line(dark))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .disabled(!enabled)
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
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(color ?? GM.ink(dark))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(borderColor ?? GM.line(dark), lineWidth: 1)
                )
        }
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
    @State private var revealed: Bool = false

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(GM.mute(dark))
            HStack(alignment: multiline ? .top : .center, spacing: 10) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(GM.mute(dark))
                        .padding(.top, multiline ? 4 : 0)
                }
                if multiline {
                    TextEditor(text: $text)
                        .frame(minHeight: 110)
                        .scrollContentBackground(.hidden)
                        .font(.system(size: 14))
                        .foregroundColor(GM.ink(dark))
                } else if secure && !revealed {
                    SecureField(label, text: $text)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(size: 14))
                        .foregroundColor(GM.ink(dark))
                } else {
                    TextField(label, text: $text)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(keyboard == .emailAddress || keyboard == .URL ? .never : .sentences)
                        .autocorrectionDisabled(keyboard == .emailAddress || keyboard == .URL || secure)
                        .font(.system(size: 14))
                        .foregroundColor(GM.ink(dark))
                }
                if secure && showToggle {
                    Button(action: { revealed.toggle() }) {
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
                    .stroke(GM.line(dark), lineWidth: 1)
            )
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
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(selected ? .white : GM.ink2(dark))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(selected ? GM.brand(dark) : GM.card(dark))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(selected ? GM.brand(dark) : GM.line(dark), lineWidth: 1)
                )
        }
    }
}

struct StatusPill: View {
    @Environment(\.colorScheme) private var scheme
    let status: String

    var body: some View {
        let dark = scheme == .dark
        let info = statusInfo(status, dark: dark)
        Text(info.0)
            .font(.system(size: 11, weight: .bold))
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
        Text(text)
            .font(.system(size: 16, weight: .heavy))
            .foregroundColor(GM.ink(scheme == .dark))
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
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                if !sub.isEmpty {
                    Text(sub)
                        .font(.system(size: 13))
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
                .font(.system(size: 13))
                .foregroundColor(GM.ink2(dark))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tile.bg)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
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
                .font(.system(size: 13))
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

    var body: some View {
        let dark = scheme == .dark
        let clamped = min(1.0, max(0.0, progress))
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(GM.line(dark))
                if let colors = colors {
                    Capsule()
                        .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(0, geo.size.width * clamped))
                } else {
                    Capsule()
                        .fill(GM.grad)
                        .frame(width: max(0, geo.size.width * clamped))
                }
            }
        }
        .frame(height: 10)
        .animation(.easeOut(duration: 0.7), value: clamped)
    }
}

struct SkeletonBlock: View {
    @Environment(\.colorScheme) private var scheme
    var height: CGFloat = 90
    @State private var pulse = false

    var body: some View {
        let dark = scheme == .dark
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(dark ? Color(hex: 0x1A2642) : Color(hex: 0xE6ECF8))
            .opacity(pulse ? 0.5 : 1.0)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
    }
}

struct SkeletonList: View {
    var count: Int = 3
    var height: CGFloat = 84

    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<count, id: \.self) { _ in
                SkeletonBlock(height: height)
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
            } else {
                Text(fallbackText)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
        }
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
    }
}

struct SegmentedView: View {
    @Environment(\.colorScheme) private var scheme
    let options: [String]
    @Binding var selected: Int

    var body: some View {
        let dark = scheme == .dark
        HStack(spacing: 4) {
            ForEach(Array(options.enumerated()), id: \.offset) { idx, title in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selected = idx
                    }
                }) {
                    Text(title)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(selected == idx ? GM.brand(dark) : GM.mute(dark))
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(selected == idx ? GM.card(dark) : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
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
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(items) { item in
                Button(action: item.action) {
                    VStack(spacing: 6) {
                        TileView(icon: item.icon, tile: item.tile, size: 46)
                        Text(item.label)
                            .font(.system(size: 11))
                            .foregroundColor(GM.ink2(dark))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                }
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
            HStack(spacing: 8) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(GM.ink(dark))
                        .frame(width: 40, height: 40)
                }
                Text(title)
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(GM.card(dark))

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    content
                }
                .padding(16)
            }
            .background(GM.bg(dark))
        }
        .background(GM.bg(dark).ignoresSafeArea())
    }
}

struct ResultDialogView: View {
    @Environment(\.colorScheme) private var scheme
    let info: DialogInfo
    let onDismiss: () -> Void

    var body: some View {
        let dark = scheme == .dark
        let tile = info.ok ? GM.tileGreen(dark) : GM.tileRose(dark)
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
                .onTapGesture { onDismiss() }
            VStack(spacing: 14) {
                ZStack {
                    Circle().fill(tile.bg)
                    Image(systemName: info.ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(tile.fg)
                }
                .frame(width: 76, height: 76)

                Text(info.title)
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                    .multilineTextAlignment(.center)

                Text(info.message)
                    .font(.system(size: 14))
                    .foregroundColor(GM.ink2(dark))
                    .multilineTextAlignment(.center)

                GButton(text: "OK", color: info.ok ? GM.green(dark) : GM.brand(dark), action: onDismiss)
                    .padding(.top, 6)
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(GM.card(dark))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(.horizontal, 24)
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

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            GM.bg(dark).ignoresSafeArea()

            switch vm.screen {
            case .loading:
                LoadingScreen()
            case .offline(let message):
                InfoScreen(
                    icon: "icloud.slash.fill",
                    tile: GM.tileSlate(dark),
                    title: "Tidak ada koneksi",
                    message: message,
                    countdown: nil,
                    actionLabel: "Coba lagi",
                    onAction: { vm.start() }
                )
            case .maintenance(let state):
                MaintenanceScreen(state: state, onRetry: { vm.start() })
            case .update(let state):
                UpdateScreen(state: state)
            case .login:
                AuthScreen(vm: vm)
            case .main:
                MainFrame(vm: vm)
            }

            if let toast = vm.toastMessage {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.82))
                        .clipShape(Capsule())
                        .padding(.bottom, 84)
                }
                .transition(.opacity)
                .allowsHitTesting(false)
            }
        }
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

struct LoadingScreen: View {
    @State private var scaled = false

    var body: some View {
        ZStack {
            GM.grad.ignoresSafeArea()
            VStack(spacing: 10) {
                Image(systemName: "envelope.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.white)
                Text("Glitch Mail")
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(.white)
            }
            .scaleEffect(scaled ? 1.07 : 0.94)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    scaled = true
                }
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
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                        .multilineTextAlignment(.center)
                    Text(message)
                        .font(.system(size: 14))
                        .foregroundColor(GM.ink2(dark))
                        .multilineTextAlignment(.center)
                    if let cd = countdown {
                        VStack(spacing: 2) {
                            Text("Perkiraan selesai")
                                .font(.system(size: 12))
                                .foregroundColor(GM.mute(dark))
                            Text(cd)
                                .font(.system(size: 28, weight: .heavy))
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
            .padding(24)
            Spacer()
        }
    }
}

struct MaintenanceScreen: View {
    @Environment(\.colorScheme) private var scheme
    let state: ServerState
    let onRetry: () -> Void
    @State private var tick: Int = 0

    var body: some View {
        let dark = scheme == .dark
        let rem = (tick >= 0 && state.countdown) ? state.remainingSec() : nil
        let text: String? = rem.map { sec in
            String(format: "%02d:%02d:%02d", sec / 3600, (sec % 3600) / 60, sec % 60)
        }
        InfoScreen(
            icon: "wrench.and.screwdriver.fill",
            tile: GM.tileRose(dark),
            title: state.title.isEmpty ? "Aplikasi sedang maintenance" : state.title,
            message: state.message,
            countdown: text,
            actionLabel: "Cek lagi",
            onAction: onRetry
        )
        .task(id: state) {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                tick += 1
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
        switch vm.authMode {
        case .login: LoginScreen(vm: vm)
        case .register: RegisterScreen(vm: vm)
        case .verify: VerifyAuthScreen(vm: vm)
        case .forgotEmail: ForgotEmailScreen(vm: vm)
        case .forgotReset: ForgotResetScreen(vm: vm)
        }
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
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous).fill(GM.grad)
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
                .frame(width: 72, height: 72)

                Text(title)
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                    .multilineTextAlignment(.center)
                Text(lead)
                    .font(.system(size: 14))
                    .foregroundColor(GM.mute(dark))
                    .multilineTextAlignment(.center)

                GCard {
                    VStack(alignment: .leading, spacing: 12) {
                        content
                    }
                }
                .padding(.top, 8)
            }
            .padding(24)
        }
    }
}

struct AuthMessagesView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 8) {
            if let info = vm.authInfo, !info.isEmpty {
                NoticeView(text: info, tile: GM.tileGreen(dark))
            }
            if let err = vm.loginError, !err.isEmpty {
                Text(err)
                    .font(.system(size: 13))
                    .foregroundColor(GM.rose(dark))
            }
        }
    }
}

struct GoogleAuthButton: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let label: String

    var body: some View {
        let dark = scheme == .dark
        if vm.googleClientId != nil {
            VStack(spacing: 12) {
                HStack {
                    Rectangle().fill(GM.line(dark)).frame(height: 1)
                    Text("atau")
                        .font(.system(size: 12))
                        .foregroundColor(GM.mute(dark))
                        .padding(.horizontal, 6)
                    Rectangle().fill(GM.line(dark)).frame(height: 1)
                }
                Button(action: { vm.loginWithGoogle() }) {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle().fill(GM.card(dark))
                            Text("G")
                                .font(.system(size: 16, weight: .heavy))
                                .foregroundColor(Color(hex: 0x4285F4))
                        }
                        .frame(width: 24, height: 24)
                        Text(label)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(GM.line(dark), lineWidth: 1)
                    )
                }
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
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous).fill(GM.grad)
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
                .frame(width: 72, height: 72)

                Text("Selamat datang kembali")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(GM.ink(dark))
                Text("Masuk ke panel untuk melanjutkan.")
                    .font(.system(size: 14))
                    .foregroundColor(GM.mute(dark))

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
                                    .font(.system(size: 13, weight: .semibold))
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
                .padding(.top, 8)

                Button("Belum punya akun? Daftar") {
                    vm.setAuthMode(.register)
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(GM.brand(dark))
                .padding(.top, 4)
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
            AuthMessagesView(vm: vm)
            GButton(text: vm.loginBusy ? "Memproses..." : "Daftar", enabled: !vm.loginBusy && ok) {
                vm.register(name: name, email: email, password: pass, ref: ref)
            }
            GoogleAuthButton(vm: vm, label: "Daftar dengan Google")
            Button("Sudah punya akun? Masuk") {
                vm.setAuthMode(.login)
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(GM.brand(dark))
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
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

struct MainFrame: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            if let route = vm.stack.last {
                RouteScreen(vm: vm, route: route)
                    .transition(.move(edge: .trailing))
            } else {
                TabsFrame(vm: vm)
            }

            if vm.busy {
                VStack {
                    ProgressView()
                        .progressViewStyle(LinearProgressViewStyle(tint: GM.brand(dark)))
                    Spacer()
                }
                .allowsHitTesting(false)
            }

            if let info = vm.dialog {
                ResultDialogView(info: info) { vm.dismissDialog() }
            }
        }
        .alert("Ajak Teman, Dapat Bonus ✨", isPresented: Binding(
            get: { vm.welcomeVisible },
            set: { if !$0 { vm.dismissWelcome() } }
        )) {
            Button("Lihat Referral") {
                vm.dismissWelcome()
                vm.open(.referral)
            }
            Button("Nanti", role: .cancel) {
                vm.dismissWelcome()
            }
        } message: {
            let pct = vm.home?.optObj("welcome")?.optInt("percent", 50) ?? 50
            Text("Bagikan kode referral kamu. Setiap teman yang mendaftar dan setoran pertamanya disetujui, kamu dapat bonus \(pct)% dari setoran pertamanya langsung ke saldo.")
        }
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

    var body: some View {
        let dark = scheme == .dark
        VStack(spacing: 0) {
            TopBar(vm: vm)
            Group {
                switch vm.tab {
                case 0: HomeScreen(vm: vm)
                case 1: HistoryScreen(vm: vm)
                case 2: StorScreen(vm: vm)
                case 3: WalletScreen(vm: vm)
                default: ProfileScreen(vm: vm)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            BottomBar(tab: vm.tab) { vm.selectTab($0) }
        }
        .background(GM.bg(dark).ignoresSafeArea())
    }
}

struct TopBar: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel

    var body: some View {
        let dark = scheme == .dark
        let name = vm.home?.optObj("user")?.optString("name") ?? ""
        let avatar = vm.home?.optObj("user")?.str("avatar_url")
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous).fill(GM.grad)
                Image(systemName: "envelope.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
            }
            .frame(width: 38, height: 38)

            Text("Glitch Mail")
                .font(.system(size: 18, weight: .heavy))
                .foregroundColor(GM.ink(dark))

            Spacer()

            if vm.isStaff {
                Button(action: { vm.open(.staff) }) {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 20))
                            .foregroundColor(GM.brand(dark))
                            .frame(width: 36, height: 36)
                        if vm.staffBadge > 0 {
                            Text("\(min(99, vm.staffBadge))")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(GM.rose(dark))
                                .clipShape(Capsule())
                                .offset(x: 4, y: -2)
                        }
                    }
                }
            }

            Button(action: { vm.open(.notifs) }) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(GM.ink2(dark))
                        .frame(width: 36, height: 36)
                    if vm.unread > 0 {
                        Text("\(min(99, vm.unread))")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(GM.rose(dark))
                            .clipShape(Capsule())
                            .offset(x: 4, y: -2)
                    }
                }
            }

            Button(action: { vm.selectTab(4) }) {
                AvatarView(name: name, url: avatar, token: vm.authToken(), size: 38)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(GM.bg(dark))
    }
}

struct BottomBar: View {
    @Environment(\.colorScheme) private var scheme
    let tab: Int
    let onSelect: (Int) -> Void

    var body: some View {
        let dark = scheme == .dark
        ZStack(alignment: .top) {
            HStack(spacing: 0) {
                NavItemView(icon: "house.fill", label: "Beranda", selected: tab == 0) { onSelect(0) }
                NavItemView(icon: "clock.arrow.circlepath", label: "Riwayat", selected: tab == 1) { onSelect(1) }
                VStack {
                    Spacer()
                    Text("Stor")
                        .font(.system(size: 11, weight: tab == 2 ? .bold : .medium))
                        .foregroundColor(tab == 2 ? GM.brand(dark) : GM.mute(dark))
                        .padding(.bottom, 8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onTapGesture { onSelect(2) }
                NavItemView(icon: "wallet.pass.fill", label: "Dompet", selected: tab == 3) { onSelect(3) }
                NavItemView(icon: "person.fill", label: "Saya", selected: tab == 4) { onSelect(4) }
            }
            .frame(height: 66)
            .background(GM.card(dark).shadow(color: Color.black.opacity(dark ? 0.35 : 0.08), radius: 10, y: -2))

            StorFloatingButton(selected: tab == 2) { onSelect(2) }
                .offset(y: -22)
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
        let color = selected ? GM.brand(dark) : GM.mute(dark)
        Button(action: action) {
            VStack(spacing: 3) {
                Capsule()
                    .fill(GM.brand(dark))
                    .frame(width: selected ? 22 : 0, height: 3)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 11, weight: selected ? .bold : .medium))
                    .foregroundColor(color)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct StorFloatingButton: View {
    @Environment(\.colorScheme) private var scheme
    let selected: Bool
    let action: () -> Void
    @State private var pulse = false

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            Circle()
                .fill(GM.brand(dark))
                .frame(width: 56, height: 56)
                .scaleEffect(pulse && !selected ? 1.35 : 1.0)
                .opacity(pulse && !selected ? 0.0 : (selected ? 0.0 : 0.35))
                .onAppear {
                    withAnimation(.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                        pulse = true
                    }
                }

            Button(action: action) {
                ZStack {
                    Circle().fill(GM.card(dark))
                    Circle()
                        .fill(GM.grad)
                        .padding(3)
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: 56, height: 56)
                .shadow(color: GM.brand(dark).opacity(0.35), radius: 8, y: 4)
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
                    }
                    if let mt = h.optObj("maintenance") {
                        NoticeView(
                            text: "\(mt.optString("title")). \(mt.optString("message"))",
                            tile: GM.tileAmber(dark),
                            icon: "wrench.and.screwdriver.fill"
                        )
                    }

                    HomeBannersView(items: h.objs("announcements"))

                    HomeBalanceCard(vm: vm, h: h, hideBalance: $hideBalance)

                    if vm.isStaff {
                        StaffCardView(vm: vm)
                    }

                    if let pr = h.optObj("promo") {
                        GCard {
                            HStack(spacing: 12) {
                                TileView(icon: "flame.fill", tile: GM.tileAmber(dark))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pr.optString("title"))
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(GM.ink(dark))
                                    Text("Harga setoran +\(pr.optInt("pct"))% · berakhir \(pr.optString("ends_at"))")
                                        .font(.system(size: 12))
                                        .foregroundColor(GM.mute(dark))
                                }
                            }
                        }
                    }

                    if let lv = h.optObj("level") {
                        let count = lv.optInt("count")
                        let nextAt = lv.isNull("next_at") ? 0 : lv.optInt("next_at")
                        GCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Level \(lv.optString("name"))")
                                    .font(.system(size: 16, weight: .heavy))
                                    .foregroundColor(GM.brand(dark))
                                Text("\(count) setoran disetujui" + (lv.optInt("pct") > 0 ? " · harga +\(lv.optInt("pct"))%" : ""))
                                    .font(.system(size: 13))
                                    .foregroundColor(GM.mute(dark))
                                if nextAt > 0, !lv.isNull("next_name") {
                                    AnimBar(progress: Double(count) / Double(nextAt))
                                        .padding(.top, 4)
                                    Text("\(max(0, nextAt - count)) setoran lagi menuju \(lv.optString("next_name"))")
                                        .font(.system(size: 12))
                                        .foregroundColor(GM.mute(dark))
                                }
                            }
                        }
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

                    GCard {
                        VStack(spacing: 12) {
                            HomeInfoRow(icon: "info.circle.fill", tile: GM.tileBlue(dark), text: "Proses penarikan: \(h.optString("withdraw_note"))")
                            HomeInfoRow(icon: "tag.fill", tile: GM.tileGreen(dark), text: "Harga \(formatRp(h.optInt64("price"))) per akun, berapa pun jumlah setoranmu.")
                            HomeInfoRow(icon: "wallet.pass.fill", tile: GM.tileViolet(dark), text: "Minimal penarikan \(formatRp(h.optInt64("min_withdraw"))).")
                        }
                    }
                } else {
                    SkeletonBlock(height: 170)
                    SkeletonBlock(height: 90)
                    SkeletonBlock(height: 160)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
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
                .font(.system(size: 13))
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
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(alignment: .top, spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.white.opacity(0.2))
                                    Image(systemName: "megaphone.fill")
                                        .foregroundColor(.white)
                                }
                                .frame(width: 40, height: 40)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(x.optString("title"))
                                        .font(.system(size: 15, weight: .heavy))
                                        .foregroundColor(.white)
                                    Text(x.optString("message"))
                                        .font(.system(size: 13))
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
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(GM.brand(dark))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 9)
                                        .background(GM.card(dark))
                                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(GM.grad)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 145)

                if items.count > 1 {
                    HStack(spacing: 6) {
                        ForEach(0..<items.count, id: \.self) { i in
                            Capsule()
                                .fill(i == pageIndex ? GM.brand(dark) : GM.line(dark))
                                .frame(width: i == pageIndex ? 18 : 7, height: 7)
                        }
                    }
                }
            }
            .task(id: items.count) {
                guard items.count > 1 else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    withAnimation {
                        pageIndex = (pageIndex + 1) % items.count
                    }
                }
            }
        }
    }
}

private struct HomeBalanceCard: View {
    @ObservedObject var vm: AppViewModel
    let h: JObj
    @Binding var hideBalance: Bool

    var body: some View {
        let name = h.optObj("user")?.optString("name") ?? ""
        let balance = h.optInt64("balance")
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(GM.grad)
                .overlay(
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.10))
                            .frame(width: 240, height: 240)
                            .offset(x: 130, y: -90)
                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 170, height: 170)
                            .offset(x: -130, y: 90)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                )

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Halo, \(name.isEmpty ? "..." : name)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { vm.refreshHome() }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.white)
                            .padding(6)
                    }
                }

                Text("Saldo tersedia")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.85))

                HStack {
                    Text(hideBalance ? "Rp ••••••" : formatRp(balance))
                        .font(.system(size: 32, weight: .heavy))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer()
                    Button(action: { hideBalance.toggle() }) {
                        Image(systemName: hideBalance ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(.white)
                            .padding(6)
                    }
                }

                HStack(spacing: 8) {
                    HomeQuickAction(icon: "paperplane.fill", label: "Stor Gmail") { vm.selectTab(2) }
                    HomeQuickAction(icon: "banknote.fill", label: "Tarik Saldo") { vm.selectTab(3) }
                    HomeQuickAction(icon: "clock.arrow.circlepath", label: "Riwayat") { vm.selectTab(1) }
                    HomeQuickAction(icon: "person.2.fill", label: "Referral") { vm.open(.referral) }
                }
                .padding(.top, 10)
            }
            .padding(16)
        }
    }
}

private struct HomeQuickAction: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .fill(Color.white.opacity(0.2))
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 50, height: 50)
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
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
                    .font(.system(size: 11))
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

                if let d = d {
                    let emergency = d.str("emergency")
                    let mt = d.optObj("maintenance")
                    let blocked = d.str("blocked")
                    let locked = emergency != nil || mt != nil || blocked != nil

                    if let em = emergency {
                        NoticeView(text: em, tile: GM.tileRose(dark), icon: "exclamationmark.triangle.fill")
                    }
                    if let mt = mt {
                        NoticeView(
                            text: "\(mt.optString("title")). \(mt.optString("message")) Saldo dan penarikan tetap bisa dipakai.",
                            tile: GM.tileAmber(dark),
                            icon: "wrench.and.screwdriver.fill"
                        )
                    }
                    if let bl = blocked {
                        NoticeView(text: "Batas setoran tercapai. \(bl)", tile: GM.tileRose(dark), icon: "lock.fill")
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
                                            .font(.system(size: 13))
                                            .foregroundColor(GM.ink2(dark))
                                        Spacer()
                                        Text("\(used) / \(limit)")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(GM.ink(dark))
                                    }
                                    AnimBar(
                                        progress: Double(used) / Double(limit),
                                        colors: used >= limit ? [GM.rose(dark), GM.rose(dark)] : nil
                                    )
                                    Text("Reset \(r.optString("reset"))")
                                        .font(.system(size: 11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                .padding(.top, 12)
                            }
                        }
                    }

                    if !locked {
                        GCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    SectionTitle(text: "Form Setoran")
                                    Spacer()
                                    Text("\(formatRp(d.optInt64("price"))) / setoran")
                                        .font(.system(size: 11, weight: .bold))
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
                                GField(text: $secret, label: "Password setoran", icon: "lock.fill", secure: false, showToggle: false)
                                Text("Password terlihat saat diketik dan dapat dilihat Owner, Admin, dan Reseller untuk verifikasi. Minimal 8 karakter.")
                                    .font(.system(size: 12))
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
                    }

                    if d.isNull("bulk_maintenance") {
                        GhostButton(text: "Setor banyak sekaligus", color: GM.brand(dark)) {
                            vm.open(.storBulk)
                        }
                    }

                    GCard {
                        SectionTitle(text: "Setoran terakhir")
                        Spacer().frame(height: 10)
                        let recent = d.objs("recent")
                        if recent.isEmpty {
                            EmptyStateView(icon: "envelope.fill", text: "Belum ada setoran. Pengajuan pertamamu akan muncul di sini.")
                        } else {
                            VStack(spacing: 10) {
                                ForEach(Array(recent.enumerated()), id: \.offset) { _, r in
                                    SubmissionRowView(email: r.optString("email"), time: r.optString("time"), status: r.optString("status"))
                                }
                            }
                        }
                    }
                } else {
                    SkeletonBlock(height: 120)
                    SkeletonBlock(height: 300)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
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

            if let mt = mt {
                NoticeView(text: "\(mt.optString("title")). \(mt.optString("message"))", tile: GM.tileAmber(dark), icon: "wrench.and.screwdriver.fill")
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
                                .font(.system(size: 12))
                                .foregroundColor(GM.rose(dark))
                        }
                    }
                }
            }

            GCard {
                VStack(alignment: .leading, spacing: 10) {
                    GField(text: $text, label: "Daftar email & password (maks. \(maxLines) baris)", multiline: true)
                    Text("Satu akun per baris: email lalu password, dipisah spasi, koma, atau |. Password minimal 8 karakter. Email yang sudah pernah disetor dan melebihi kuota akan dilewati.")
                        .font(.system(size: 12))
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
                    SegmentedView(options: ["Setoran Gmail", "Penarikan"], selected: $seg)

                    if let d = d {
                        if seg == 0 {
                            let subs = d.objs("submissions")
                            if subs.isEmpty {
                                GCard { EmptyStateView(icon: "envelope.fill", text: "Belum ada riwayat setoran.") }
                            } else {
                                ForEach(Array(subs.enumerated()), id: \.offset) { _, r in
                                    GCard {
                                        VStack(alignment: .leading, spacing: 6) {
                                            SubmissionRowView(email: r.optString("email"), time: r.optString("time"), status: r.optString("status"))
                                            if let reason = r.str("reason"), !reason.isEmpty {
                                                Text("Alasan: \(reason)")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(GM.rose(dark))
                                                    .padding(.top, 2)
                                            }
                                            if let appeal = r.str("appeal"), !appeal.isEmpty {
                                                Text("Banding: \(appeal)")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(GM.tileAmber(dark).fg)
                                            }
                                            if r.optBool("can_appeal") {
                                                Button("Ajukan banding") {
                                                    appealMsg = ""
                                                    appealForId = r.optInt("id")
                                                }
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(GM.brand(dark))
                                                .padding(.top, 4)
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            let wds = d.objs("withdrawals")
                            if wds.isEmpty {
                                GCard { EmptyStateView(icon: "banknote.fill", text: "Belum ada penarikan.") }
                            } else {
                                ForEach(Array(wds.enumerated()), id: \.offset) { _, r in
                                    GCard {
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack(spacing: 12) {
                                                TileView(icon: "banknote.fill", tile: GM.tileGreen(dark), size: 40)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(r.optString("method"))
                                                        .font(.system(size: 15, weight: .bold))
                                                        .foregroundColor(GM.ink(dark))
                                                    if !r.optString("account_name").isEmpty {
                                                        Text("a.n. \(r.optString("account_name"))")
                                                            .font(.system(size: 12))
                                                            .foregroundColor(GM.ink2(dark))
                                                    }
                                                    Text(r.optString("account"))
                                                        .font(.system(size: 12, design: .monospaced))
                                                        .foregroundColor(GM.ink2(dark))
                                                    Text(r.optString("time"))
                                                        .font(.system(size: 11))
                                                        .foregroundColor(GM.mute(dark))
                                                }
                                                Spacer()
                                                VStack(alignment: .trailing, spacing: 4) {
                                                    Text(formatRp(r.optInt64("amount")))
                                                        .font(.system(size: 15, weight: .heavy))
                                                        .foregroundColor(GM.ink(dark))
                                                    StatusPill(status: r.optString("status"))
                                                }
                                            }
                                            if let reason = r.str("reason"), !reason.isEmpty {
                                                Text("Alasan: \(reason)")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(GM.rose(dark))
                                            }
                                            if let u = r.str("proof_url"), !u.isEmpty {
                                                Button("Lihat bukti transfer") { proofURL = u }
                                                    .font(.system(size: 13, weight: .bold))
                                                    .foregroundColor(GM.brand(dark))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        SkeletonList(count: 4)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            if let id = appealForId {
                Color.black.opacity(0.45).ignoresSafeArea().onTapGesture { appealForId = nil }
                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ajukan banding")
                            .font(.system(size: 18, weight: .heavy))
                            .foregroundColor(GM.ink(dark))
                        Text("Jelaskan kenapa setoran ini seharusnya diterima.")
                            .font(.system(size: 13))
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
                                appealForId = nil
                            }
                        }
                        Button("Batal") { appealForId = nil }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(GM.mute(dark))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(24)
            }

            if let pUrl = proofURL {
                Color.black.opacity(0.55).ignoresSafeArea().onTapGesture { proofURL = nil }
                VStack(spacing: 10) {
                    AuthAsyncImage(urlString: pUrl, token: vm.authToken(), fallbackText: "Bukti", contentMode: .fit)
                        .frame(maxHeight: 420)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Button("Tutup") { proofURL = nil }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(GM.brand(dark))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .padding(14)
                .background(GM.card(dark))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(24)
            }
        }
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

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Saldo utama")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.85))
                        Text(formatRp(bal))
                            .font(.system(size: 34, weight: .heavy))
                            .foregroundColor(.white)
                        let note = d.optString("note")
                        if !note.isEmpty {
                            Text("Proses penarikan: \(note)")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.85))
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(GM.grad)
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

                    if let em = d.str("emergency"), !em.isEmpty {
                        NoticeView(text: em, tile: GM.tileRose(dark), icon: "exclamationmark.triangle.fill")
                    }

                    GCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionTitle(text: "Status penarikan")
                            if kurang > 0 {
                                AnimBar(progress: minWd > 0 ? Double(bal) / Double(minWd) : 1.0)
                                Text("Kurang \(formatRp(kurang)) lagi untuk bisa tarik saldo (minimal \(formatRp(minWd))).")
                                    .font(.system(size: 13))
                                    .foregroundColor(GM.ink2(dark))
                            } else {
                                Text("Saldo sudah memenuhi minimal penarikan \(formatRp(minWd)).")
                                    .font(.system(size: 13))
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

                    let refBal = d.optInt64("ref_balance")
                    if refBal > 0 {
                        GCard {
                            HStack(spacing: 12) {
                                TileView(icon: "gift.fill", tile: GM.tileViolet(dark))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Saldo referral belum diklaim")
                                        .font(.system(size: 12))
                                        .foregroundColor(GM.mute(dark))
                                    Text(formatRp(refBal))
                                        .font(.system(size: 18, weight: .heavy))
                                        .foregroundColor(GM.ink(dark))
                                }
                                Spacer()
                                Button("Klaim") { vm.open(.referral) }
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(GM.tileViolet(dark).fg)
                            }
                        }
                    }

                    GCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionTitle(text: "Mutasi saldo")
                            let tx = d.objs("transactions")
                            if tx.isEmpty {
                                EmptyStateView(icon: "doc.text.fill", text: "Belum ada mutasi saldo.")
                            } else {
                                ForEach(Array(tx.enumerated()), id: \.offset) { _, t in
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
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(GM.ink(dark))
                                            Text(t.optString("time"))
                                                .font(.system(size: 11))
                                                .foregroundColor(GM.mute(dark))
                                        }
                                        Spacer()
                                        Text((amt >= 0 ? "+" : "−") + formatRp(abs(amt)))
                                            .font(.system(size: 14, weight: .heavy))
                                            .foregroundColor(amt >= 0 ? GM.green(dark) : GM.rose(dark))
                                    }
                                }
                            }
                        }
                    }
                } else {
                    SkeletonBlock(height: 130)
                    SkeletonBlock(height: 120)
                    SkeletonList(count: 3, height: 64)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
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

                    Text("Metode")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(GM.ink2(dark))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(methods, id: \.self) { m in
                                ChoiceChip(text: m, selected: method == m) { method = m }
                            }
                        }
                    }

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
                                    .frame(width: 22, height: 22)
                                }
                            }
                            .onChange(of: pickedAvatar) { item in
                                guard let item = item else { return }
                                Task {
                                    if let data = try? await item.loadTransferable(type: Data.self) {
                                        vm.upload(ep: "staff.php", action: "avatar", fields: [:], fileField: "avatar", imageData: data, successTitle: "Foto profil diperbarui")
                                    }
                                    pickedAvatar = nil
                                }
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(u.optString("name", "-"))
                                    .font(.system(size: 18, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                                Text(u.optString("email"))
                                    .font(.system(size: 13))
                                    .foregroundColor(GM.mute(dark))
                                Text(role.capitalized)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                            }
                            Spacer()
                        }
                    }

                    if role != "member" {
                        NoticeView(
                            text: "Akun staf: buka Panel Staf (ikon perisai di atas) untuk ACC setoran, withdraw, live chat, dan kelola.",
                            tile: GM.tileBlue(dark)
                        )
                    }
                } else {
                    SkeletonBlock(height: 100)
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

                if let channel = h?.str("channel_url"), !channel.isEmpty {
                    GhostButton(text: "Buka Channel", color: GM.brand(dark)) {
                        if let u = URL(string: channel) { UIApplication.shared.open(u) }
                    }
                }

                GhostButton(text: "Keluar", color: GM.rose(dark), borderColor: GM.rose(dark)) {
                    confirmLogout = true
                }

                Text("Versi \(GMConfig.versionName) (\(GMConfig.versionCode)) · BY: FAIZ_FAHMI_ID")
                    .font(.system(size: 12))
                    .foregroundColor(GM.mute(dark))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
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

struct ReferralScreen: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let onBack: () -> Void
    @State private var shareText: String? = nil

    var body: some View {
        let dark = scheme == .dark
        let d = vm.data["referral"]

        SubScaffold(title: "Referral", onBack: onBack) {
            if let d = d {
                let pct = d.optInt("percent")
                VStack(spacing: 8) {
                    Image(systemName: "gift.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                    Text("PROGRAM REFERRAL REWARD")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text("Dapatkan \(pct)% bonus dari setoran pertama teman!")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color(hex: 0x3A63E8), Color(hex: 0x8B5CF6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        ReferralStepRow(n: "1", title: "Bagikan link", text: "Undang teman lewat link referral kamu.")
                        ReferralStepRow(n: "2", title: "Teman stor Gmail", text: "Teman daftar dan mengirim stor Gmail pertamanya.")
                        ReferralStepRow(n: "3", title: "Bonus otomatis", text: "\(pct)% hasil stor pertama teman masuk ke saldo referral. Stor selanjutnya milik teman 100%.")
                    }
                }

                let ref = d.optInt64("ref_balance")
                GCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Saldo referral (belum diklaim)")
                            .font(.system(size: 12))
                            .foregroundColor(GM.mute(dark))
                        Text(formatRp(ref))
                            .font(.system(size: 28, weight: .heavy))
                            .foregroundColor(GM.ink(dark))
                        Text("Klaim untuk memasukkan ke saldo utama, baru bisa ditarik ke e-wallet.")
                            .font(.system(size: 12))
                            .foregroundColor(GM.mute(dark))
                        GButton(
                            text: "Klaim ke Saldo Utama",
                            enabled: ref > 0 && !vm.busy,
                            color: GM.tileViolet(dark).fg
                        ) {
                            vm.act("claim_referral", refresh: ["referral", "wallet"], successTitle: "Bonus diklaim")
                        }
                        .padding(.top, 6)
                    }
                }

                GCard {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total bonus referral (sepanjang waktu)")
                            .font(.system(size: 12))
                            .foregroundColor(GM.mute(dark))
                        Text(formatRp(d.optInt64("total")))
                            .font(.system(size: 22, weight: .heavy))
                            .foregroundColor(GM.tileViolet(dark).fg)
                        let paid = d.optInt("paid")
                        Text(paid > 0 ? "\(paid) teman sudah memberi bonus." : "Belum ada teman yang menyetor.")
                            .font(.system(size: 12))
                            .foregroundColor(GM.mute(dark))
                    }
                }

                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Link referral kamu")
                        let link = d.optString("link")
                        Text(link)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(GM.ink2(dark))
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(GM.bg(dark))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        HStack(spacing: 10) {
                            GhostButton(text: "Salin", color: GM.brand(dark)) {
                                copyToClipboard(link, vm: vm)
                            }
                            GhostButton(text: "Bagikan", color: GM.brand(dark)) {
                                shareText = d.optString("share_text").isEmpty ? link : d.optString("share_text")
                            }
                        }
                    }
                }

                GCard {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionTitle(text: "Daftar undangan teman")
                        let friends = d.objs("friends")
                        if friends.isEmpty {
                            EmptyStateView(icon: "person.2.fill", text: "Belum ada teman bergabung.")
                        } else {
                            ForEach(Array(friends.enumerated()), id: \.offset) { _, f in
                                HStack(spacing: 12) {
                                    AvatarView(name: f.optString("name"), url: nil, token: vm.authToken(), size: 40)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(f.optString("name"))
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(GM.ink(dark))
                                        Text("Bergabung \(f.optString("joined"))")
                                            .font(.system(size: 11))
                                            .foregroundColor(GM.mute(dark))
                                    }
                                    Spacer()
                                    if f.isNull("bonus") {
                                        StatusPill(status: "pending")
                                    } else {
                                        Text("+\(formatRp(f.optInt64("bonus")))")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(GM.tileGreen(dark).fg)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(GM.tileGreen(dark).bg)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                SkeletonBlock(height: 200)
                SkeletonBlock(height: 150)
            }
        }
        .sheet(isPresented: Binding(
            get: { shareText != nil },
            set: { if !$0 { shareText = nil } }
        )) {
            if let text = shareText {
                ShareSheet(items: [text])
            }
        }
    }
}

private struct ReferralStepRow: View {
    @Environment(\.colorScheme) private var scheme
    let n: String
    let title: String
    let text: String

    var body: some View {
        let dark = scheme == .dark
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(GM.tileViolet(dark).bg)
                Text(n)
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(GM.tileViolet(dark).fg)
            }
            .frame(width: 30, height: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(GM.ink(dark))
                Text(text)
                    .font(.system(size: 12))
                    .foregroundColor(GM.mute(dark))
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

            SegmentedView(options: ["Mingguan", "Bulanan", "Semua waktu"], selected: $idx)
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
                }

                let top = d.objs("top")
                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Top Penyetor Gmail")
                        Text(d.optString("period_note"))
                            .font(.system(size: 12))
                            .foregroundColor(GM.mute(dark))

                        if top.isEmpty {
                            EmptyStateView(icon: "trophy.fill", text: "Belum ada setoran disetujui pada periode ini.")
                        } else {
                            if top.count >= 3 {
                                LeaderboardPodium(top: Array(top.prefix(3)), token: vm.authToken())
                                    .padding(.vertical, 6)
                            }
                            let rest = top.count >= 3 ? Array(top.dropFirst(3)) : top
                            ForEach(Array(rest.enumerated()), id: \.offset) { _, r in
                                RankRowView(
                                    rank: r.optInt("rank"),
                                    name: r.optString("name"),
                                    avatar: r.str("avatar_url"),
                                    token: vm.authToken(),
                                    sub: "\(r.optInt("count")) setoran",
                                    me: r.optBool("me"),
                                    level: r.str("level")
                                )
                            }
                        }
                    }
                }

                let refs = d.objs("referrers")
                GCard {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Top Referrer")
                        if refs.isEmpty {
                            EmptyStateView(icon: "person.2.fill", text: "Belum ada referrer.")
                        } else {
                            ForEach(Array(refs.enumerated()), id: \.offset) { _, r in
                                RankRowView(
                                    rank: r.optInt("rank"),
                                    name: r.optString("name"),
                                    avatar: r.str("avatar_url"),
                                    token: vm.authToken(),
                                    sub: "\(formatRp(r.optInt64("total"))) · \(r.optInt("friends")) teman",
                                    me: r.optBool("me"),
                                    level: nil
                                )
                            }
                        }
                    }
                }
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

    var body: some View {
        let dark = scheme == .dark
        let order = [top[1], top[0], top[2]]
        let heights: [CGFloat] = [70, 100, 54]
        let colors: [Color] = [Color(hex: 0x94A3B8), Color(hex: 0xF5B301), Color(hex: 0xD08040)]

        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<3, id: \.self) { i in
                let r = order[i]
                VStack(spacing: 5) {
                    AvatarView(name: r.optString("name"), url: r.str("avatar_url"), token: token, size: i == 1 ? 56 : 46)
                    Text(r.optString("name"))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(GM.ink(dark))
                        .lineLimit(1)
                    Text("\(r.optInt("count")) setoran")
                        .font(.system(size: 11))
                        .foregroundColor(GM.mute(dark))
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(colors[i])
                            .frame(height: heights[i])
                        Text("\(r.optInt("rank"))")
                            .font(.system(size: 22, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.top, 8)
                    }
                }
                .frame(maxWidth: .infinity)
            }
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
                .font(.system(size: 14, weight: .heavy))
                .foregroundColor(GM.mute(dark))
                .frame(width: 26)
            AvatarView(name: name, url: avatar, token: token, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(name + (me ? "  (kamu)" : ""))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(GM.ink(dark))
                let parts = [level, sub].compactMap { $0 }.filter { !$0.isEmpty }
                Text(parts.joined(separator: " · "))
                    .font(.system(size: 11))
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
                        TileView(icon: "tag.fill", tile: GM.tileAmber(dark), size: 60)
                        Text("HARGA PER AKUN" + (d.optBool("level_on") ? " · LEVEL \(d.optString("level_name").uppercased())" : ""))
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(GM.mute(dark))
                        Text(formatRp(d.optInt64("price")))
                            .font(.system(size: 36, weight: .heavy))
                            .foregroundColor(GM.brand(dark))
                        Text("Berapa pun jumlah setoranmu")
                            .font(.system(size: 12))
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
            } else {
                SkeletonBlock(height: 220)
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
                .font(.system(size: 13))
                .foregroundColor(GM.ink2(dark))
            Spacer(minLength: 0)
        }
    }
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
                if rules.isEmpty {
                    GCard { EmptyStateView(icon: "book.fill", text: "Rules belum diisi oleh Owner.") }
                } else {
                    ForEach(Array(rules.enumerated()), id: \.offset) { _, r in
                        GCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(r.optString("title"))
                                    .font(.system(size: 16, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                                ForEach(r.strs("lines"), id: \.self) { line in
                                    HStack(alignment: .top, spacing: 8) {
                                        Text("•")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(GM.brand(dark))
                                        Text(line)
                                            .font(.system(size: 13))
                                            .foregroundColor(GM.ink2(dark))
                                    }
                                }
                            }
                        }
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
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { idx, f in
                        GCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.22)) {
                                        openIdx = (openIdx == idx) ? -1 : idx
                                    }
                                }) {
                                    HStack {
                                        Text(f.optString("q"))
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundColor(GM.ink(dark))
                                            .multilineTextAlignment(.leading)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .foregroundColor(GM.mute(dark))
                                            .rotationEffect(.degrees(openIdx == idx ? 180 : 0))
                                    }
                                }
                                if openIdx == idx {
                                    Text(f.optString("a"))
                                        .font(.system(size: 13))
                                        .foregroundColor(GM.ink2(dark))
                                }
                            }
                        }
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
                                    .font(.system(size: 16, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                            }
                            Text("Dapatkan \(n) setoran disetujui hari ini → bonus \(formatRp(m.optInt64("daily_bonus")))")
                                .font(.system(size: 13))
                                .foregroundColor(GM.ink2(dark))
                            AnimBar(progress: Double(today) / Double(n))
                            Text("\(today) / \(n) hari ini")
                                .font(.system(size: 12))
                                .foregroundColor(GM.mute(dark))
                            GButton(
                                text: done ? "Sudah diklaim hari ini" : "Klaim bonus",
                                enabled: !done && today >= n && !vm.busy
                            ) {
                                vm.act("misi_claim", body: ["claim": "daily"], refresh: ["misi"], successTitle: "Bonus diklaim")
                            }
                        }
                    }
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
                                    .font(.system(size: 16, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                            }
                            Text("Ada setoran disetujui \(days) hari berturut-turut → bonus \(formatRp(m.optInt64("streak_bonus")))")
                                .font(.system(size: 13))
                                .foregroundColor(GM.ink2(dark))
                            AnimBar(progress: Double(cur) / Double(days))
                            Text("Streak kamu sekarang: \(streak) hari. Streak putus kalau satu hari tanpa setoran disetujui.")
                                .font(.system(size: 12))
                                .foregroundColor(GM.mute(dark))
                            GButton(
                                text: m.optBool("streak_can") ? "Klaim bonus streak" : "Belum tercapai",
                                enabled: m.optBool("streak_can") && !vm.busy
                            ) {
                                vm.act("misi_claim", body: ["claim": "streak"], refresh: ["misi"], successTitle: "Bonus diklaim")
                            }
                        }
                    }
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
            if let d = d {
                if !d.optBool("feature_on") {
                    NoticeView(text: "Fitur ini sedang dimatikan oleh Owner.", tile: GM.tileAmber(dark))
                }
                AutoWdFormView(vm: vm, d: d)
            } else {
                SkeletonBlock(height: 300)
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
                Text("Metode")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(GM.ink2(dark))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(methods, id: \.self) { m in
                            ChoiceChip(text: m, selected: method == m) { method = m }
                        }
                    }
                }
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
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(GM.rose(dark))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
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
            if let d = d {
                if d.optBool("verified") {
                    GCard { NoticeView(text: "Email kamu sudah terverifikasi.", tile: GM.tileGreen(dark)) }
                } else {
                    GCard {
                        VStack(alignment: .leading, spacing: 12) {
                            if d.optBool("required") {
                                NoticeView(text: "Owner mewajibkan verifikasi email sebelum menarik saldo.", tile: GM.tileAmber(dark))
                            }
                            Text("Kami kirim kode 6 digit ke \(d.optString("email")). Cek juga folder spam.")
                                .font(.system(size: 13))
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
                }
            } else {
                SkeletonBlock(height: 180)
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
            if let d = d {
                if !d.optBool("feature_on") {
                    GCard { NoticeView(text: "Fitur ini belum diaktifkan oleh Owner.", tile: GM.tileAmber(dark)) }
                } else if d.optBool("linked") {
                    GCard {
                        VStack(spacing: 12) {
                            NoticeView(text: "Terhubung. Notifikasi dikirim ke Telegram kamu.", tile: GM.tileGreen(dark))
                            GhostButton(text: "Putuskan Telegram", color: GM.rose(dark), borderColor: GM.rose(dark)) {
                                vm.act("tg_unlink", refresh: ["telegram"], successTitle: "Terputus")
                            }
                        }
                    }
                } else {
                    GCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tekan tombol, lalu di Telegram tekan Start.")
                                .font(.system(size: 13))
                                .foregroundColor(GM.ink2(dark))
                            if let link = d.str("link"), let u = URL(string: link) {
                                GButton(text: "Hubungkan Telegram") { UIApplication.shared.open(u) }
                            }
                            Text("Atau kirim manual ke bot:")
                                .font(.system(size: 12))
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
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                                Button("Buat kode baru") {
                                    vm.act("tg_newcode", refresh: ["telegram"], successTitle: "Kode baru dibuat")
                                }
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(GM.brand(dark))
                            }
                        }
                    }
                }
            } else {
                SkeletonBlock(height: 180)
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
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(GM.brand(dark))
            }
            if vm.notifs.isEmpty {
                GCard { EmptyStateView(icon: "bell.fill", text: "Belum ada notifikasi.") }
            } else {
                ForEach(vm.notifs) { n in
                    GCard {
                        HStack(alignment: .top, spacing: 12) {
                            TileView(icon: "bell.fill", tile: n.read ? GM.tileSlate(dark) : GM.tileBlue(dark), size: 40)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(n.title)
                                    .font(.system(size: 15, weight: n.read ? .medium : .heavy))
                                    .foregroundColor(GM.ink(dark))
                                if !n.body.isEmpty {
                                    Text(n.body)
                                        .font(.system(size: 13))
                                        .foregroundColor(GM.ink2(dark))
                                }
                                Text(n.time)
                                    .font(.system(size: 11))
                                    .foregroundColor(GM.mute(dark))
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Live Chat Views

@MainActor
final class AudioBubblePlayer: ObservableObject {
    @Published var isPlaying: Bool = false
    private var player: AVPlayer? = nil
    private var endObserver: NSObjectProtocol? = nil

    deinit {
        if let obs = endObserver { NotificationCenter.default.removeObserver(obs) }
    }

    func toggle(urlString: String, token: String?) {
        if isPlaying {
            player?.pause()
            isPlaying = false
            return
        }
        if let player = player {
            player.play()
            isPlaying = true
            return
        }
        guard let url = URL(string: urlString) else { return }
        var headers: [String: String] = ["X-App-Version": GMConfig.versionCode]
        if let tok = token, !tok.isEmpty { headers["X-Auth-Token"] = tok }
        let asset = AVURLAsset(url: url, options: ["AVURLAssetHTTPHeaderFieldsKey": headers])
        let item = AVPlayerItem(asset: asset)
        let p = AVPlayer(playerItem: item)
        endObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) { [weak self] _ in
            Task { @MainActor in
                self?.isPlaying = false
                self?.player?.seek(to: .zero)
            }
        }
        self.player = p
        p.play()
        isPlaying = true
    }
}

private struct AudioBubbleView: View {
    @Environment(\.colorScheme) private var scheme
    let urlString: String
    let dur: Int
    let mine: Bool
    let token: String?
    @StateObject private var audio = AudioBubblePlayer()

    var body: some View {
        let fg: Color = mine ? .white : GM.brand(scheme == .dark)
        Button(action: { audio.toggle(urlString: urlString, token: token) }) {
            HStack(spacing: 6) {
                Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                    .foregroundColor(fg)
                Text("Pesan suara · \(dur)s")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(fg)
            }
        }
    }
}

private struct ChatBubbleView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject var vm: AppViewModel
    let m: JObj

    var body: some View {
        let dark = scheme == .dark
        let who = m.optString("who")
        if who == "sys" {
            HStack {
                Spacer()
                Text(m.optString("body"))
                    .font(.system(size: 11))
                    .foregroundColor(GM.mute(dark))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(dark ? Color(hex: 0x1A2642) : Color(hex: 0xE6EBF6))
                    .clipShape(Capsule())
                Spacer()
            }
            .padding(.vertical, 4)
        } else {
            let mine = who == "me"
            let kind = m.optString("kind")
            HStack(alignment: .bottom, spacing: 8) {
                if mine { Spacer(minLength: 40) }
                if !mine {
                    let avName = m.optString("name").isEmpty ? m.optString("ini") : m.optString("name")
                    AvatarView(name: avName, url: siteUrl(m.optString("av")), token: vm.authToken(), size: 30)
                }
                VStack(alignment: mine ? .trailing : .leading, spacing: 2) {
                    Group {
                        if kind == "image", let u = siteUrl(m.optString("url")) {
                            AuthAsyncImage(urlString: u, token: vm.authToken(), fallbackText: "Foto", contentMode: .fit)
                                .frame(maxWidth: 230, maxHeight: 280)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .padding(4)
                        } else if kind == "audio", let u = siteUrl(m.optString("url")) {
                            AudioBubbleView(urlString: u, dur: m.optInt("dur"), mine: mine, token: vm.authToken())
                                .padding(12)
                        } else {
                            Text(m.optString("body"))
                                .font(.system(size: 14))
                                .foregroundColor(mine ? .white : GM.ink(dark))
                                .padding(12)
                        }
                    }
                    .background(
                        Group {
                            if mine { GM.grad } else { GM.card(dark) }
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Text(m.optString("t"))
                        .font(.system(size: 10))
                        .foregroundColor(GM.mute(dark))
                        .padding(.horizontal, 4)
                }
                if !mine { Spacer(minLength: 40) }
            }
            .padding(.vertical, 2)
        }
    }
}

private struct ChatFrameView<MenuContent: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let sub: String
    let avatarName: String
    let avatarUrl: String?
    let onBack: () -> Void
    let notice: String?
    @ObservedObject var st: ChatState
    @ObservedObject var vm: AppViewModel
    let inputEnabled: Bool
    let hint: String
    let onSend: (String) -> Void
    let onImage: (Data) -> Void
    let menuContent: MenuContent

    @State private var inputText: String = ""
    @State private var pickedPhoto: PhotosPickerItem? = nil

    init(
        title: String,
        sub: String,
        avatarName: String,
        avatarUrl: String?,
        onBack: @escaping () -> Void,
        notice: String?,
        st: ChatState,
        vm: AppViewModel,
        inputEnabled: Bool,
        hint: String,
        onSend: @escaping (String) -> Void,
        onImage: @escaping (Data) -> Void,
        @ViewBuilder menuContent: () -> MenuContent
    ) {
        self.title = title
        self.sub = sub
        self.avatarName = avatarName
        self.avatarUrl = avatarUrl
        self.onBack = onBack
        self.notice = notice
        self.st = st
        self.vm = vm
        self.inputEnabled = inputEnabled
        self.hint = hint
        self.onSend = onSend
        self.onImage = onImage
        self.menuContent = menuContent()
    }

    var body: some View {
        let dark = scheme == .dark
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(GM.ink(dark))
                        .frame(width: 36, height: 36)
                }
                AvatarView(name: avatarName, url: avatarUrl, token: vm.authToken(), size: 40)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(GM.ink(dark))
                        .lineLimit(1)
                    Text(sub)
                        .font(.system(size: 12))
                        .foregroundColor(GM.mute(dark))
                        .lineLimit(1)
                }
                Spacer()
                menuContent
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(GM.card(dark))

            if let notice = notice, !notice.isEmpty {
                NoticeView(text: notice, tile: GM.tileAmber(dark))
                    .padding(12)
            }

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(Array(st.msgs.enumerated()), id: \.offset) { idx, m in
                            ChatBubbleView(vm: vm, m: m)
                                .id(m.optInt64("id") != 0 ? Int(m.optInt64("id")) : idx)
                        }
                    }
                    .padding(12)
                }
                .onChange(of: st.msgs.count) { _ in
                    if let last = st.msgs.last {
                        let targetId = Int(last.optInt64("id"))
                        withAnimation {
                            proxy.scrollTo(targetId != 0 ? targetId : st.msgs.count - 1, anchor: .bottom)
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                PhotosPicker(selection: $pickedPhoto, matching: .images) {
                    Image(systemName: "photo.fill")
                        .font(.system(size: 20))
                        .foregroundColor(inputEnabled ? GM.brand(dark) : GM.mute(dark))
                        .frame(width: 38, height: 38)
                }
                .disabled(!inputEnabled)
                .onChange(of: pickedPhoto) { item in
                    guard let item = item else { return }
                    Task {
                        if let data = try? await item.loadTransferable(type: Data.self) {
                            onImage(data)
                        }
                        pickedPhoto = nil
                    }
                }

                TextField(hint, text: Binding(
                    get: { inputText },
                    set: { inputText = String($0.prefix(1000)) }
                ))
                .disabled(!inputEnabled)
                .font(.system(size: 14))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(GM.bg(dark))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(GM.line(dark), lineWidth: 1)
                )

                let canSend = inputEnabled && !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                Button(action: {
                    guard canSend else { return }
                    let msg = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
                    inputText = ""
                    onSend(msg)
                }) {
                    ZStack {
                        Circle().fill(canSend ? AnyShapeStyle(GM.grad) : AnyShapeStyle(GM.line(dark)))
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 44, height: 44)
                }
                .disabled(!canSend)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(GM.card(dark))
        }
        .background(GM.bg(dark).ignoresSafeArea())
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
        let sub: String = {
            if st.error != nil { return "Tidak tersedia" }
            if status == "waiting" { return "Antrean ke-\(info?.optInt("position") ?? 0) · estimasi \(info?.optInt("est_min") ?? 0) menit" }
            if status == "active" {
                return (info?.optBool("typing") == true) ? "sedang mengetik…" : "Terhubung dengan \(info?.optString("staff_name") ?? "")"
            }
            let online = raw?.optInt("online") ?? 0
            return online > 0 ? "\(online) staf online" : "Tim support"
        }()
        let greeting = raw?.optString("greeting") ?? ""
        let notice: String? = st.error ?? (maint
            ? "Live chat sedang maintenance. Coba lagi nanti."
            : ((status.isEmpty || status == "closed")
                ? (greeting.isEmpty ? "Tulis pesan untuk memulai chat dengan tim kami." : greeting)
                : nil))

        ChatFrameView(
            title: status == "active" ? (info?.optString("staff_name") ?? "Live Chat") : "Live Chat Support",
            sub: sub,
            avatarName: info?.optString("staff_name") ?? "S",
            avatarUrl: siteUrl(info?.optString("staff_av")),
            onBack: onBack,
            notice: notice,
            st: st,
            vm: vm,
            inputEnabled: st.error == nil && !maint,
            hint: "Tulis pesan…",
            onSend: { vm.chatSend(staff: false, text: $0) },
            onImage: { vm.chatImage(staff: false, imageData: $0) }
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
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(enabled ? color : GM.line(dark))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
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
                            .font(.system(size: 15, weight: .heavy))
                            .foregroundColor(GM.ink(dark))
                        Text(c == nil
                            ? "Ketuk untuk membuka"
                            : "\(c?.optInt("review") ?? 0) setoran · \(c?.optInt("withdrawals") ?? 0) withdraw · \(c?.optInt("chat_waiting") ?? 0) chat menunggu")
                            .font(.system(size: 12))
                            .foregroundColor(GM.mute(dark))
                    }
                    Spacer()
                    if vm.staffBadge > 0 {
                        Text("\(vm.staffBadge)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(GM.rose(dark))
                            .clipShape(Capsule())
                    }
                }
            }
        }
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

                GCard {
                    Text("Hari ini: \(t?.optInt("approved") ?? 0) setoran disetujui · \(t?.optInt("new_members") ?? 0) member baru · \(formatRp(t?.optInt64("paid") ?? 0)) dibayar")
                        .font(.system(size: 13))
                        .foregroundColor(GM.ink2(dark))
                }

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
            } else {
                SkeletonBlock(height: 140)
                SkeletonBlock(height: 200)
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
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(n)")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(tile.fg)
                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(GM.ink2(scheme == .dark))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tile.bg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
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

                ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
                    let id = r.optInt("id")
                    let isPending = r.optString("status") == "pending"
                    GCard {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                if isPending {
                                    Button(action: {
                                        if selected.contains(id) { selected.remove(id) } else { selected.insert(id) }
                                    }) {
                                        Image(systemName: selected.contains(id) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(selected.contains(id) ? GM.brand(dark) : GM.mute(dark))
                                    }
                                } else if d.optBool("can_delete") {
                                    Button(action: {
                                        if delSel.contains(id) { delSel.remove(id) } else { delSel.insert(id) }
                                    }) {
                                        Image(systemName: delSel.contains(id) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(delSel.contains(id) ? GM.rose(dark) : GM.mute(dark))
                                    }
                                }
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(r.optString("name"))
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(GM.ink(dark))
                                    let rev = r.str("reviewer").map { " · oleh \($0)" } ?? ""
                                    Text(r.optString("time") + rev)
                                        .font(.system(size: 11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                Spacer()
                                StatusPill(status: r.optString("status"))
                            }

                            CopyTextRow(vm: vm, text: r.optString("email"), label: "EMAIL")
                            CopyTextRow(vm: vm, text: r.optString("password"), label: "PASSWORD")

                            if let reason = r.str("reason"), !reason.isEmpty {
                                Text("Alasan: \(reason)")
                                    .font(.system(size: 12))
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

                ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
                    let id = r.optInt("id")
                    let ui = r.optString("ui")
                    let st = r.optString("status")
                    let isOpen = st == "pending" || st == "processing"

                    GCard {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 10) {
                                if d.optBool("can_delete") && (st == "paid" || st == "rejected") {
                                    Button(action: {
                                        if delSel.contains(id) { delSel.remove(id) } else { delSel.insert(id) }
                                    }) {
                                        Image(systemName: delSel.contains(id) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(delSel.contains(id) ? GM.rose(dark) : GM.mute(dark))
                                    }
                                }
                                TileView(icon: "wallet.pass.fill", tile: GM.tileGreen(dark), size: 40)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(r.optString("name"))
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(GM.ink(dark))
                                    let rev = r.str("reviewer").map { " · \($0)" } ?? ""
                                    Text(r.optString("time") + rev)
                                        .font(.system(size: 11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text(formatRp(r.optInt64("amount")))
                                        .font(.system(size: 15, weight: .heavy))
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
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(GM.tileAmber(dark).fg)
                            }
                            if r.optBool("two_step") {
                                let app = r.str("approver").map { " (tahap 1: \($0))" } ?? ""
                                Text("Nominal besar: perlu persetujuan 2 tahap\(app)")
                                    .font(.system(size: 12))
                                    .foregroundColor(GM.tileAmber(dark).fg)
                            }
                            if let reason = r.str("reason"), !reason.isEmpty {
                                Text("Alasan: \(reason)")
                                    .font(.system(size: 12))
                                    .foregroundColor(GM.rose(dark))
                            }
                            if let pUrl = r.str("proof_url"), !pUrl.isEmpty {
                                Button("Lihat bukti transfer") { proofView = pUrl }
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                            }

                            if isOpen {
                                Group {
                                    if ui == "wait_owner" {
                                        Text("Menunggu persetujuan Owner.")
                                            .font(.system(size: 12))
                                            .foregroundColor(GM.mute(dark))
                                    } else if ui == "wait_other" {
                                        Text("Menunggu staf lain/Owner untuk membayar.")
                                            .font(.system(size: 12))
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
                                                            .font(.system(size: 12, weight: .bold))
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

                let waiting = d.objs("waiting")
                let mine = d.objs("mine")
                let others = d.objs("others")

                SectionTitle(text: "Menunggu antrean (\(waiting.count))")
                if waiting.isEmpty {
                    GCard { EmptyStateView(icon: "paperplane.fill", text: "Tidak ada antrean. Semua sudah ditangani.") }
                } else {
                    ForEach(Array(waiting.enumerated()), id: \.offset) { _, t in
                        ThreadRowView(vm: vm, t: t, actionLabel: "Ambil", color: GM.brand(dark)) {
                            vm.staffClaim(id: t.optInt("id"), openAfter: true)
                        }
                    }
                }

                SectionTitle(text: "Chat saya (\(mine.count))")
                if mine.isEmpty {
                    GCard { EmptyStateView(icon: "paperplane.fill", text: "Belum ada chat yang kamu tangani.") }
                } else {
                    ForEach(Array(mine.enumerated()), id: \.offset) { _, t in
                        ThreadRowView(vm: vm, t: t, actionLabel: "Buka", color: GM.green(dark)) {
                            vm.openChatRoom(t.optInt("id"))
                        }
                    }
                }

                if d.optBool("can_all") {
                    SectionTitle(text: "Ditangani staf lain (\(others.count))")
                    ForEach(Array(others.enumerated()), id: \.offset) { _, t in
                        ThreadRowView(vm: vm, t: t, actionLabel: "Ambil alih", color: GM.tileAmber(dark).fg) {
                            vm.staffClaim(id: t.optInt("id"), openAfter: true)
                        }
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
        let sub: String = {
            if info == nil { return "Memuat…" }
            if info?.optBool("typing") == true { return "sedang mengetik…" }
            if status == "waiting" { return "Menunggu diambil · \(info?.optString("email") ?? "")" }
            return info?.optString("email") ?? ""
        }()
        let notice: String? = st.error ?? ((info != nil && !mine && status != "waiting")
            ? "Chat ini ditangani staf lain."
            : (status == "waiting" ? "Ambil chat ini dulu untuk membalas." : nil))

        ChatFrameView(
            title: info?.optString("name") ?? "Chat",
            sub: sub,
            avatarName: info?.optString("name") ?? "?",
            avatarUrl: siteUrl(info?.optString("av")),
            onBack: onBack,
            notice: notice,
            st: st,
            vm: vm,
            inputEnabled: st.error == nil && mine,
            hint: mine ? "Balas pesan…" : "Ambil chat dulu untuk membalas",
            onSend: { vm.chatSend(staff: true, text: $0) },
            onImage: { vm.chatImage(staff: true, imageData: $0) }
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
                ForEach(Array(pending.enumerated()), id: \.offset) { _, a in
                    let id = a.optInt("id")
                    GCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(a.optString("name"))
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(GM.ink(dark))
                            CopyTextRow(vm: vm, text: a.optString("email"), label: "EMAIL")
                            let rejBy = a.str("rejected_by").map { " oleh \($0)" } ?? ""
                            let rejReason = a.str("reject_reason").map { ": \($0)" } ?? ""
                            Text("Ditolak\(rejBy)\(rejReason)")
                                .font(.system(size: 12))
                                .foregroundColor(GM.rose(dark))
                            Text("“\(a.optString("message"))”")
                                .font(.system(size: 13))
                                .foregroundColor(GM.ink2(dark))
                            Text(a.optString("time"))
                                .font(.system(size: 11))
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
                }
                if !done.isEmpty {
                    SectionTitle(text: "Sudah diputuskan")
                    GCard {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(done.enumerated()), id: \.offset) { _, a in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(a.optString("name")) · \(a.optString("email"))")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(GM.ink(dark))
                                    let replyPart = a.str("reply").map { " — \($0)" } ?? ""
                                    Text((a.optBool("accepted") ? "Diterima" : "Ditolak") + replyPart + " · " + a.optString("time"))
                                        .font(.system(size: 11))
                                        .foregroundColor(GM.mute(dark))
                                }
                            }
                        }
                    }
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
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { _, u in
                        Button(action: { selectedUser = u }) {
                            GCard {
                                HStack(spacing: 12) {
                                    AvatarView(name: u.optString("name"), url: u.str("avatar_url"), token: vm.authToken(), size: 44)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(u.optString("name"))
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(GM.ink(dark))
                                            .lineLimit(1)
                                        Text(u.optString("email"))
                                            .font(.system(size: 12))
                                            .foregroundColor(GM.mute(dark))
                                            .lineLimit(1)
                                        Text("\(u.optString("role").capitalized) · \(formatRp(u.optInt64("balance"))) · referral \(formatRp(u.optInt64("ref_balance"))) · gabung \(u.optString("joined"))")
                                            .font(.system(size: 11))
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
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { _, a in
                        let id = a.optInt("id")
                        GCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(a.optString("title"))
                                        .font(.system(size: 15, weight: .heavy))
                                        .foregroundColor(GM.ink(dark))
                                    Spacer()
                                    Toggle("", isOn: Binding(
                                        get: { a.optBool("active") },
                                        set: { _ in vm.sact("ann_act", body: ["action": "toggle", "id": id], refresh: ["ann"]) }
                                    ))
                                    .labelsHidden()
                                }
                                Text(a.optString("message"))
                                    .font(.system(size: 13))
                                    .foregroundColor(GM.ink2(dark))
                                    .lineLimit(3)
                                HStack(spacing: 16) {
                                    Button("Ubah") { editItem = a }
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(GM.brand(dark))
                                    Button("Hapus") {
                                        confirmInfo = ("Hapus pengumuman ini?", {
                                            vm.sact("ann_act", body: ["action": "delete", "id": id], refresh: ["ann"])
                                        })
                                    }
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(GM.rose(dark))
                                }
                                .padding(.top, 4)
                            }
                        }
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
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
                        GCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(r.optString("email"))
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .foregroundColor(GM.ink(dark))
                                    let rs = r.optString("reason")
                                    Text((rs.isEmpty ? "-" : rs) + " · " + r.optString("time"))
                                        .font(.system(size: 11))
                                        .foregroundColor(GM.mute(dark))
                                }
                                Spacer()
                                Button("Hapus") {
                                    vm.sact("blacklist_act", body: ["action": "remove", "id": r.optInt("id")], refresh: ["blacklist"])
                                }
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(GM.rose(dark))
                            }
                        }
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
                } else {
                    ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
                        GCard {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(r.optString("action").replacingOccurrences(of: "_", with: " "))
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(GM.brand(dark))
                                let detail = r.optString("detail")
                                if !detail.isEmpty {
                                    Text(detail)
                                        .font(.system(size: 13))
                                        .foregroundColor(GM.ink2(dark))
                                }
                                Text("\(r.optString("who")) (\(r.optString("role"))) · \(r.optString("time"))")
                                    .font(.system(size: 11))
                                    .foregroundColor(GM.mute(dark))
                            }
                        }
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
                    ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                        GCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.0)
                                    .font(.system(size: 12))
                                    .foregroundColor(GM.mute(dark))
                                Text(item.2 ? formatRp(item.1) : "\(item.1)")
                                    .font(.system(size: 17, weight: .heavy))
                                    .foregroundColor(GM.ink(dark))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                        }
                    }
                }
            } else {
                SkeletonBlock(height: 300)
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
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(filled ? .white : GM.ink(dark))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(bg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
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
                    }
                } else if let err = err {
                    NoticeView(text: err, tile: GM.tileRose(dark))
                    GButton(text: "Coba lagi") { vm.loadPanel(ref) }
                } else {
                    SkeletonBlock(height: 110)
                    SkeletonBlock(height: 220)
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
                                    .font(.system(size: 11))
                                    .foregroundColor(GM.mute(dark))
                            }
                            Text(b.optString("title"))
                                .font(.system(size: 17, weight: .heavy))
                                .foregroundColor(GM.ink(dark))
                        }
                        Spacer()
                        if !b.optString("pill").isEmpty {
                            PillTagView(text: b.optString("pill"), tone: b.optString("tone"))
                        }
                    }
                    if !b.optString("text").isEmpty {
                        Text(b.optString("text"))
                            .font(.system(size: 12))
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
                    .font(.system(size: 13))
                    .foregroundColor(GM.ink2(dark))
            case "muted":
                Text(txt)
                    .font(.system(size: 13))
                    .foregroundColor(GM.mute(dark))
            default:
                Text(txt)
                    .font(.system(size: 11.5))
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
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                        Spacer()
                        Text(b.optString("text"))
                            .font(.system(size: 13))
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
            ForEach(Array(items.enumerated()), id: \.offset) { _, s in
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
                            .font(.system(size: 11))
                            .foregroundColor(GM.mute(dark))
                        Text(s.optString("value"))
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(tile?.fg ?? GM.ink(dark))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(tile?.bg ?? GM.card(dark))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(tile?.fg ?? GM.line(dark), lineWidth: 1)
                    )
                }
                .disabled(go.isEmpty)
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
                if edit != nil { isOpen.toggle() }
            }) {
                HStack(alignment: .top, spacing: 12) {
                    TileView(icon: faIcon(it.optString("icon")), tile: panelTone(it.optString("tone"), dark: dark), size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(it.optString("title"))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(GM.ink(dark))
                            .multilineTextAlignment(.leading)
                        if !it.optString("sub").isEmpty {
                            Text(it.optString("sub"))
                                .font(.system(size: 12))
                                .foregroundColor(GM.mute(dark))
                                .multilineTextAlignment(.leading)
                        }
                    }
                    Spacer()
                    if pill.count >= 2 {
                        PillTagView(text: pill[0], tone: pill[1])
                    }
                    if edit != nil {
                        Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                            .foregroundColor(GM.mute(dark))
                    }
                }
            }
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

            ForEach(Array(fields.enumerated()), id: \.offset) { _, f in
                PFieldView(vm: vm, f: f, values: $values)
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
