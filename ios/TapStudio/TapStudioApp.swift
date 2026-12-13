import SwiftUI

@main struct TapStudioApp: App {
    @StateObject var store = Store()
    var body: some Scene { WindowGroup { ContentView().environmentObject(store) } }
}
