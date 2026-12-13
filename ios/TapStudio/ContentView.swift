import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: Store
    @State private var editing: Tag?
    var body: some View {
        NavigationStack {
            List {
                ForEach(store.tags) { t in
                    Button { editing = t } label: {
                        VStack(alignment: .leading) {
                            Text(t.name.isEmpty ? "Untitled" : t.name).foregroundStyle(.primary)
                            Text(t.writtenAt.map { "Written \($0.formatted(date: .abbreviated, time: .shortened))" } ?? "Not written yet")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }.onDelete { store.tags.remove(atOffsets: $0) }
                Section("Tag address") { TextField("https://", text: $store.base).textInputAutocapitalization(.never).keyboardType(.URL) }
            }
            .navigationTitle("Tags")
            .toolbar { Button("Add") { editing = Tag() } }
            .sheet(item: $editing) { TagEditor(tag: $0) }
        }
    }
}

struct TagEditor: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State var tag: Tag
    @StateObject private var writer = NFCWriter()
    @State private var message: String?
    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $tag.name)
                Picker("On tap", selection: $tag.kind) { ForEach(ActionKind.allCases) { Text($0.rawValue).tag($0) } }
                switch tag.kind {
                case .timer: Stepper("\(tag.minutes) minutes", value: $tag.minutes, in: 1...180); TextField("Label", text: $tag.text)
                case .checklist: TextEditor(text: $tag.text).frame(minHeight: 110)
                case .shortcut: TextField("Exact Shortcut name", text: $tag.text)
                case .link: TextField("https://", text: $tag.text).textInputAutocapitalization(.never).keyboardType(.URL)
                case .log: TextField("Event name", text: $tag.text)
                }
                Section {
                    Button("Write to Tag") { write() }.disabled(!NFCWriter.available || tag.name.isEmpty)
                } footer: { Text(message ?? (NFCWriter.available ? "Hold your iPhone to the tag after tapping." : "NFC writing isn't available on this device.")) }
            }
            .navigationTitle("Tag").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save(); dismiss() } }
            }
        }
    }
    func save() {
        if let i = store.tags.firstIndex(where: { $0.id == tag.id }) { store.tags[i] = tag } else { store.tags.append(tag) }
    }
    func write() {
        guard let url = tag.link(base: store.base) else { message = "Couldn't build link."; return }
        writer.write(url) { r in
            switch r {
            case .success: tag.writtenAt = Date(); save(); message = "Written. Tap the tag to test it."
            case .failure(let e): message = e.localizedDescription
            }
        }
    }
}
