import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class ImportViewModel {
    private let importService: any CSVTrackImporting

    var isImportPickerPresented = false
    var isExportPickerPresented = false
    var isImporting = false
    var sourceFileName: String?
    var result: ConversionResult?
    var exportDocument: ExportTextDocument?
    var errorMessage: String?

    init(importService: any CSVTrackImporting = CSVTrackImportService()) {
        self.importService = importService
    }

    var records: [TrackURLRecord] {
        result?.previewRecords ?? []
    }

    var canExport: Bool {
        exportDocument != nil
    }

    var hasResult: Bool {
        result != nil
    }

    var totalRows: Int {
        result?.totalRows ?? 0
    }

    var validRows: Int {
        result?.validRows ?? 0
    }

    var duplicatesRemoved: Int {
        result?.duplicatesRemoved ?? 0
    }

    var invalidRows: Int {
        result?.invalidRows ?? 0
    }

    var headerSubtitle: String {
        if let sourceFileName {
            return "Loaded from \(sourceFileName). Export the deduplicated Spotify track URLs as a plain text file."
        }

        return "Choose a CSV from Finder, read the Track URI column, and save the generated Spotify links to a TXT file."
    }

    var diagnosticsText: String? {
        guard let result else {
            return nil
        }

        if result.urls.isEmpty, result.totalRows > 0 {
            return "No valid Spotify track URIs were found in the Track URI column."
        }

        if result.invalidRows > 0 {
            return "Skipped \(result.invalidRows) row(s) because Track URI was empty or malformed."
        }

        if result.duplicatesRemoved > 0 {
            return "Removed \(result.duplicatesRemoved) duplicate track URL(s) while preserving the first occurrence."
        }

        return "Import completed successfully."
    }

    var defaultExportFilename: String {
        guard let sourceFileName else {
            return "spotify-track-urls"
        }

        let baseName = URL(fileURLWithPath: sourceFileName).deletingPathExtension().lastPathComponent
        return "\(baseName)-spotify-urls"
    }

    func presentImportPicker() {
        isImportPickerPresented = true
    }

    func presentExportPanel() {
        guard canExport else {
            return
        }

        isExportPickerPresented = true
    }

    func clear() {
        sourceFileName = nil
        result = nil
        exportDocument = nil
        errorMessage = nil
    }

    func dismissError() {
        errorMessage = nil
    }

    func handleImportSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else {
                return
            }

            importCSV(from: url)
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }

    func handleExportCompletion(_ result: Result<URL, Error>) {
        if case .failure(let error) = result {
            errorMessage = error.localizedDescription
        }
    }

    private func importCSV(from url: URL) {
        isImporting = true
        errorMessage = nil

        Task {
            do {
                let importedResult = try await importService.importTracks(from: url)
                apply(importedResult, from: url)
            } catch {
                handle(error)
            }

            isImporting = false
        }
    }

    private func apply(_ importedResult: ConversionResult, from url: URL) {
        result = importedResult
        sourceFileName = url.lastPathComponent
        exportDocument = ExportTextDocument(text: importedResult.exportedText)
    }

    private func handle(_ error: Error) {
        exportDocument = nil
        result = nil
        errorMessage = error.localizedDescription
    }
}
