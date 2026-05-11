import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Bindable var viewModel: ImportViewModel

    var body: some View {
        VStack(spacing: 20) {
            actionBar
            summarySection
            contentSection
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: [
                    Color(nsColor: .windowBackgroundColor),
                    Color(nsColor: .underPageBackgroundColor)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Open CSV") {
                    viewModel.presentImportPicker()
                }

                Button("Export TXT") {
                    viewModel.presentExportPanel()
                }
                .disabled(!viewModel.canExport)

                Button("Clear") {
                    viewModel.clear()
                }
                .disabled(!viewModel.hasResult && viewModel.sourceFileName == nil)
            }
        }
        .fileImporter(
            isPresented: $viewModel.isImportPickerPresented,
            allowedContentTypes: [.commaSeparatedText, .delimitedText, .text],
            allowsMultipleSelection: false
        ) { result in
            viewModel.handleImportSelection(result)
        }
        .fileDialogCustomizationID("csv-import")
        .fileExporter(
            isPresented: $viewModel.isExportPickerPresented,
            document: viewModel.exportDocument,
            contentType: .plainText,
            defaultFilename: viewModel.defaultExportFilename
        ) { result in
            viewModel.handleExportCompletion(result)
        }
        .fileDialogCustomizationID("txt-export")
        .alert(
            "Import Error",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.dismissError()
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .overlay {
            if viewModel.isImporting {
                ProgressView("Importing CSV...")
                    .controlSize(.large)
                    .padding(28)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }

    private var actionBar: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("CSV to Spotify URL Converter")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))

                Text(viewModel.headerSubtitle)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            HStack(spacing: 12) {
                Button("Open CSV") {
                    viewModel.presentImportPicker()
                }
                .buttonStyle(.borderedProminent)

                Button("Export TXT") {
                    viewModel.presentExportPanel()
                }
                .buttonStyle(.bordered)
                .disabled(!viewModel.canExport)

                Button("Clear") {
                    viewModel.clear()
                }
                .buttonStyle(.borderless)
                .disabled(!viewModel.hasResult && viewModel.sourceFileName == nil)
            }
        }
    }

    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                StatCard(title: "Rows Read", value: "\(viewModel.totalRows)")
                StatCard(title: "URLs Ready", value: "\(viewModel.validRows)")
                StatCard(title: "Duplicates Removed", value: "\(viewModel.duplicatesRemoved)")
                StatCard(title: "Invalid Skipped", value: "\(viewModel.invalidRows)")
            }

            if let sourceFileName = viewModel.sourceFileName {
                Label(sourceFileName, systemImage: "doc.text")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if let diagnosticsText = viewModel.diagnosticsText {
                Text(diagnosticsText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var contentSection: some View {
        if viewModel.records.isEmpty {
            ContentUnavailableView {
                Label("No URLs Yet", systemImage: "music.note.list")
            } description: {
                Text("Open a Spotify export CSV and the app will extract URLs from the Track URI column.")
            } actions: {
                Button("Choose CSV") {
                    viewModel.presentImportPicker()
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        } else {
            Table(viewModel.records) {
                TableColumn("#") { record in
                    Text("\(record.position)")
                        .foregroundStyle(.secondary)
                }
                .width(64)

                TableColumn("Spotify URL", value: \.url)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }
}

private struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 24, weight: .semibold, design: .rounded))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
