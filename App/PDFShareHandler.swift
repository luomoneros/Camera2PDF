import UIKit
import WebKit

/// Riceve il PDF dalla pagina e apre il menu Condividi (File, Mail, WhatsApp, Stampa...).
/// Risponde true se il PDF è stato condiviso o salvato, false se l'utente ha annullato.
final class PDFShareHandler: NSObject, WKScriptMessageHandlerWithReply {
    private weak var presenter: UIViewController?

    init(presenter: UIViewController) {
        self.presenter = presenter
    }

    func userContentController(_ userContentController: WKUserContentController,
                               didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        guard let body = message.body as? [String: Any],
              let name = body["name"] as? String,
              let base64 = body["data"] as? String,
              let pdf = Data(base64Encoded: base64),
              let presenter = presenter
        else {
            replyHandler(nil, "PDF non valido")
            return
        }

        let safeName = name.replacingOccurrences(of: "/", with: "-")
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let file = folder.appendingPathComponent(safeName)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try pdf.write(to: file, options: .atomic)
        } catch {
            replyHandler(nil, error.localizedDescription)
            return
        }

        let share = UIActivityViewController(activityItems: [file], applicationActivities: nil)
        // Alcune destinazioni chiamano il completamento più volte: si risponde una volta sola.
        var answered = false
        share.completionWithItemsHandler = { activity, completed, _, _ in
            guard !answered, completed || activity == nil else { return }
            answered = true
            try? FileManager.default.removeItem(at: folder)
            replyHandler(completed, nil)
        }
        share.popoverPresentationController?.sourceView = presenter.view
        share.popoverPresentationController?.sourceRect = CGRect(x: presenter.view.bounds.midX,
                                                                 y: presenter.view.bounds.maxY - 60,
                                                                 width: 1, height: 1)
        presenter.present(share, animated: true)
    }
}
