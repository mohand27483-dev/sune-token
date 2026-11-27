import SwiftUI

@main
struct SuneApp: App {
    @StateObject private var store = AccountStore()
    var body: some Scene {
        WindowGroup { RootView().environmentObject(store).preferredColorScheme(.dark) }
    }
}
