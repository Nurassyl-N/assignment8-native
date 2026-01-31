import SwiftUI

struct RecipeListView: View {
    @StateObject private var vm = RecipeViewModel()
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading {
                    ProgressView("Loading recipes...")
                } else if let err = vm.errorText {
                    VStack(spacing: 12) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 32))
                        Text("Error")
                            .font(.headline)
                        Text(err)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Button("Retry") { vm.start() }
                            .buttonStyle(.borderedProminent)
                    }
                    .padding()
                } else {
                    if vm.filteredRecipes.isEmpty {
                        ContentUnavailableView(
                            "No recipes",
                            systemImage: "fork.knife",
                            description: Text(vm.searchText.isEmpty ? "Add your first recipe." : "Try another search.")
                        )
                    } else {
                        List {
                            Section("Recipes") {
                                ForEach(vm.filteredRecipes) { recipe in
                                    NavigationLink {
                                        RecipeDetailView(recipe: recipe, onToggleFav: {
                                            vm.toggleFavorite(recipe)
                                        })
                                    } label: {
                                        RecipeRowView(recipe: recipe)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            vm.delete(recipe)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                    .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                        Button {
                                            vm.toggleFavorite(recipe)
                                        } label: {
                                            if recipe.isFavorite {
                                                Label("Unfavorite", systemImage: "heart.slash")
                                            } else {
                                                Label("Favorite", systemImage: "heart")
                                            }
                                        }
                                        .tint(.pink)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Recipes")
            .toolbar {
                // Favorites toggle in toolbar (cleaner UI)
                ToolbarItem(placement: .topBarLeading) {
                    Toggle(isOn: $vm.favoritesOnly) {
                        Image(systemName: "heart.fill") // SF Symbol #1
                    }
                    .toggleStyle(.switch)
                    .accessibilityLabel("Favorites only")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill") // SF Symbol #2
                    }
                }
            }
            .searchable(text: $vm.searchText, prompt: "Search by title/cuisine/difficulty")
            .sheet(isPresented: $showAdd) {
                AddRecipeView { data in
                    vm.addRecipe(
                        title: data.title,
                        cuisine: data.cuisine,
                        prepMinutes: data.prepMinutes,
                        difficulty: data.difficulty,
                        ingredients: data.ingredients,
                        steps: data.steps
                    )
                    showAdd = false
                }
            }
            .onAppear { vm.start() }
            .onDisappear { vm.stop() }
        }
    }
}
