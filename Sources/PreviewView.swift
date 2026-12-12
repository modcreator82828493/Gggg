import SwiftUI
import WebKit

struct PreviewView: View {
    @Environment(\.dismiss) private var dismiss
    let file: URL
    let folder: URL
    @State private var reloadID = UUID()

    var body: some View {
        NavigationStack {
            WebView(file: file, folder: folder)
                .id(reloadID)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(file.lastPathComponent)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Закрыть") { dismiss() }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button { reloadID = UUID() } label: { Image(systemName: "arrow.clockwise") }
                    }
                }
        }
    }
}

struct WebView: UIViewRepresentable {
    let file: URL
    let folder: URL

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let web = WKWebView(frame: .zero, configuration: config)
        web.uiDelegate = context.coordinator
        web.loadFileURL(file, allowingReadAccessTo: folder)
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    // Без этого alert(), confirm() и prompt() на странице не работают
    final class Coordinator: NSObject, WKUIDelegate {
        private func present(_ alert: UIAlertController, from web: WKWebView, fallback: () -> Void) {
            var top = web.window?.rootViewController
            while let next = top?.presentedViewController { top = next }
            if let top = top { top.present(alert, animated: true) } else { fallback() }
        }

        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
            present(alert, from: webView, fallback: completionHandler)
        }

        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
            present(alert, from: webView) { completionHandler(false) }
        }

        func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String,
                     defaultText: String?, initiatedByFrame frame: WKFrameInfo,
                     completionHandler: @escaping (String?) -> Void) {
            let alert = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
            alert.addTextField { $0.text = defaultText }
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel) { _ in completionHandler(nil) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(alert.textFields?.first?.text)
            })
            present(alert, from: webView) { completionHandler(nil) }
        }
    }
}
