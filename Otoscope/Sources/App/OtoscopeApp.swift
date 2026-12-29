import SwiftUI

@main
struct OtoscopeApp: App {
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            RootView(viewModel: dependencies.cameraViewModel, captures: dependencies.captures)
        }
    }
}
