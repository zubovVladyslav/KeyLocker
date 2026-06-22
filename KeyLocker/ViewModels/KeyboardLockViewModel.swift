import AppKit
import Foundation

@MainActor
final class KeyboardLockViewModel: ObservableObject {
    @Published private(set) var status: KeyboardStatus = .unlocked
    @Published private(set) var isAccessibilityGranted = false
    @Published var isAccessibilityAlertPresented = false
    @Published var shouldHighlightAccessibility = false

    private let service = KeyboardLockService()
    private var accessibilityMonitoringTask: Task<Void, Never>?
    private var highlightTask: Task<Void, Never>?

    init() {
        refreshAccessibilityStatus()
        startAccessibilityMonitoring()
    }

    func lockKeyboard() {
        refreshAccessibilityStatus()

        guard isAccessibilityGranted else {
            service.requestAccessibilityPermission()
            isAccessibilityAlertPresented = true
            highlightAccessibilitySection()
            return
        }

        if service.lock() {
            status = .locked
        }
        refreshAccessibilityStatus()
    }

    func unlockKeyboard() {
        service.unlock()
        status = .unlocked
    }

    func openAccessibilitySettings() {
        let urlString = "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility"
        guard let url = URL(string: urlString) else { return }
        NSWorkspace.shared.open(url)
    }

    private func refreshAccessibilityStatus() {
        isAccessibilityGranted = service.isAccessibilityGranted()
    }

    private func highlightAccessibilitySection() {
        highlightTask?.cancel()
        shouldHighlightAccessibility = true
        highlightTask = Task {
            try? await Task.sleep(for: .seconds(2.5))
            guard !Task.isCancelled else { return }
            shouldHighlightAccessibility = false
        }
    }

    private func startAccessibilityMonitoring() {
        accessibilityMonitoringTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                await self?.refreshAccessibilityStatus()
            }
        }
    }
}
