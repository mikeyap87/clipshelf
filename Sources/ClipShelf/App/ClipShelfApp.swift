import AppKit
import SwiftUI

@main
struct ClipShelfApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = ClipShelfStore()

    var body: some Scene {
        WindowGroup("ClipShelf", id: "main") {
            ContentView()
                .environmentObject(store)
                .frame(minWidth: 980, minHeight: 640)
                .onAppear {
                    store.start()
                    NSApp.activate(ignoringOtherApps: true)
                }
        }
        .commands {
            CommandMenu("ClipShelf") {
                Button(store.settings.captureEnabled ? "Pause Capture" : "Resume Capture") {
                    store.toggleCapture()
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])

                Button(store.settings.expansionEnabled ? "Turn Off Text Replacement" : "Turn On Text Replacement") {
                    store.toggleExpansion()
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
            }
        }

        MenuBarExtra("ClipShelf", systemImage: "paperclip") {
            MenuBarView()
                .environmentObject(store)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Services are owned by the SwiftUI store and stop with process termination.
    }
}
