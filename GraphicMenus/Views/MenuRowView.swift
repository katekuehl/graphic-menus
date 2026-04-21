import SwiftUI

struct MenuRowView: View {
    let menu: Menu

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: menu.imageName)
                .font(.title2)
                .foregroundStyle(.accent)
                .frame(width: 40, height: 40)
                .background(.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(menu.name)
                    .font(.headline)
                Text(menu.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(menu.items.count) items")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
