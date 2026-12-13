import AppKit
import SwiftUI
import {{EXECUTABLE}}Core

@main
struct {{EXECUTABLE}}App: App {
    var body: some Scene {
        MenuBarExtra("{{NAME}}", systemImage: "{{SF_SYMBOL}}") {
            Text(AppInfo.current)
            Divider()
            // LSUIElement apps have no app menu, so the About panel is only reachable from here.
            Button("About {{NAME}}") {
                NSApp.activate()
                NSApp.orderFrontStandardAboutPanel(nil)
            }
            Button("Quit {{NAME}}") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}
