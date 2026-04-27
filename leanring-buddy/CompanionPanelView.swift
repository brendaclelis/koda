//
//  CompanionPanelView.swift
//  leanring-buddy
//
//  The SwiftUI content hosted inside the menu bar panel. Shows the companion
//  voice status, push-to-talk shortcut, and quick settings. Designed to feel
//  like Loom's recording panel — dark, rounded, minimal, and special.
//

import AVFoundation
import SwiftUI

struct CompanionPanelView: View {
    @ObservedObject var companionManager: CompanionManager
    @State private var textInput: String = ""
    @FocusState private var isTextInputFocused: Bool
    @FocusState private var isStartButtonFocused: Bool
    @FocusState private var isSendButtonFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            panelHeader
            Divider()
                .background(DS.Colors.borderSubtle)
                .padding(.horizontal, DS.Spacing.lg)

            permissionsCopySection
                .padding(.top, DS.Spacing.lg)
                .padding(.horizontal, DS.Spacing.lg)

            if companionManager.hasCompletedOnboarding && companionManager.allPermissionsGranted {
                Spacer().frame(height: DS.Spacing.md)
                VStack(spacing: DS.Spacing.xs) {
                    modelPickerRow
                    textToSpeechProviderRow
                    speechToTextProviderRow
                }
                .padding(.horizontal, DS.Spacing.lg)
            }

            if !companionManager.allPermissionsGranted {
                Spacer().frame(height: DS.Spacing.lg)
                settingsSection.padding(.horizontal, DS.Spacing.lg)
            }

            if !companionManager.hasCompletedOnboarding && companionManager.allPermissionsGranted {
                Spacer().frame(height: DS.Spacing.lg)
                startButton.padding(.horizontal, DS.Spacing.lg)
            }

            Spacer().frame(height: DS.Spacing.md)
            textInputSection
                .padding(.horizontal, DS.Spacing.lg)

            Divider()
                .background(DS.Colors.borderSubtle)
                .padding(.horizontal, DS.Spacing.lg)
                .padding(.top, DS.Spacing.md)
                .padding(.bottom, DS.Spacing.sm)

            APIConfigView()
                .padding(.horizontal, DS.Spacing.lg)

            Spacer().frame(height: DS.Spacing.md)

            Divider()
                .background(DS.Colors.borderSubtle)
                .padding(.horizontal, DS.Spacing.lg)

            footerSection
                .padding(.horizontal, DS.Spacing.lg)
                .padding(.vertical, DS.Spacing.md)
        }
        .frame(width: 340)
        .background(panelBackground)
    }

    // MARK: - Header

    private var panelHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("KODA")
                    .font(.system(size: 22, weight: .black))
                    .tracking(7)
                    .foregroundColor(DS.Colors.textPrimary)

                HStack(spacing: 5) {
                    Circle()
                        .fill(statusDotColor)
                        .frame(width: 5, height: 5)
                        .shadow(color: statusDotColor.opacity(0.8), radius: 3)
                    Text(statusText.lowercased())
                        .font(.system(size: 9, weight: .medium))
                        .tracking(1.5)
                        .foregroundColor(DS.Colors.textTertiary)
                }
            }

            Spacer()

            Button(action: {
                NotificationCenter.default.post(name: .kodaDismissPanel, object: nil)
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(Color.white.opacity(0.04)))
            }
            .buttonStyle(.plain)
            .pointerCursor()
            .accessibilityLabel("Close panel")
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    // MARK: - Permissions Copy

    @ViewBuilder
    private var permissionsCopySection: some View {
        if companionManager.hasCompletedOnboarding && companionManager.allPermissionsGranted {
            Text("Hold ⌃⌥ to talk.")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DS.Colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if companionManager.allPermissionsGranted {
            Text("All set. Activate KODA.")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(DS.Colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if companionManager.hasCompletedOnboarding {
            // Permissions were revoked after onboarding — tell user to re-grant
            VStack(alignment: .leading, spacing: 6) {
                Text("Permissions needed")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(DS.Colors.textSecondary)

                Text("Some permissions were revoked. Grant all four below to keep using Koda.")
                    .font(.system(size: 11))
                    .foregroundColor(DS.Colors.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("Grant access to activate")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(0.3)
                    .foregroundColor(DS.Colors.textSecondary)

                Text("Hold ⌃⌥ to talk — KODA reads your screen and responds.")
                    .font(.system(size: 11))
                    .foregroundColor(DS.Colors.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 4) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 9))
                        .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                    Text("Screenshots only on hotkey. Nothing in background.")
                        .font(.system(size: 10))
                        .foregroundColor(DS.Colors.textTertiary.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Start Button

    private var startButton: some View {
        Button(action: {
            companionManager.triggerOnboarding()
        }) {
            Text("Activate")
                .font(.system(size: 13, weight: .semibold))
                .tracking(1)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: DS.CornerRadius.large, style: .continuous)
                        .fill(DS.Colors.kodaAmber)
                        .shadow(color: DS.Colors.kodaAmber.opacity(0.35), radius: 10, x: 0, y: 4)
                )
        }
        .buttonStyle(.plain)
        .pointerCursor()
        .focused($isStartButtonFocused)
        .accessibilityLabel("Activate KODA")
        .overlay(
            RoundedRectangle(cornerRadius: DS.CornerRadius.large, style: .continuous)
                .stroke(DS.Colors.kodaAmber, lineWidth: 2)
                .opacity(isStartButtonFocused ? 1 : 0)
                .padding(-3)
        )
    }

    // MARK: - Text Input

    private var textInputSection: some View {
        HStack(spacing: DS.Spacing.sm) {
            TextField("Ask anything...", text: $textInput)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .foregroundColor(DS.Colors.textPrimary)
                .focused($isTextInputFocused)
                .onSubmit { submitTextInput() }
                .overlay(IBeamCursorView())

            Button(action: submitTextInput) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(textInput.isEmpty ? DS.Colors.textTertiary : .white)
                    .frame(width: 24, height: 24)
                    .background(
                        Circle().fill(textInput.isEmpty ? DS.Colors.surface3 : DS.Colors.kodaAmber)
                    )
            }
            .buttonStyle(.plain)
            .pointerCursor()
            .disabled(textInput.isEmpty)
            .focused($isSendButtonFocused)
            .accessibilityLabel("Send message")
            .overlay(
                Circle()
                    .stroke(DS.Colors.kodaAmber, lineWidth: 2)
                    .opacity(isSendButtonFocused ? 1 : 0)
                    .padding(-2)
            )
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: DS.CornerRadius.medium, style: .continuous)
                .fill(DS.Colors.surface1)
                .overlay(
                    RoundedRectangle(cornerRadius: DS.CornerRadius.medium, style: .continuous)
                        .stroke(isTextInputFocused ? DS.Colors.kodaAmber.opacity(0.5) : DS.Colors.borderSubtle, lineWidth: 0.8)
                )
        )
    }

    private func submitTextInput() {
        let text = textInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        textInput = ""
        isTextInputFocused = false
        companionManager.processTextInput(text)
    }

    // MARK: - Permissions

    private var settingsSection: some View {
        VStack(spacing: 0) {
            Text("permissions")
                .font(.system(size: 9, weight: .medium))
                .tracking(2)
                .foregroundColor(DS.Colors.textTertiary.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 8)

            microphonePermissionRow

            accessibilityPermissionRow

            screenRecordingPermissionRow

            if companionManager.hasScreenRecordingPermission {
                screenContentPermissionRow
            }

        }
    }

    private var accessibilityPermissionRow: some View {
        let isGranted = companionManager.hasAccessibilityPermission
        return HStack {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "hand.raised")
                    .font(.system(size: 11))
                    .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                    .frame(width: 14)

                Text("Accessibility")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DS.Colors.textSecondary)
            }

            Spacer()

            if isGranted {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(DS.Colors.success)
            } else {
                HStack(spacing: 10) {
                    Button(action: {
                        WindowPositionManager.requestAccessibilityPermission()
                    }) {
                        Text("Grant")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(DS.Colors.kodaAmber)
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                    .accessibilityLabel("Grant accessibility access")

                    Button(action: {
                        WindowPositionManager.revealAppInFinder()
                        WindowPositionManager.openAccessibilitySettings()
                    }) {
                        Text("Find")
                            .font(.system(size: 11))
                            .foregroundColor(DS.Colors.textTertiary)
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                    .accessibilityLabel("Find app in Finder for accessibility")
                }
            }
        }
        .padding(.vertical, 7)
    }

    private var screenRecordingPermissionRow: some View {
        let isGranted = companionManager.hasScreenRecordingPermission
        return HStack(alignment: .center) {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "rectangle.dashed.badge.record")
                    .font(.system(size: 11))
                    .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                    .frame(width: 14)

                VStack(alignment: .leading, spacing: 1) {
                    Text("Screen Recording")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DS.Colors.textSecondary)
                    if !isGranted {
                        Text("Quit and reopen after granting")
                            .font(.system(size: 10))
                            .foregroundColor(DS.Colors.textTertiary.opacity(0.7))
                    }
                }
            }

            Spacer()

            if isGranted {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(DS.Colors.success)
            } else {
                Button(action: {
                    WindowPositionManager.requestScreenRecordingPermission()
                }) {
                    Text("Grant")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(DS.Colors.kodaAmber)
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .accessibilityLabel("Grant screen recording access")
            }
        }
        .padding(.vertical, 7)
    }

    private var screenContentPermissionRow: some View {
        let isGranted = companionManager.hasScreenContentPermission
        return HStack {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "eye")
                    .font(.system(size: 11))
                    .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                    .frame(width: 14)

                Text("Screen Content")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DS.Colors.textSecondary)
            }

            Spacer()

            if isGranted {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(DS.Colors.success)
            } else {
                Button(action: {
                    companionManager.requestScreenContentPermission()
                }) {
                    Text("Grant")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(DS.Colors.kodaAmber)
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .accessibilityLabel("Grant screen content access")
            }
        }
        .padding(.vertical, 7)
    }

    private var microphonePermissionRow: some View {
        let isGranted = companionManager.hasMicrophonePermission
        return HStack {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "mic")
                    .font(.system(size: 11))
                    .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                    .frame(width: 14)

                Text("Microphone")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(DS.Colors.textSecondary)
            }

            Spacer()

            if isGranted {
                Image(systemName: "checkmark")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(DS.Colors.success)
            } else {
                Button(action: {
                    let status = AVCaptureDevice.authorizationStatus(for: .audio)
                    if status == .notDetermined {
                        AVCaptureDevice.requestAccess(for: .audio) { _ in }
                    } else {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                }) {
                    Text("Grant")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(DS.Colors.kodaAmber)
                }
                .buttonStyle(.plain)
                .pointerCursor()
                .accessibilityLabel("Grant microphone access")
            }
        }
        .padding(.vertical, 7)
    }

    private var speechToTextProviderRow: some View {
        HStack {
            Text("voice input")
                .font(.system(size: 11, weight: .medium))
                .tracking(0.3)
                .foregroundColor(DS.Colors.textTertiary)

            Spacer()

            Text(companionManager.buddyDictationManager.transcriptionProviderDisplayName)
                .font(.system(size: 11))
                .foregroundColor(DS.Colors.textTertiary.opacity(0.6))
        }
        .padding(.vertical, DS.Spacing.xs)
    }

    private var textToSpeechProviderRow: some View {
        HStack {
            Text("voice output")
                .font(.system(size: 11, weight: .medium))
                .tracking(0.3)
                .foregroundColor(DS.Colors.textTertiary)

            Spacer()

            Text(companionManager.speechSynthesisProviderDisplayName)
                .font(.system(size: 11))
                .foregroundColor(DS.Colors.textTertiary.opacity(0.6))
        }
        .padding(.vertical, DS.Spacing.xs)
    }

    // MARK: - Model Picker

    private var modelPickerRow: some View {
        HStack {
            Text("model")
                .font(.system(size: 11, weight: .medium))
                .tracking(0.3)
                .foregroundColor(DS.Colors.textTertiary)

            Spacer()

            Menu {
                ForEach(KodaModelOption.all) { option in
                    Button(action: { companionManager.setSelectedModelOption(option) }) {
                        if companionManager.selectedModelOptionID == option.id {
                            Label(option.label, systemImage: "checkmark")
                        } else {
                            Text(option.label)
                        }
                    }
                }
            } label: {
                HStack(spacing: 5) {
                    Text(KodaModelOption.find(id: companionManager.selectedModelOptionID).label)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(DS.Colors.textPrimary)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundColor(DS.Colors.textTertiary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(DS.Colors.borderSubtle, lineWidth: 0.5)
                )
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .pointerCursor()
        }
        .padding(.vertical, DS.Spacing.xs)
    }

    // MARK: - Footer

    private var footerSection: some View {
        HStack {
            Button(action: {
                NSApp.terminate(nil)
            }) {
                Text("quit")
                    .font(.system(size: 11))
                    .tracking(0.5)
                    .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
            }
            .buttonStyle(.plain)
            .pointerCursor()

            if companionManager.hasCompletedOnboarding {
                Spacer()

                Button(action: {
                    companionManager.replayOnboarding()
                }) {
                    Text("replay intro")
                        .font(.system(size: 11))
                        .tracking(0.5)
                        .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                }
                .buttonStyle(.plain)
                .pointerCursor()
            }
        }
    }

    // MARK: - Visual Helpers

    private var panelBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(DS.Colors.background)
                .shadow(color: Color.black.opacity(0.5), radius: 20, x: 0, y: 10)
                .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)

            VStack {
                // Amber top accent line
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [DS.Colors.kodaAmber.opacity(0.6), DS.Colors.kodaAmber.opacity(0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1)
                    .padding(.horizontal, 1)
                Spacer()
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var statusDotColor: Color {
        if !companionManager.isOverlayVisible {
            return DS.Colors.textTertiary
        }
        switch companionManager.voiceState {
        case .idle:
            return DS.Colors.kodaAmber
        case .listening:
            return DS.Colors.success
        case .processing, .responding:
            return DS.Colors.kodaAmber.opacity(0.7)
        }
    }

    private var statusText: String {
        if !companionManager.hasCompletedOnboarding || !companionManager.allPermissionsGranted {
            return "Setup"
        }
        if !companionManager.isOverlayVisible {
            return "Ready"
        }
        switch companionManager.voiceState {
        case .idle:
            return "Active"
        case .listening:
            return "Listening"
        case .processing:
            return "Processing"
        case .responding:
            return "Responding"
        }
    }

}
