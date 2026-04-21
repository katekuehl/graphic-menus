import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MenuViewModel()

    var body: some View {
        NavigationStack {
            MenuListView(viewModel: viewModel)
        }
    }
}

#Preview {
    ContentView()
}
