import AppKit
import SwiftUI

@main
struct FocusRoomApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var store = FocusStore()

    var body: some Scene {
        WindowGroup("Focus Room", id: "main") {
            ContentView(store: store)
                .frame(minWidth: 1080, minHeight: 680)
                .preferredColorScheme(.dark)
        }
        .defaultSize(width: 1160, height: 720)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Start Focus") {
                    store.start()
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(!store.canStart)

                Button(store.isRunning ? "Pause Focus" : "Resume Focus") {
                    store.togglePause()
                }
                .keyboardShortcut(.space, modifiers: [.command])
                .disabled(store.sessionState == .idle || store.sessionState == .completed)

                Button("Finish Session") {
                    store.finish()
                }
                .keyboardShortcut(".", modifiers: [.command])
                .disabled(store.sessionState == .idle)
            }
        }

        Settings {
            SettingsView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}
