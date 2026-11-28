import SwiftUI
import UserNotifications

@main
struct VKWebApp: App {
    var body: some Scene {
        WindowGroup {
            WebContainer().ignoresSafeArea().background(Color.black)
        }
    }
}
