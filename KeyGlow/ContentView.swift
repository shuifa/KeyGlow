import SwiftUI

struct ContentView: View {
    var body: some View {
        SettingsView(
            settings: .shared,
            monitor: .shared,
            permissions: .shared
        )
    }
}

#Preview {
    ContentView()
}
