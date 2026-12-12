import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var store: FileStore
    @State private var path: [URL] = []
    @State private var showImporter = false
    @State private var showNewName = false
    @State private var newName = ""
    @State private var renaming: URL?
    @State private var renameText = ""

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    Button { newName = ""; showNewName = true } label: {
                        Label("Создать новый файл", systemImage: "doc.badge.plus")
                    }
                    Button { pasteAsFile() } label: {
                        Label("Вставить код из буфера", systemImage: "doc.on.clipboard")
                    }
                    Button { showImporter = true } label: {
                        Label("Открыть из «Файлов»", systemImage: "folder")
                    }
                }
                Section("Мои файлы") {
                    if store.files.isEmpty {
                        Text("Пока пусто").foregroundColor(.secondary)
                    }
                    ForEach(store.files, id: \.self) { url in
                        NavigationLink(value: url) {
                            Label(url.lastPathComponent, systemImage: "chevron.left.forwardslash.chevron.right")
                        }
                        .swipeActions {
                            Button(role: .destructive) { store.delete(url) } label: {
                                Label("Удалить", systemImage: "trash")
                            }
                            Button {
                                renameText = url.deletingPathExtension().lastPathComponent
                                renaming = url
                            } label: {
                                Label("Имя", systemImage: "pencil")
                            }
                            .tint(.orange)
                        }
                    }
                }
            }
            .navigationTitle("HTML Viewer")
            .navigationDestination(for: URL.self) { EditorView(url: $0) }
            .onAppear { store.reload() }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.html]) { result in
            if case .success(let url) = result, let file = store.importFile(url) {
                path = [file]
            }
        }
        .onOpenURL { url in
            if let file = store.importFile(url) { path = [file] }
        }
        .alert("Новый файл", isPresented: $showNewName) {
            TextField("Название", text: $newName)
            Button("Создать") {
                if let file = store.create(name: newName, code: FileStore.template) { path = [file] }
            }
            Button("Отмена", role: .cancel) {}
        }
        .alert("Переименовать", isPresented: Binding(
            get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("Название", text: $renameText)
            Button("Сохранить") {
                if let url = renaming { store.rename(url, to: renameText) }
            }
            Button("Отмена", role: .cancel) {}
        }
        .alert("Сообщение", isPresented: Binding(
            get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(store.errorMessage ?? "")
        }
    }

    private func pasteAsFile() {
        guard let code = UIPasteboard.general.string, !code.isEmpty else {
            store.errorMessage = "Буфер обмена пуст. Сначала скопируйте HTML-код."
            return
        }
        if let file = store.create(name: "вставленный код", code: code) { path = [file] }
    }
}
