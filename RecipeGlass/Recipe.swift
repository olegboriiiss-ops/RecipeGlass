import Foundation

struct Recipe: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let category: String
    let symbol: String
    let tintName: String
    let minutes: Int
    let servings: Int
    let ingredients: [String]
    let steps: [String]

    static let samples: [Recipe] = [
        Recipe(id: "pasta", title: "Паста с томатами", subtitle: "Сочная классика на каждый день", category: "Ужин", symbol: "fork.knife", tintName: "orange", minutes: 25, servings: 2,
               ingredients: ["200 г пасты", "250 г черри", "2 зубчика чеснока", "2 ст. л. оливкового масла", "Базилик, соль и перец"],
               steps: ["Отварите пасту в подсоленной воде до al dente.", "Разогрейте масло, добавьте чеснок и половинки черри.", "Тушите томаты 5–7 минут, приправьте.", "Смешайте соус с пастой и добавьте базилик."]),
        Recipe(id: "pancakes", title: "Панкейки", subtitle: "Пышный завтрак за 20 минут", category: "Завтрак", symbol: "sun.max.fill", tintName: "yellow", minutes: 20, servings: 3,
               ingredients: ["200 мл молока", "1 яйцо", "180 г муки", "2 ст. л. сахара", "1 ч. л. разрыхлителя"],
               steps: ["Смешайте молоко, яйцо и сахар.", "Добавьте муку с разрыхлителем и перемешайте.", "Выпекайте небольшие панкейки на сухой сковороде.", "Подавайте с ягодами или мёдом."]),
        Recipe(id: "salad", title: "Зелёный салат", subtitle: "Лёгкий, свежий и хрустящий", category: "Обед", symbol: "leaf.fill", tintName: "green", minutes: 15, servings: 2,
               ingredients: ["1 авокадо", "1 огурец", "100 г салатных листьев", "½ лимона", "2 ст. л. оливкового масла"],
               steps: ["Промойте и обсушите салатные листья.", "Нарежьте огурец и авокадо.", "Смешайте лимонный сок с оливковым маслом.", "Заправьте салат непосредственно перед подачей."]),
        Recipe(id: "soup", title: "Крем-суп из тыквы", subtitle: "Нежный согревающий суп", category: "Обед", symbol: "carrot.fill", tintName: "orange", minutes: 35, servings: 4,
               ingredients: ["500 г тыквы", "1 морковь", "1 луковица", "500 мл овощного бульона", "100 мл сливок"],
               steps: ["Нарежьте тыкву, морковь и лук.", "Обжарьте овощи 5 минут в кастрюле.", "Добавьте бульон и варите до мягкости.", "Пробейте блендером, влейте сливки и прогрейте."])
    ]
}
