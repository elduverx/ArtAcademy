import SwiftUI
import AVKit

// Puente para usar el controlador nativo de iOS que tiene el botón de pantalla completa perfecto
struct NativeVideoPlayer: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        let player = AVPlayer(url: url)
        controller.player = player
        controller.showsPlaybackControls = true
        controller.allowsVideoFrameAnalysis = true
        // Esto permite que el video entre en pantalla completa y rote automáticamente
        controller.videoGravity = .resizeAspect
        return controller
    }
    
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        // Actualizar si la URL cambia
    }
}

struct AdvancedVideoPlayer: View {
    let url: URL
    @State private var isBuffering = true

    var body: some View {
        ZStack {
            NativeVideoPlayer(url: url)
                .onAppear {
                    // Simulación de carga inicial
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        isBuffering = false
                    }
                }
            
            if isBuffering {
                ZStack {
                    Color.black
                    ProgressView().tint(.white)
                }
            }
        }
        .background(Color.black)
        // Proporción ideal para que se vea bien en el feed antes de ampliar
        .aspectRatio(16/9, contentMode: .fit)
    }
}
