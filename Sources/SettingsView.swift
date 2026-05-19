
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var ble: DunenBLEManager

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Settings")
                            .font(.largeTitle.weight(.heavy))
                        Text("Aptum Dashboard")
                            .font(.caption)
                            .foregroundStyle(.cyan)
                    }
                    Spacer()
                    AptumMark()
                        .frame(width: 50, height: 50)
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Speed Unit")
                            .font(.headline)

                        Picker("Speed", selection: Binding(
                            get: { settings.speedUnit },
                            set: { settings.speedUnit = $0 }
                        )) {
                            ForEach(SpeedUnit.allCases) { unit in
                                Text(unit.rawValue).tag(unit)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }

                GlassCard {
                    VStack(spacing: 16) {
                        Toggle("Demo Mode", isOn: $settings.demoMode).tint(.cyan)
                        Toggle("Startup animation", isOn: $settings.startupAnimation).tint(.cyan)
                        Toggle("Show raw packet logger", isOn: $settings.showRawPackets).tint(.cyan)
                    }
                }

                GlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Connection")
                            .font(.headline)
                        Text(ble.connectionStatus)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack {
                            Button(ble.isScanning ? "Scanning..." : "Scan DUNEN") {
                                ble.startScan()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.cyan)
                            .disabled(ble.isScanning)

                            Button("Disconnect") {
                                ble.disconnect()
                            }
                            .buttonStyle(.bordered)
                            .disabled(!ble.isConnected)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 112)
        }
    }
}
