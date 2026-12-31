import Carbon
import Cocoa
import SwiftUI

enum SpaceControlPermission {
    static var requiresSystemControl: Bool {
        if #available(macOS 27.3, *) { return true }
        return false
    }

    // Per-app Accessibility can report trust even when macOS blocks the global
    // Mission Control keystroke. Recheck at switch time, including after a grant.
    static func isGranted(
        requiresSystemControl: Bool = requiresSystemControl,
        trusted: () -> Bool = { AXIsProcessTrusted() },
        canPostEvents: () -> Bool = { CGPreflightPostEventAccess() }
    ) -> Bool {
        trusted() && (!requiresSystemControl || canPostEvents())
    }

    static var instructions: String {
        if requiresSystemControl {
            return String(localized: "In Privacy & Security → System & App Protection Override, allow \(Constants.AppInfo.displayName) to control the entire Mac. App-specific access cannot switch desktops.")
        }
        return String(localized: "Allow \(Constants.AppInfo.displayName) in Privacy & Security → Accessibility.")
    }
}

@MainActor
class PermissionHandler: ObservableObject {
    @Published var hasAccessibilityPermission = false
    @Published var showingPermissionAlert = false
    @Published private(set) var lastError: String?
    @Published private(set) var switchError: SpaceSwitchError?
    static let shared = PermissionHandler()

    init() { checkAccessibilityPermission() }

    func checkAccessibilityPermission() { hasAccessibilityPermission = SpaceControlPermission.isGranted() }

    static func automationStatus(
        prompt: Bool,
        launch: @MainActor () async throws -> Void = { try await launchSystemEvents() },
        check: @MainActor (Bool) -> Int = { prompt in
            let target = NSAppleEventDescriptor(bundleIdentifier: "com.apple.systemevents")
            return Int(AEDeterminePermissionToAutomateTarget(target.aeDesc, typeWildCard, typeWildCard, prompt))
        }
    ) async throws -> Int {
        // Apple Events permission preflight requires a running target application.
        try await launch()
        try Task.checkCancellation()
        return check(prompt)
    }

    private static func launchSystemEvents() async throws {
        let identifier = "com.apple.systemevents"
        guard NSRunningApplication.runningApplications(withBundleIdentifier: identifier).isEmpty else { return }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: identifier) else {
            throw SpaceSwitchError.scriptFailed(code: -600, message: String(localized: "System Events could not be found."))
        }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        configuration.hides = true
        do {
            _ = try await NSWorkspace.shared.openApplication(at: url, configuration: configuration)
        } catch {
            let underlying = error as NSError
            throw SpaceSwitchError.scriptFailed(code: underlying.code, message: underlying.localizedDescription)
        }
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): kCFBooleanTrue] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    func openAccessibilitySettings() {
        if !SpaceControlPermission.isGranted() { requestAccessibilityPermission() }
        // The Accessibility pane on 27.3 only lists designated accessibility apps.
        openSettings(SpaceControlPermission.requiresSystemControl ? nil : "Privacy_Accessibility")
    }

    func openAutomationSettings() {
        Task {
            do {
                _ = try await Self.automationStatus(prompt: true)
                openSettings("Privacy_Automation")
            } catch { handleSpaceSwitchError(error) }
        }
    }

    private func openSettings(_ pane: String?) {
        let query = pane.map { "?\($0)" } ?? ""
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security\(query)") else { return }
        NSWorkspace.shared.open(url)
    }

    func handleSpaceSwitchError(_ error: Error) {
        let typed = error as? SpaceSwitchError ?? .scriptFailed(code: -1, message: error.localizedDescription)
        switchError = typed
        lastError = typed.localizedDescription
        showingPermissionAlert = true
        Logger.shared.logError("Space switch failed: \(typed)")
        checkAccessibilityPermission()
    }

    func clearError() {
        switchError = nil
        lastError = nil
        showingPermissionAlert = false
    }
}

struct AccessibilityPermissionModifier: ViewModifier {
    @ObservedObject private var handler = PermissionHandler.shared

    func body(content: Content) -> some View {
        content.alert("Space Switching Error", isPresented: $handler.showingPermissionAlert) {
            switch handler.switchError {
            case .accessibilityNotGranted:
                if SpaceControlPermission.requiresSystemControl {
                    Button("Open Privacy & Security", action: handler.openAccessibilitySettings)
                } else {
                    Button("Open Accessibility Settings", action: handler.openAccessibilitySettings)
                }
            case .automationNotGranted:
                Button("Allow Automation", action: handler.openAutomationSettings)
            case .transitionFailed, .invalidSpaceIndex:
                Button("Open Keyboard Settings") {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.keyboard?Shortcuts") {
                        NSWorkspace.shared.open(url)
                    }
                }
            default: EmptyView()
            }
            Button("OK", role: .cancel) {}
        } message: { Text(handler.lastError ?? "") }
    }
}

extension View {
    func withAccessibilityPermissionHandling() -> some View { modifier(AccessibilityPermissionModifier()) }
}
