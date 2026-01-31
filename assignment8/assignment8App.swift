import SwiftUI
import FirebaseCore

@main
struct assignment8App: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RecipeListView()
        }
    }
}
