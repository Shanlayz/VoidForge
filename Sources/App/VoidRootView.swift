import SwiftUI

struct VoidRootView: View {
  var body: some View {
    TabView {
      DiscoverView()
        .tabItem {
          Label("Discover", systemImage: "square.grid.2x2")
        }
      YourWidgetsView()
        .tabItem {
          Label("Your Widgets", systemImage: "rectangle.on.rectangle")
        }
      SettingsView()
        .tabItem {
          Label("Settings", systemImage: "gearshape")
        }
    }
    .tint(Color(voidHex: 0xEC493F))
  }
}
