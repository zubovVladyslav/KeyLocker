import AppKit
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = KeyboardLockViewModel()

    private var isLocked: Bool {
        viewModel.status == .locked
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.bottom, 24)

            statusCard
                .padding(.bottom, 14)

            accessibilityCard
                .padding(.bottom, 20)

            actionButtons
        }
        .padding(.horizontal, 28)
        .padding(.top, 28)
        .padding(.bottom, 32)
        .frame(width: 420)
        .background(Color(nsColor: .windowBackgroundColor))
        .alert("Accessibility Access Required", isPresented: $viewModel.isAccessibilityAlertPresented) {
            Button("Open System Settings") {
                viewModel.openAccessibilitySettings()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("KeyLocker cannot block keyboard input without Accessibility permission.\n\nEnable KeyLocker in System Settings → Privacy & Security → Accessibility, then tap Lock Keyboard again.")
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            appIconView

            VStack(spacing: 6) {
                Text("KeyLocker")
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)

                Text("Block keyboard input while you clean your keys.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var appIconView: some View {
        Image(nsImage: appIconImage)
            .resizable()
            .interpolation(.high)
            .aspectRatio(contentMode: .fit)
            .frame(width: 72, height: 72)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
    }

    private var appIconImage: NSImage {
        NSApplication.shared.applicationIconImage
            ?? NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)
    }

    private var statusCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(isLocked ? Color.black : Color(white: 0.88))
                    .frame(width: 44, height: 44)

                Image(systemName: isLocked ? "lock.fill" : "lock.open.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isLocked ? .white : .black)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Status")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.6)

                Text(viewModel.status.rawValue)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
            }

            Spacer(minLength: 0)

            Circle()
                .fill(isLocked ? Color.black : Color(white: 0.75))
                .frame(width: 8, height: 8)
                .overlay {
                    if isLocked {
                        Circle()
                            .stroke(Color.black.opacity(0.2), lineWidth: 4)
                            .scaleEffect(1.8)
                    }
                }
        }
        .padding(16)
        .background(cardBackground)
    }

    private var accessibilityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: viewModel.isAccessibilityGranted ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(viewModel.isAccessibilityGranted ? .primary : .secondary)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Accessibility")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.6)

                    Text(viewModel.isAccessibilityGranted
                         ? "Permission granted"
                         : "Required before locking the keyboard")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                }

                Spacer(minLength: 0)
            }

            if !viewModel.isAccessibilityGranted {
                Text("Grant access in System Settings, then return here and tap Lock Keyboard.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    viewModel.openAccessibilitySettings()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "gear")
                        Text("Open System Settings")
                    }
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryActionButtonStyle())
            }
        }
        .padding(16)
        .background(cardBackground)
        .overlay {
            if !viewModel.isAccessibilityGranted {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        Color.primary.opacity(viewModel.shouldHighlightAccessibility ? 0.45 : 0.2),
                        lineWidth: viewModel.shouldHighlightAccessibility ? 2 : 1.5
                    )
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.shouldHighlightAccessibility)
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            Button {
                viewModel.lockKeyboard()
            } label: {
                Label("Lock Keyboard", systemImage: "lock.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryActionButtonStyle(isEnabled: !isLocked))
            .keyboardShortcut("l", modifiers: [.command, .shift])
            .disabled(isLocked)

            Button {
                viewModel.unlockKeyboard()
            } label: {
                Label("Unlock Keyboard", systemImage: "lock.open.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryActionButtonStyle())
            .keyboardShortcut("u", modifiers: [.command, .shift])
            .disabled(!isLocked)
        }
        .padding(16)
        .background(cardBackground)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color(nsColor: .controlBackgroundColor))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }
}

private struct PrimaryActionButtonStyle: ButtonStyle {
    var isEnabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isEnabled ? Color.black : Color(white: 0.65))
                    .opacity(configuration.isPressed ? 0.85 : 1)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

private struct SecondaryActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .foregroundStyle(.primary)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(configuration.isPressed ? 0.08 : 0.05))
                    .overlay {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                    }
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    ContentView()
}
