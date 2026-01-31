import SwiftUI

struct AddRecipeData {
    let title: String
    let cuisine: String
    let prepMinutes: Int
    let difficulty: String
    let ingredients: [String]
    let steps: [String]
}

struct AddRecipeView: View {
    let onSave: (AddRecipeData) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var cuisine = ""
    @State private var prepMinutesText = ""
    @State private var difficulty = "Easy"

    @State private var ingredientText = ""
    @State private var ingredients: [String] = []

    @State private var stepText = ""
    @State private var steps: [String] = []

    private let difficulties = ["Easy", "Medium", "Hard"]

    private var prepMinutes: Int {
        Int(prepMinutesText) ?? 0
    }

    private var isValid: Bool {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let c = cuisine.trimmingCharacters(in: .whitespacesAndNewlines)

        return !t.isEmpty &&
               !c.isEmpty &&
               prepMinutes > 0 &&
               ingredients.count >= 2 &&
               steps.count >= 2
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Main") {
                    TextField("Title", text: $title)
                    TextField("Cuisine", text: $cuisine)
                    TextField("Prep minutes", text: $prepMinutesText)
                        .keyboardType(.numberPad)

                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(difficulties, id: \.self) { d in
                            Text(d).tag(d)
                        }
                    }
                }

                Section("Ingredients (min 2)") {
                    HStack {
                        TextField("Add ingredient", text: $ingredientText)
                        Button {
                            let v = ingredientText.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !v.isEmpty else { return }
                            ingredients.append(v)
                            ingredientText = ""
                        } label: {
                            Image(systemName: "plus.circle")
                        }
                    }

                    ForEach(ingredients, id: \.self) { ing in
                        Text(ing)
                    }
                    .onDelete { idx in
                        ingredients.remove(atOffsets: idx)
                    }
                }

                Section("Steps (min 2)") {
                    HStack {
                        TextField("Add step", text: $stepText)
                        Button {
                            let v = stepText.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !v.isEmpty else { return }
                            steps.append(v)
                            stepText = ""
                        } label: {
                            Image(systemName: "plus.circle")
                        }
                    }

                    ForEach(Array(steps.enumerated()), id: \.offset) { i, s in
                        Text("\(i + 1). \(s)")
                    }
                    .onDelete { idx in
                        steps.remove(atOffsets: idx)
                    }
                }
            }
            .navigationTitle("Add Recipe")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let data = AddRecipeData(
                            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                            cuisine: cuisine.trimmingCharacters(in: .whitespacesAndNewlines),
                            prepMinutes: prepMinutes,
                            difficulty: difficulty,
                            ingredients: ingredients,
                            steps: steps
                        )
                        onSave(data)
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}
