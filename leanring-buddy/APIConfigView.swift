//
//  APIConfigView.swift
//  leanring-buddy
//
//  Inline panel section for entering API keys. Gateway token covers all
//  providers (Anthropic, OpenAI, Gemini) via the vault gateway. Individual
//  keys are optional overrides. Keys are saved to UserDefaults and take
//  priority over environment/secrets-file values.
//

import SwiftUI

@MainActor
struct APIConfigView: View {
    private struct KeyRow: Identifiable {
        let id: String
        let label: String
        let hint: String
        let defaultsKey: String
        let isConfiguredCheck: () -> Bool
    }

    private let rows: [KeyRow] = [
        .init(id: "gateway-url",   label: "gateway base url", hint: "appends /anthropic, /openai, /gemini",
              defaultsKey: AppBundleConfiguration.userGatewayBaseURLDefaultsKey,
              isConfiguredCheck: { UserDefaults.standard.string(forKey: AppBundleConfiguration.userGatewayBaseURLDefaultsKey) != nil }),
        .init(id: "gateway",       label: "gateway token",    hint: "single token, covers all providers",
              defaultsKey: AppBundleConfiguration.userGatewayAPIKeyDefaultsKey,
              isConfiguredCheck: { AppBundleConfiguration.gatewayAPIKey() != nil }),
        .init(id: "anthropic",     label: "anthropic",        hint: "direct key override",
              defaultsKey: AppBundleConfiguration.userAnthropicAPIKeyDefaultsKey,
              isConfiguredCheck: { UserDefaults.standard.string(forKey: AppBundleConfiguration.userAnthropicAPIKeyDefaultsKey) != nil }),
        .init(id: "openai",        label: "openai",           hint: "direct key override",
              defaultsKey: AppBundleConfiguration.userOpenAIAPIKeyDefaultsKey,
              isConfiguredCheck: { UserDefaults.standard.string(forKey: AppBundleConfiguration.userOpenAIAPIKeyDefaultsKey) != nil }),
        .init(id: "gemini",        label: "gemini",           hint: "direct key override",
              defaultsKey: AppBundleConfiguration.userGeminiAPIKeyDefaultsKey,
              isConfiguredCheck: { UserDefaults.standard.string(forKey: AppBundleConfiguration.userGeminiAPIKeyDefaultsKey) != nil }),
    ]

    @State private var editingID: String? = nil
    @State private var inputText: String = ""
    @State private var refreshToken: UUID = UUID()
    @State private var isExpanded: Bool = false

    private var configuredCount: Int {
        rows.filter { $0.isConfiguredCheck() }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.easeOut(duration: 0.18)) {
                    isExpanded.toggle()
                    if !isExpanded { editingID = nil }
                }
            }) {
                HStack(spacing: 6) {
                    Text("api keys")
                        .font(.system(size: 9, weight: .medium))
                        .tracking(2)
                        .foregroundColor(DS.Colors.textTertiary.opacity(0.6))
                    if configuredCount > 0 {
                        Text("· \(configuredCount) set")
                            .font(.system(size: 9, weight: .medium))
                            .tracking(0.5)
                            .foregroundColor(DS.Colors.kodaAmber.opacity(0.7))
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .pointerCursor()

            if isExpanded {
                VStack(spacing: 0) {
                    ForEach(rows) { row in
                        rowView(row)
                    }
                }
                .padding(.top, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .id(refreshToken)
    }

    @ViewBuilder
    private func rowView(_ row: KeyRow) -> some View {
        let isConfigured = row.isConfiguredCheck()

        VStack(alignment: .leading, spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(row.label)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(DS.Colors.textSecondary)
                    if !isConfigured || row.id == "gateway" {
                        Text(row.hint)
                            .font(.system(size: 9))
                            .foregroundColor(DS.Colors.textTertiary.opacity(0.5))
                    }
                }

                Spacer()

                if editingID == row.id {
                    Button(action: { editingID = nil; inputText = "" }) {
                        Text("cancel")
                            .font(.system(size: 11))
                            .foregroundColor(DS.Colors.textTertiary)
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                } else if isConfigured {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(DS.Colors.kodaAmber)
                        Button(action: { clear(row) }) {
                            Text("clear")
                                .font(.system(size: 11))
                                .foregroundColor(DS.Colors.textTertiary)
                        }
                        .buttonStyle(.plain)
                        .pointerCursor()
                    }
                } else {
                    Button(action: { editingID = row.id; inputText = "" }) {
                        Text("set")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(DS.Colors.kodaAmber)
                    }
                    .buttonStyle(.plain)
                    .pointerCursor()
                }
            }
            .padding(.vertical, 7)

            if editingID == row.id {
                HStack(spacing: DS.Spacing.sm) {
                    SecureField("paste key…", text: $inputText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundColor(DS.Colors.textPrimary)
                        .onSubmit { save(row) }

                    Button(action: { save(row) }) {
                        Text("save")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(inputText.isEmpty ? DS.Colors.textTertiary : DS.Colors.kodaAmber)
                    }
                    .buttonStyle(.plain)
                    .disabled(inputText.isEmpty)
                    .pointerCursor()
                }
                .padding(.horizontal, DS.Spacing.md)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: DS.CornerRadius.medium, style: .continuous)
                        .fill(DS.Colors.surface1)
                        .overlay(
                            RoundedRectangle(cornerRadius: DS.CornerRadius.medium, style: .continuous)
                                .stroke(DS.Colors.kodaAmber.opacity(0.3), lineWidth: 0.8)
                        )
                )
                .padding(.bottom, 6)
            }
        }
    }

    private func save(_ row: KeyRow) {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        UserDefaults.standard.set(trimmed, forKey: row.defaultsKey)
        editingID = nil
        inputText = ""
        refreshToken = UUID()
    }

    private func clear(_ row: KeyRow) {
        UserDefaults.standard.removeObject(forKey: row.defaultsKey)
        refreshToken = UUID()
    }
}
