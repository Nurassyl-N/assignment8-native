import Foundation
import Combine

@MainActor
final class RecipeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading: Bool = false
    @Published var errorText: String? = nil

    // UI input
    @Published var searchText: String = ""
    @Published var favoritesOnly: Bool = false

    // Debounced value (read-only from outside)
    @Published private(set) var debouncedSearchText: String = ""

    private let service = RecipeService.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        // Debounce search input so filtering doesn't run on every keystroke
        $searchText
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .removeDuplicates()
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] value in
                self?.debouncedSearchText = value
            }
            .store(in: &cancellables)
    }

    func start() {
        isLoading = true
        errorText = nil

        service.observeRecipes { [weak self] result in
            guard let self else { return }

            self.isLoading = false
            switch result {
            case .success(let items):
                self.recipes = items
                self.errorText = nil
            case .failure(let err):
                self.errorText = err.localizedDescription
            }
        }
    }

    func stop() {
        service.stopObserving()
    }

    func addRecipe(
        title: String,
        cuisine: String,
        prepMinutes: Int,
        difficulty: String,
        ingredients: [String],
        steps: [String]
    ) {
        let recipe = Recipe(
            id: UUID().uuidString, // Firebase даст autoId, но это ок
            title: title,
            cuisine: cuisine,
            prepMinutes: prepMinutes,
            difficulty: difficulty,
            ingredients: ingredients,
            steps: steps,
            isFavorite: false,
            createdAt: Date().timeIntervalSince1970
        )

        service.addRecipe(recipe) { [weak self] error in
            if let error {
                self?.errorText = error.localizedDescription
            }
        }
    }

    func delete(_ recipe: Recipe) {
        service.deleteRecipe(recipeId: recipe.id) { [weak self] error in
            if let error {
                self?.errorText = error.localizedDescription
            }
        }
    }

    func toggleFavorite(_ recipe: Recipe) {
        service.toggleFavorite(recipeId: recipe.id, isFavorite: !recipe.isFavorite) { [weak self] error in
            if let error {
                self?.errorText = error.localizedDescription
            }
        }
    }

    var filteredRecipes: [Recipe] {
        var list = recipes

        if favoritesOnly {
            list = list.filter { $0.isFavorite }
        }

        let q = debouncedSearchText.lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.title.lowercased().contains(q) ||
                $0.cuisine.lowercased().contains(q) ||
                $0.difficulty.lowercased().contains(q)
            }
        }

        return list
    }
}
