import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = KeyboardLockViewModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("KeyLocker")
                .font(.largeTitle)
                .fontWeight(.semibold)

            Text("Temporarily blocks keyboard input while you clean your keyboard.")
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            statusSection
            accessibilitySection
            actionButtons
        }
        .padding(24)
        .frame(width: 400)
    }

    private var statusSection: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(viewModel.status == .locked ? Color.orange : Color.green)
                .frame(width: 10, height: 10)

            Text(viewModel.status.rawValue)
                .font(.headline)
        }
    }

    private var accessibilitySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: viewModel.isAccessibilityGranted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundStyle(viewModel.isAccessibilityGranted ? .green : .orange)

                Text(viewModel.isAccessibilityGranted
                     ? "Accessibility permission granted"
                     : "Accessibility permission required")
                    .font(.subheadline)
            }

            if !viewModel.isAccessibilityGranted {
                Button("Open System Settings") {
                    viewModel.openAccessibilitySettings()
                }
                .buttonStyle(.link)
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button("Lock Keyboard") {
                viewModel.lockKeyboard()
            }
            .keyboardShortcut("l", modifiers: [.command, .shift])
            .disabled(viewModel.status == .locked)

            Button("Unlock Keyboard") {
                viewModel.unlockKeyboard()
            }
            .keyboardShortcut("u", modifiers: [.command, .shift])
            .disabled(viewModel.status == .unlocked)
        }
    }
}

#Preview {
    ContentView()
}
