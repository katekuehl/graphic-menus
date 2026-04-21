import SwiftUI

struct DishResultsView: View {
    @ObservedObject var viewModel: MenuScanViewModel
    let menuPhoto: UIImage
    let onScanAgain: () -> Void

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                menuThumbnail
                statusBanner
                dishGrid
            }
            .padding()
        }
        .navigationTitle("Dishes Found")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Scan Again", action: onScanAgain)
            }
        }
    }

    // MARK: - Subviews

    private var menuThumbnail: some View {
        HStack(spacing: 12) {
            Image(uiImage: menuPhoto)
                .resizable()
                .scaledToFill()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text("\(viewModel.dishes.count) items detected")
                    .font(.headline)
                Text(statusLabel)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if viewModel.phase == .findingImages {
                ProgressView()
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var statusBanner: some View {
        Group {
            switch viewModel.phase {
            case .readingMenu:
                Label("Reading menu text…", systemImage: "text.viewfinder")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            case .findingImages:
                Label("Finding dish photos…", systemImage: "magnifyingglass")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            case .error(let msg):
                Label(msg, systemImage: "exclamationmark.triangle")
                    .font(.subheadline)
                    .foregroundStyle(.red)
            default:
                EmptyView()
            }
        }
    }

    private var dishGrid: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(viewModel.dishes) { dish in
                DishCardView(dish: dish)
            }
        }
    }

    private var statusLabel: String {
        switch viewModel.phase {
        case .readingMenu: return "Reading menu…"
        case .findingImages: return "Loading photos…"
        case .done: return "All photos loaded"
        case .error: return "Something went wrong"
        case .idle: return ""
        }
    }
}
