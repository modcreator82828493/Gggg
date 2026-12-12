import SwiftUI

struct EditorView: View {
    @EnvironmentObject var store: FileStore
    @Environment(\.scenePhase) private var scenePhase
    let url: URL

    @State private var text = ""
    @State private var savedText = ""
    @State private var encoding = String.Encoding.utf8
    @State private var loaded = false
    @State private var showPreview = false

    var body: some View {
        CodeEditor(text: $text)
            .navigationTitle(url.lastPathComponent)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            if let code = UIPasteboard.general.string { text += code }
                        } label: { Label("Вставить в конец", systemImage: "doc.on.clipboard") }
                        Button {
                            if let code = UIPasteboard.general.string { text = code }
                        } label: { Label("Заменить всё из буфера", systemImage: "arrow.triangle.2.circlepath") }
                        Button {
                            UIPasteboard.general.string = text
                        } label: { Label("Скопировать весь код", systemImage: "doc.on.doc") }
                        ShareLink(item: url) { Label("Поделиться", systemImage: "square.and.arrow.up") }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    Button {
                        hideKeyboard()
                        save()
                        showPreview = true
                    } label: {
                        Label("Запустить", systemImage: "play.fill")
                    }
                    .disabled(!loaded)
                }
            }
            .onAppear(perform: load)
            .onDisappear(perform: save)
            .onChange(of: scenePhase) { phase in
                if phase != .active { save() }
            }
            .fullScreenCover(isPresented: $showPreview) {
                PreviewView(file: url, folder: store.folder)
            }
    }

    private func load() {
        guard !loaded else { return }
        guard let (content, fileEncoding) = store.read(url) else {
            store.errorMessage = "Не удалось прочитать файл"
            return
        }
        text = content
        savedText = content
        encoding = fileEncoding
        loaded = true
    }

    private func save() {
        guard loaded, text != savedText,
              FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            try store.write(text, to: url, encoding: encoding)
            savedText = text
        } catch {
            store.errorMessage = error.localizedDescription
        }
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
