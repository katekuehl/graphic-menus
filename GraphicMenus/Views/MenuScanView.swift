import SwiftUI

/// Full-screen camera → OCR → dish-image flow presented as a sheet.
struct MenuScanView: View {
    @StateObject private var camera = CameraModel()
    @StateObject private var scanVM = MenuScanViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                cameraLayer
                processingOverlay
            }
            .navigationDestination(isPresented: showingResults) {
                if let photo = camera.capturedImage {
                    DishResultsView(viewModel: scanVM, menuPhoto: photo) {
                        scanVM.reset()
                        camera.reset()
                    }
                }
            }
            .navigationTitle("Scan Menu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
            .task { await camera.setup() }
            .onChange(of: camera.capturedImage) { _, photo in
                guard let photo else { return }
                Task { await scanVM.scan(image: photo) }
            }
        }
    }

    // MARK: - Subviews

    @ViewBuilder
    private var cameraLayer: some View {
        Color.black.ignoresSafeArea()

        switch camera.authStatus {
        case .unauthorized:
            CameraPermissionDeniedView()
        case .unavailable:
            Text("Camera unavailable")
                .foregroundStyle(.white)
        case .ready:
            ZStack(alignment: .bottom) {
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()

                VStack(spacing: 12) {
                    Text("Point at a menu and tap to capture")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.4), in: Capsule())

                    CaptureButton { camera.capture() }
                }
                .padding(.bottom, 40)
            }
        }
    }

    @ViewBuilder
    private var processingOverlay: some View {
        switch scanVM.phase {
        case .readingMenu:
            processingBanner(text: "Reading menu text…", icon: "text.viewfinder")
        case .findingImages:
            processingBanner(text: "Finding dish photos…", icon: "magnifyingglass")
        default:
            EmptyView()
        }
    }

    private func processingBanner(text: String, icon: String) -> some View {
        VStack {
            Spacer()
            HStack(spacing: 12) {
                ProgressView()
                    .tint(.white)
                Label(text, systemImage: icon)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(.black.opacity(0.75), in: Capsule())
            .padding(.bottom, 60)
        }
        .ignoresSafeArea()
    }

    private var showingResults: Binding<Bool> {
        Binding(
            get: {
                switch scanVM.phase {
                case .findingImages, .done, .error: return camera.capturedImage != nil
                default: return false
                }
            },
            set: { if !$0 { scanVM.reset(); camera.reset() } }
        )
    }
}

// MARK: - Reusable subviews

struct CaptureButton: View {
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

struct CameraPermissionDeniedView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.fill").font(.system(size: 48)).foregroundStyle(.white)
            Text("Camera Access Required").font(.headline).foregroundStyle(.white)
            Text("Enable camera access in Settings to scan menus.")
                .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center).padding(.horizontal)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.bordered).tint(.white)
        }
    }
}
