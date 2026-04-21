import SwiftUI
import AVFoundation

/// Standalone camera sheet — used for general photo capture outside the menu-scan flow.
struct CameraView: View {
    @StateObject private var camera = CameraModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                switch camera.authStatus {
                case .unauthorized:
                    CameraPermissionDeniedView()
                case .unavailable:
                    Text("Camera unavailable").foregroundStyle(.white)
                case .ready:
                    ZStack(alignment: .bottom) {
                        CameraPreview(session: camera.session)
                            .ignoresSafeArea()

                        HStack {
                            if let photo = camera.capturedImage {
                                Image(uiImage: photo)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 64, height: 64)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            Spacer()
                            CaptureButton { camera.capture() }
                            Spacer()
                            Color.clear.frame(width: 64)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Camera")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }.foregroundStyle(.white)
                }
            }
            .task { await camera.setup() }
        }
    }
}
