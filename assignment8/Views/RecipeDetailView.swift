import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    let onToggleFav: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(recipe.title)
                        .font(.title2).bold()
                    Spacer()
                    Button {
                        onToggleFav()
                    } label: {
                        Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                            .font(.title3)
                    }
                    .tint(.pink)
                }

                Text("\(recipe.cuisine) • \(recipe.prepMinutes) min • \(recipe.difficulty)")
                    .foregroundStyle(.secondary)

                Divider()

                Text("Ingredients")
                    .font(.headline)

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(recipe.ingredients, id: \.self) { ing in
                        Text("• \(ing)")
                    }
                }

                Divider()

                Text("Steps")
                    .font(.headline)

                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { i, step in
                        Text("\(i + 1). \(step)")
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
