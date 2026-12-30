import SwiftUI

@main
struct Camera2PDFApp: App {
    var body: some Scene {
        WindowGroup {
            ScannerView()
                .ignoresSafeArea()
        }
    }
}
