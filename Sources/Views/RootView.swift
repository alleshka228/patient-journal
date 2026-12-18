import SwiftUI

struct RootView: View {
    @StateObject private var store = PatientStore()
    @State private var tab: Int = LaunchOptions.tab

    var body: some View {
        TabView(selection: $tab) {
            CalendarScreen(store: store)
                .tabItem {
                    Label("Календарь", systemImage: "calendar")
                }
                .tag(0)

            PatientsScreen(store: store)
                .tabItem {
                    Label("Пациенты", systemImage: "person.2.fill")
                }
                .tag(1)
        }
        .tint(Theme.accent)
    }
}
