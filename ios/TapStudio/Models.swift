import Foundation

enum ActionKind: String, Codable, CaseIterable, Identifiable {
    case link = "Open a link", shortcut = "Run a Shortcut", checklist = "Checklist", timer = "Timer", log = "Log a tap"
    var id: String { rawValue }
}

struct Tag: Identifiable, Codable {
    var id: String = String(UUID().uuidString.prefix(5)).lowercased()
    var name: String = ""
    var kind: ActionKind = .shortcut
    var text: String = ""      // link URL, shortcut name, log label, or checklist items (one per line)
    var minutes: Int = 10
    var writtenAt: Date?

    /// Same link format as the web app, so the hosted app runs the action on tap.
    func link(base: String) -> URL? {
        var arr: [Any] = [name]
        switch kind {
        case .link: arr += ["l", text]
        case .shortcut: arr += ["s", text]
        case .timer: arr += ["t", minutes, text]
        case .log: arr += ["g", text]
        case .checklist: arr += ["c"] + text.split(separator: "\n").map(String.init)
        }
        guard let data = try? JSONSerialization.data(withJSONObject: arr) else { return nil }
        let b64 = data.base64EncodedString().replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
        let b = base.hasSuffix("/") ? base : base + "/"
        return URL(string: "\(b)#t-\(id).\(b64)")
    }
}

final class Store: ObservableObject {
    @Published var tags: [Tag] = [] { didSet { save() } }
    @Published var base: String = "https://tap-studio-ashy.vercel.app/" { didSet { UserDefaults.standard.set(base, forKey: "base") } }
    init() {
        if let d = UserDefaults.standard.data(forKey: "tags"), let t = try? JSONDecoder().decode([Tag].self, from: d) { tags = t }
        base = UserDefaults.standard.string(forKey: "base") ?? base
    }
    private func save() { UserDefaults.standard.set(try? JSONEncoder().encode(tags), forKey: "tags") }
}
