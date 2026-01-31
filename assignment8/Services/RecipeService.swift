import Foundation
import FirebaseDatabase

final class RecipeService {
    static let shared = RecipeService()
    private init() {}

    private let rootRef = Database.database().reference()
    private var recipesRef: DatabaseReference { rootRef.child("recipes") }

    private var handle: DatabaseHandle?

    // CREATE
    func addRecipe(_ recipe: Recipe, completion: ((Error?) -> Void)? = nil) {
        let newRef = recipesRef.childByAutoId()
        newRef.setValue(recipe.toDictionary()) { error, _ in
            completion?(error)
        }
    }

    // READ (real-time)
    func observeRecipes(onChange: @escaping (Result<[Recipe], Error>) -> Void) {
        
        // если уже слушаем — уберем предыдущий
        if let handle = handle {
            recipesRef.removeObserver(withHandle: handle)
        }

        handle = recipesRef.observe(.value, with: { snapshot in
            var items: [Recipe] = []

            for child in snapshot.children {
                guard
                    let snap = child as? DataSnapshot,
                    let dict = snap.value as? [String: Any],
                    let recipe = Recipe(id: snap.key, dict: dict)
                else { continue }

                items.append(recipe)
            }

            // сортировка: новые сверху
            items.sort { $0.createdAt > $1.createdAt }

            onChange(.success(items))
        }, withCancel: { error in
            onChange(.failure(error))
        })
        
        
    }

    func stopObserving() {
        if let handle = handle {
            recipesRef.removeObserver(withHandle: handle)
            self.handle = nil
        }
    }

    // UPDATE (toggle favorite)
    func toggleFavorite(recipeId: String, isFavorite: Bool, completion: ((Error?) -> Void)? = nil) {
        recipesRef.child(recipeId).updateChildValues(["isFavorite": isFavorite]) { error, _ in
            completion?(error)
        }
    }

    // UPDATE (full update)
    func updateRecipe(_ recipe: Recipe, completion: ((Error?) -> Void)? = nil) {
        recipesRef.child(recipe.id).updateChildValues(recipe.toDictionary()) { error, _ in
            completion?(error)
        }
    }

    // DELETE
    func deleteRecipe(recipeId: String, completion: ((Error?) -> Void)? = nil) {
        recipesRef.child(recipeId).removeValue { error, _ in
            completion?(error)
        }
    }
}
