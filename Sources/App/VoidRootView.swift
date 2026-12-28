import SwiftUI

struct VoidRootView: View {
  @State private var selectedTab = 0
  @State private var selectedKind = VoidWidgetKind.dotClock

  var body: some View {
    TabView(selection: $selectedTab) {
      DiscoverView()
        .tabItem {
          Label("Discover", systemImage: "square.grid.2x2")
        }
        .tag(0)
      YourWidgetsView(selected: $selectedKind)
        .tabItem {
          Label("Your Widgets", systemImage: "rectangle.on.rectangle")
        }
        .tag(1)
      SettingsView()
        .tabItem {
          Label("Settings", systemImage: "gearshape")
        }
        .tag(2)
    }
    .tint(Color(voidHex: 0xEC493F))
    .onOpenURL { url in
      guard let kind = VoidWidgetKind(deepLink: url) else { return }
      selectedKind = kind
      selectedTab = 1
    }
  }
}
