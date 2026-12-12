import Foundation

final class FileStore: ObservableObject {
    @Published var files: [URL] = []
    @Published var errorMessage: String?

    let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]

    static let template = """
    <!DOCTYPE html>
    <html lang="ru">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>Моя страница</title>
      <style>
        body { font-family: -apple-system, sans-serif; padding: 20px; }
      </style>
    </head>
    <body>
      <h1>Привет!</h1>
      <button onclick="alert('Работает!')">Нажми меня</button>
    </body>
    </html>
    """

    init() { reload() }

    func reload() {
        let all = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []
        files = all
            .filter { ["html", "htm"].contains($0.pathExtension.lowercased()) }
            .sorted { date($0) > date($1) }
    }

    private func date(_ url: URL) -> Date {
        (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
    }

    // Свободное имя: "страница.html", "страница 2.html" и так далее
    private func freeURL(name: String, ext: String = "html") -> URL {
        var base = name.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "/", with: "-")
        if base.lowercased().hasSuffix("." + ext) { base = String(base.dropLast(ext.count + 1)) }
        if base.isEmpty || base.hasPrefix(".") { base = "страница" }
        var url = folder.appendingPathComponent("\(base).\(ext)")
        var number = 2
        while FileManager.default.fileExists(atPath: url.path) {
            url = folder.appendingPathComponent("\(base) \(number).\(ext)")
            number += 1
        }
        return url
    }

    func create(name: String, code: String) -> URL? {
        let url = freeURL(name: name)
        do {
            try write(code, to: url, encoding: .utf8)
            reload()
            return url
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func read(_ url: URL) -> (String, String.Encoding)? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        for encoding in [String.Encoding.utf8, .windowsCP1251, .isoLatin1] {
            if var text = String(data: data, encoding: encoding) {
                if text.hasPrefix("\u{FEFF}") { text.removeFirst() }
                return (text, encoding)
            }
        }
        return nil
    }

    func write(_ text: String, to url: URL, encoding: String.Encoding) throws {
        var data = text.data(using: encoding) ?? Data(text.utf8)
        let isUTF8 = encoding == .utf8 || text.data(using: encoding) == nil
        // Без указания кодировки русские буквы могут превратиться в кракозябры
        if isUTF8 && text.range(of: "charset", options: .caseInsensitive) == nil {
            data = Data([0xEF, 0xBB, 0xBF]) + data
        }
        try data.write(to: url, options: .atomic)
    }

    func importFile(_ source: URL) -> URL? {
        let access = source.startAccessingSecurityScopedResource()
        defer { if access { source.stopAccessingSecurityScopedResource() } }

        // Файл уже в нашей папке: просто открываем
        if source.deletingLastPathComponent().resolvingSymlinksInPath().path
            == folder.resolvingSymlinksInPath().path {
            reload()
            return folder.appendingPathComponent(source.lastPathComponent)
        }

        let ext = source.pathExtension.lowercased() == "htm" ? "htm" : "html"
        let target = freeURL(name: source.deletingPathExtension().lastPathComponent, ext: ext)
        do {
            try Data(contentsOf: source).write(to: target, options: .atomic)
            reload()
            return target
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func rename(_ url: URL, to name: String) {
        if name == url.deletingPathExtension().lastPathComponent { return }
        do {
            try FileManager.default.moveItem(at: url, to: freeURL(name: name, ext: url.pathExtension))
        } catch {
            errorMessage = error.localizedDescription
        }
        reload()
    }

    func delete(_ url: URL) {
        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            errorMessage = error.localizedDescription
        }
        reload()
    }
}
