import SwiftUI

struct ContentView: View {
    @State private var showCamera = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()

                    // Hero icon
                    ZStack {
                        Circle()
                            .fill(Color.accentColor.opacity(0.12))
                            .frame(width: 120, height: 120)
                        Image(systemName: "menucard.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(Color.accentColor)
                    }

                    Spacer().frame(height: 28)

                    Text("Graphic Menus")
                        .font(.largeTitle.bold())

                    Spacer().frame(height: 10)

                    Text("Point your camera at any restaurant menu\nto see photos of every dish.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    Spacer()

                    // Primary camera button
                    Button {
                        showCamera = true
                    } label: {
                        Label("Scan a Menu", systemImage: "camera.viewfinder")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 48)
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $showCamera) {
                CameraPlaceholderView()
            }
        }
    }
}

#Preview {
    ContentView()
}
