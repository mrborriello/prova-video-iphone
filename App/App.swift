import SwiftUI
import PhotosUI
import AVFoundation
import UniformTypeIdentifiers

/// Prova: la galleria consegna l'originale, si chiude subito e il video si prepara in sottofondo.
@main struct ProvaApp: App { var body: some Scene { WindowGroup { Schermata() } } }

struct Schermata: View {
  @State var aperta = false
  @State var serie = 0
  @State var stato = "FERMO"
  var body: some View {
    VStack(spacing: 24) {
      Button("Galleria") { stato = "GALLERIA"; aperta = true }
      Button("Serie fatta") { serie += 1 }
      Text("SERIE \(serie)")
      Text(stato).accessibilityIdentifier("stato")
    }
    .sheet(isPresented: $aperta) { Galleria(aperta: $aperta, stato: $stato) }
  }
}

struct Galleria: UIViewControllerRepresentable {
  @Binding var aperta: Bool
  @Binding var stato: String
  func makeCoordinator() -> Guida { Guida(self) }
  func updateUIViewController(_ v: PHPickerViewController, context: Context) {}
  func makeUIViewController(context: Context) -> PHPickerViewController {
    var c = PHPickerConfiguration()
    c.filter = .videos
    c.preferredAssetRepresentationMode = .current
    let p = PHPickerViewController(configuration: c)
    p.delegate = context.coordinator
    return p
  }
  final class Guida: NSObject, PHPickerViewControllerDelegate {
    let g: Galleria
    init(_ g: Galleria) { self.g = g }
    func dici(_ t: String) { DispatchQueue.main.async { self.g.stato = t } }
    func picker(_ p: PHPickerViewController, didFinishPicking r: [PHPickerResult]) {
      g.aperta = false
      guard let ip = r.first?.itemProvider else { return dici("ANNULLATO") }
      let t0 = Date()
      dici("PREPARO")
      ip.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { url, errore in
        guard let url else { return self.dici("ERRORE \(String(describing: errore))") }
        let dir = FileManager.default.temporaryDirectory
        let copia = dir.appendingPathComponent(UUID().uuidString + ".mov")
        let uscita = dir.appendingPathComponent(UUID().uuidString + ".mp4")
        do { try FileManager.default.copyItem(at: url, to: copia) } catch { return self.dici("ERRORE \(error)") }
        let consegnato = Date().timeIntervalSince(t0)
        let peso = (try? FileManager.default.attributesOfItem(atPath: copia.path)[.size] as? Int) ?? 0
        Task {
          do {
            let a = AVURLAsset(url: copia)
            let traccia = try await a.loadTracks(withMediaType: .video).first!
            let f = try await traccia.load(.formatDescriptions).first!
            let codec = CMFormatDescriptionGetMediaSubType(f) == kCMVideoCodecType_HEVC ? "HEVC" : "ALTRO"
            guard let e = AVAssetExportSession(asset: a, presetName: AVAssetExportPreset640x480) else { return self.dici("ERRORE export") }
            try await e.export(to: uscita, as: .mp4)
            let finale = (try? FileManager.default.attributesOfItem(atPath: uscita.path)[.size] as? Int) ?? 0
            let durata = try await AVURLAsset(url: uscita).load(.duration).seconds
            self.dici(String(format: "PRONTO originale=%@ %d byte in %.1fs, preparato=%d byte %.1fs in %.1fs", codec, peso, consegnato, finale, durata, Date().timeIntervalSince(t0)))
          } catch { self.dici("ERRORE \(error)") }
        }
      }
    }
  }
}
