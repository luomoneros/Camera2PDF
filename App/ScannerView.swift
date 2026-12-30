import SwiftUI
import UIKit
import WebKit

/// Mostra l'interfaccia dello scanner (Web/index.html), inclusa nell'app: non serve la rete.
struct ScannerView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> ScannerViewController { ScannerViewController() }
    func updateUIViewController(_ controller: ScannerViewController, context: Context) {}
}

final class ScannerViewController: UIViewController {
    private var webView: WKWebView!
    private let page = URL(string: "camera2pdf://app/index.html")!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let configuration = WKWebViewConfiguration()
        // Uno schema proprio dà alla pagina un'origine stabile, così le pagine in lavorazione restano salvate.
        configuration.setURLSchemeHandler(BundleSchemeHandler(), forURLScheme: "camera2pdf")
        configuration.userContentController.addScriptMessageHandler(PDFShareHandler(presenter: self),
                                                                    contentWorld: .page,
                                                                    name: "camera2pdf")

        webView = WKWebView(frame: view.bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.navigationDelegate = self
        view.addSubview(webView)
        webView.load(URLRequest(url: page))
    }
}

extension ScannerViewController: WKNavigationDelegate {
    // Se iOS chiude il processo web per liberare memoria, si ricarica: le pagine vengono riprese da sole.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.load(URLRequest(url: page))
    }
}

/// Serve i file della cartella Web inclusa nell'app.
final class BundleSchemeHandler: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url,
              url.lastPathComponent == "index.html",
              let file = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web"),
              let data = try? Data(contentsOf: file),
              let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                             headerFields: ["Content-Type": "text/html; charset=utf-8",
                                                            "Content-Length": String(data.count)])
        else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        task.didReceive(response)
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}
