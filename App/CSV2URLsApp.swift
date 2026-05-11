import SwiftUI

@main
struct CSV2URLsApp: App {
    @State private var viewModel = ImportViewModel()

    var body: some Scene {
        WindowGroup("CSV2URLs", id: "main") {
            ContentView(viewModel: viewModel)
                .frame(minWidth: 820, minHeight: 620)
        }
        .defaultSize(width: 960, height: 680)
        .commands {
            CommandMenu("CSV2URLs") {
                Button("Open CSV") {
                    viewModel.presentImportPicker()
                }
                .keyboardShortcut("o", modifiers: [.command])

                Button("Export TXT") {
                    viewModel.presentExportPanel()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])
                .disabled(!viewModel.canExport)

                Divider()

                Button("Clear") {
                    viewModel.clear()
                }
                .keyboardShortcut(.delete, modifiers: [.command])
                .disabled(!viewModel.hasResult && viewModel.sourceFileName == nil)
            }
        }
    }
}
