
import SwiftUI

struct TuningView: View {
    @EnvironmentObject var ble: DunenBLEManager
    @EnvironmentObject var settings: AppSettings

    @State private var showUnlock: Bool = false
    @State private var showConfirm: Bool = false
    @State private var pendingID: Int?
    @State private var pendingName: String = ""
    @State private var pendingValue: Double = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Tuning")
                            .font(.largeTitle.weight(.heavy))
                        Text("Read first. Backup original settings.")
                            .font(.caption)
                            .foregroundStyle(.cyan)
                    }
                    Spacer()
                    ConnectionPill()
                }

                if !settings.tuningUnlocked {
                    lockedCard
                } else {
                    workflowCard

                    ForEach(ble.params) { parameter in
                        ParameterRow(parameter: parameter, disabled: !(ble.parametersLoaded && ble.backupMade)) { id, name, value in
                            pendingID = id
                            pendingName = name
                            pendingValue = value
                            showConfirm = true
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 112)
        }
        .alert("Your responsibility", isPresented: $showUnlock) {
            Button("Cancel", role: .cancel) {}
            Button("Unlock") {
                settings.tuningUnlocked = true
            }
        } message: {
            Text("Changing controller parameters can affect braking, safety sensors, and ride behavior. The app requires reading and backing up before changes.")
        }
        .alert("Confirm change", isPresented: $showConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Queue Change") {
                if let id = pendingID {
                    ble.queueChange(id: id, value: pendingValue)
                }
            }
        } message: {
            Text("Change \(pendingName) to \(pendingValue)? Original settings must be backed up first.")
        }
    }

    private var lockedCard: some View {
        GlassCard(glow: true) {
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.orange)
                Text("Tuning Locked")
                    .font(.title2.weight(.bold))
                Text("Only continue if you understand that these values can affect safety features like braking and Side Support.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button("I understand - unlock") {
                    showUnlock = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var workflowCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Safety Workflow")
                    .font(.headline)

                HStack {
                    Button("Read Settings") {
                        ble.readParameters()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.cyan)

                    Button("Backup Original") {
                        ble.backupParameters()
                    }
                    .buttonStyle(.bordered)
                    .disabled(!ble.parametersLoaded)
                }

                Text(ble.connectionStatus)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                statusLine("Loaded", ble.parametersLoaded)
                statusLine("Backed up", ble.backupMade)
            }
        }
    }

    private func statusLine(_ text: String, _ ok: Bool) -> some View {
        HStack {
            Image(systemName: ok ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(ok ? .green : .secondary)
            Text(text)
            Spacer()
        }
    }
}

struct ParameterRow: View {
    let parameter: TuningParameter
    let disabled: Bool
    let onChange: (Int, String, Double) -> Void

    var body: some View {
        GlassCard(glow: parameter.critical) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(parameter.displayName)
                            .font(.headline)
                        Text(parameter.backendName)
                            .font(.caption2)
                            .foregroundStyle(.cyan)
                    }
                    Spacer()
                    if parameter.critical {
                        Image(systemName: "shield.lefthalf.filled")
                            .foregroundStyle(.orange)
                    }
                }

                Text(parameter.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let value = parameter.currentValue {
                    if parameter.kind == .toggle {
                        Toggle(isOn: Binding(
                            get: { value >= 1 },
                            set: { onChange(parameter.id, parameter.displayName, $0 ? 1 : 0) }
                        )) {
                            Text(value >= 1 ? "Enabled" : "Disabled")
                                .fontWeight(.semibold)
                        }
                        .tint(.cyan)
                        .disabled(disabled)
                    } else {
                        HStack {
                            Text("Value: \(String(format: "%.2f", value))")
                            Spacer()
                            Button("-") {
                                onChange(parameter.id, parameter.displayName, max(parameter.range.lowerBound, value - 1))
                            }
                            .disabled(disabled)
                            Button("+") {
                                onChange(parameter.id, parameter.displayName, min(parameter.range.upperBound, value + 1))
                            }
                            .disabled(disabled)
                        }
                    }

                    if let original = parameter.originalValue {
                        Text("Original: \(String(format: "%.2f", original))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("Not loaded yet")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
        }
    }
}
