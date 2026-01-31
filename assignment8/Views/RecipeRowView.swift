import SwiftUI

struct RecipeRowView: View {
    let recipe: Recipe

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.title)
                    .font(.headline)

                Text("\(recipe.cuisine) • ⏱ \(recipe.prepMinutes) min • \(recipe.difficulty)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(recipe.isFavorite ? .pink : .secondary)
                .accessibilityLabel(recipe.isFavorite ? "Favorite recipe" : "Not favorite")
        }
        .padding(.vertical, 6)
    }
}
