import SwiftUI

struct DishCardView: View {
    let dish: Dish

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                Color(.secondarySystemBackground)

                if let url = dish.imageURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            placeholder
                        case .empty:
                            ProgressView()
                        @unknown default:
                            placeholder
                        }
                    }
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .clipped()

            Text(dish.name)
                .font(.caption.weight(.semibold))
                .lineLimit(2)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }

    private var placeholder: some View {
        Image(systemName: "fork.knife")
            .font(.title)
            .foregroundStyle(.tertiary)
    }
}
