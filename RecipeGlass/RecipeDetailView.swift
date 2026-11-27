import SwiftUI

struct RecipeDetailView: View {
    @EnvironmentObject private var store: RecipeStore
    let recipe: Recipe
    @State private var completedSteps: Set<Int> = []
    @State private var reminderMinutes = 10

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ZStack {
                    RoundedRectangle(cornerRadius: 30).fill(Color.accentColor.opacity(0.12))
                    Image(systemName: recipe.symbol).font(.system(size: 76)).foregroundStyle(.primary)
                }.frame(height: 220)
                VStack(alignment: .leading, spacing: 8) {
                    Text(recipe.category.uppercased()).font(.caption.weight(.bold)).foregroundStyle(.secondary)
                    Text(recipe.title).font(.largeTitle.bold())
                    Text(recipe.subtitle).foregroundStyle(.secondary)
                    HStack(spacing: 18) {
                        Label("\(recipe.minutes) мин", systemImage: "clock")
                        Label("\(recipe.servings) порц.", systemImage: "person.2")
                    }.font(.subheadline).foregroundStyle(.secondary).padding(.top, 5)
                }
                HStack(spacing: 12) {
                    Button { store.toggleFavorite(recipe) } label: {
                        Label(store.favorites.contains(recipe.id) ? "В избранном" : "В избранное",
                              systemImage: store.favorites.contains(recipe.id) ? "heart.fill" : "heart")
                            .frame(maxWidth: .infinity)
                    }.buttonStyle(.bordered)
                    Button { store.addIngredients(from: recipe) } label: {
                        Label("В покупки", systemImage: "basket").frame(maxWidth: .infinity)
                    }.buttonStyle(.borderedProminent)
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("Ингредиенты").font(.title2.bold())
                    ForEach(recipe.ingredients, id: \.self) { item in
                        Label(item, systemImage: "circle").font(.body)
                    }
                }
                VStack(alignment: .leading, spacing: 14) {
                    Text("Приготовление").font(.title2.bold())
                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                        Button {
                            if completedSteps.contains(index) { completedSteps.remove(index) }
                            else { completedSteps.insert(index) }
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: completedSteps.contains(index) ? "checkmark.circle.fill" : "circle")
                                    .font(.title3).foregroundStyle(completedSteps.contains(index) ? .green : .secondary)
                                Text(step).multilineTextAlignment(.leading)
                                    .foregroundStyle(completedSteps.contains(index) ? .secondary : .primary)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }.buttonStyle(.plain)
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("Напоминание").font(.title2.bold())
                    Stepper("Через \(reminderMinutes) минут", value: $reminderMinutes, in: 1...180)
                    Button {
                        Task { await store.scheduleReminder(in: reminderMinutes, recipe: recipe) }
                    } label: { Label("Напомнить", systemImage: "bell.badge").frame(maxWidth: .infinity) }
                        .buttonStyle(.borderedProminent)
                }
            }.padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }
}
