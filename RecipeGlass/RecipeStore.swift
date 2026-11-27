import SwiftUI
import UserNotifications

@MainActor
final class RecipeStore: ObservableObject {
    @Published var favorites: Set<String> = []
    @Published var shoppingItems: [String] = []
    @Published var darkMode = false

    func toggleFavorite(_ recipe: Recipe) {
        if favorites.contains(recipe.id) { favorites.remove(recipe.id) }
        else { favorites.insert(recipe.id) }
    }

    func addIngredients(from recipe: Recipe) {
        for item in recipe.ingredients where !shoppingItems.contains(item) {
            shoppingItems.append(item)
        }
    }

    func scheduleReminder(in minutes: Int, recipe: Recipe) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        }
        let content = UNMutableNotificationContent()
        content.title = "Пора проверить блюдо"
        content.body = "Не забудьте про «\(recipe.title)»."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(max(60, minutes * 60)), repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        try? await center.add(request)
    }
}
