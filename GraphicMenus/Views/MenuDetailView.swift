import SwiftUI

struct MenuDetailView: View {
    let menu: Menu

    var body: some View {
        List(menu.items) { item in
            MenuItemRowView(item: item)
        }
        .navigationTitle(menu.name)
        .navigationBarTitleDisplayMode(.large)
    }
}

struct MenuItemRowView: View {
    let item: MenuItem

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: item.imageName)
                .font(.title3)
                .foregroundStyle(.accent)
                .frame(width: 36, height: 36)
                .background(.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.headline)
                Text(item.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Text(item.formattedPrice)
                .font(.subheadline.bold())
                .foregroundStyle(item.isAvailable ? .primary : .secondary)
        }
        .padding(.vertical, 4)
        .opacity(item.isAvailable ? 1 : 0.5)
    }
}
