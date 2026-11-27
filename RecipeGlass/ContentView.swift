import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: RecipeStore
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            HomeView().tabItem { Label("Рецепты", systemImage: "book.closed") }.tag(0)
            FavoritesView().tabItem { Label("Избранное", systemImage: "heart") }.tag(1)
            ShoppingView().tabItem { Label("Покупки", systemImage: "basket") }.tag(2)
            SettingsView().tabItem { Label("Настройки", systemImage: "slider.horizontal.3") }.tag(3)
        }
        .tint(.primary)
    }
}

struct HomeView: View {
    @State private var search = ""
    private let categories = ["Все", "Завтрак", "Обед", "Ужин"]
    @State private var category = "Все"
    private var recipes: [Recipe] {
        Recipe.samples.filter {
            (category == "Все" || $0.category == category) &&
            (search.isEmpty || $0.title.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Вкус начинается дома").font(.largeTitle.bold())
                        Text("Идеи для твоего следующего блюда").foregroundStyle(.secondary)
                    }
                    .padding(.top, 12)

                    HStack {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField("Найти рецепт", text: $search)
                    }
                    .padding(14)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 9) {
                            ForEach(categories, id: \.self) { item in
                                Button(item) { category = item }
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 16).padding(.vertical, 10)
                                    .background(category == item ? Color.primary.opacity(0.12) : Color.secondary.opacity(0.08), in: Capsule())
                                    .foregroundStyle(.primary)
                            }
                        }
                    }

                    HStack {
                        Text("Подобрали для тебя").font(.title2.bold())
                        Spacer()
                        Text("\(recipes.count) рецепта").font(.caption).foregroundStyle(.secondary)
                    }
                    LazyVStack(spacing: 14) {
                        ForEach(recipes) { recipe in
                            NavigationLink(value: recipe) {
                                RecipeCard(recipe: recipe)
                            }.buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 30)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct RecipeCard: View {
    let recipe: Recipe
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 20).fill(Color.accentColor.opacity(0.13))
                Image(systemName: recipe.symbol).font(.system(size: 34)).foregroundStyle(.primary)
            }.frame(width: 92, height: 92)
            VStack(alignment: .leading, spacing: 7) {
                Text(recipe.category.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                Text(recipe.title).font(.headline).foregroundStyle(.primary)
                Text(recipe.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                Label("\(recipe.minutes) мин · \(recipe.servings) порц.", systemImage: "clock")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 24))
        .modifier(GlassCard())
    }
}

struct FavoritesView: View {
    @EnvironmentObject private var store: RecipeStore
    private var recipes: [Recipe] { Recipe.samples.filter { store.favorites.contains($0.id) } }
    var body: some View {
        NavigationStack {
            Group {
                if recipes.isEmpty {
                    ContentUnavailableView("Пока пусто", systemImage: "heart", description: Text("Сохраняй понравившиеся рецепты, и они появятся здесь."))
                } else {
                    List(recipes) { recipe in
                        NavigationLink(recipe.title, value: recipe)
                    }
                    .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
                }
            }
            .navigationTitle("Избранное")
        }
    }
}

struct ShoppingView: View {
    @EnvironmentObject private var store: RecipeStore
    @State private var newItem = ""
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    TextField("Добавить продукт", text: $newItem)
                        .textFieldStyle(.roundedBorder)
                    Button { addItem() } label: { Image(systemName: "plus.circle.fill").font(.title2) }
                        .disabled(newItem.trimmingCharacters(in: .whitespaces).isEmpty)
                }.padding()
                if store.shoppingItems.isEmpty {
                    ContentUnavailableView("Список пуст", systemImage: "basket", description: Text("Добавь ингредиенты из любого рецепта."))
                } else {
                    List {
                        ForEach(store.shoppingItems, id: \.self) { item in
                            Text(item)
                        }.onDelete { store.shoppingItems.remove(atOffsets: $0) }
                    }
                }
            }.navigationTitle("Покупки")
        }
    }
    private func addItem() {
        let value = newItem.trimmingCharacters(in: .whitespaces)
        if !value.isEmpty && !store.shoppingItems.contains(value) { store.shoppingItems.append(value) }
        newItem = ""
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: RecipeStore
    var body: some View {
        NavigationStack {
            Form {
                Section("Внешний вид") {
                    Toggle("Тёмная тема", isOn: $store.darkMode)
                }
                Section("О приложении") {
                    LabeledContent("Название", value: "RecipeGlass")
                    LabeledContent("Версия", value: "1.0")
                }
            }.navigationTitle("Настройки")
        }
    }
}

struct GlassCard: ViewModifier {
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
        } else {
            content.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        }
        #else
        content.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        #endif
    }
}
