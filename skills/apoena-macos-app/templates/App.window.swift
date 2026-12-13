import AppKit
import SwiftUI
import {{EXECUTABLE}}Core

@main
struct {{EXECUTABLE}}App: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        Window("{{NAME}}", id: "main") {
            ContentView()
        }
        .defaultSize(width: 640, height: 440)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("{{NAME}}").font(.system(.largeTitle, design: .rounded))
            Text(AppInfo.current).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        // A bare binary (swift run) is not a bundle; make it a regular app with a Dock icon.
        NSApp.setActivationPolicy(.regular)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
