import SwiftUI
import AVFoundation
import Combine

struct CameraPlaceholderView: View {
    @StateObject private var camera = CameraSessionModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                switch camera.status {
                case .unauthorized:
                    permissionDeniedView
                case .unavailable:
                    Text("Camera unavailable")
                        .foregroundStyle(.white)
                case .ready:
                    cameraContent
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
            .task { await camera.setup() }
        }
    }

    private var cameraContent: some View {
        ZStack(alignment: .bottom) {
            CameraLivePreview(session: camera.session)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                if let photo = camera.capturedPhoto {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                }

                ShutterButton { camera.capture() }
            }
            .padding(.bottom, 44)
        }
    }

    private var permissionDeniedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.fill")
                .font(.system(size: 48))
                .foregroundStyle(.white)
            Text("Camera Access Required")
                .font(.headline)
                .foregroundStyle(.white)
            Text("Go to Settings → GraphicMenus → Camera to enable access.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.bordered)
            .tint(.white)
        }
    }
}

// MARK: - Shutter button

struct ShutterButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().strokeBorder(.white, lineWidth: 3).frame(width: 72, height: 72)
                Circle().fill(.white).frame(width: 60, height: 60)
            }
        }
    }
}

// MARK: - Live preview

struct CameraLivePreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {}

    final class PreviewUIView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}

// MARK: - Camera model

@MainActor
final class CameraSessionModel: NSObject, ObservableObject {
    enum Status { case ready, unauthorized, unavailable }

    @Published var status: Status = .ready
    @Published var capturedPhoto: UIImage?

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "camera.queue")

    func setup() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: await configure()
        case .notDetermined:
            if await AVCaptureDevice.requestAccess(for: .video) { await configure() }
            else { status = .unauthorized }
        default: status = .unauthorized
        }
    }

    func capture() {
        output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
    }

    private func configure() async {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else {
            status = .unavailable
            return
        }
        queue.async { [weak self] in
            guard let self else { return }
            session.beginConfiguration()
            if session.canAddInput(input) { session.addInput(input) }
            if session.canAddOutput(output) { session.addOutput(output) }
            session.commitConfiguration()
            session.startRunning()
        }
    }
}

extension CameraSessionModel: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput,
                                 didFinishProcessingPhoto photo: AVCapturePhoto,
                                 error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }
        Task { @MainActor in self.capturedPhoto = image }
    }
}
