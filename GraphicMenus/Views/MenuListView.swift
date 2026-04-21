import SwiftUI

struct MenuListView: View {
    @ObservedObject var viewModel: MenuViewModel
    @State private var showScan = false

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading menus…")
            } else {
                List(viewModel.menus) { menu in
                    NavigationLink(value: menu) {
                        MenuRowView(menu: menu)
                    }
                }
                .navigationDestination(for: Menu.self) { menu in
                    MenuDetailView(menu: menu)
                }
            }
        }
        .navigationTitle("Menus")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showScan = true
                } label: {
                    Label("Scan Menu", systemImage: "camera.viewfinder")
                }
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            MenuScanView()
        }
    }
}
