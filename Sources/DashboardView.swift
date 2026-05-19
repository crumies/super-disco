
import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var ble: DunenBLEManager
    let telemetry: Telemetry

    var speedValue: Double {
        settings.speedUnit == .kmh ? telemetry.speedKmh : telemetry.speedKmh * 0.621371
    }

    var odometerText: String {
        settings.speedUnit == .kmh
        ? String(format: "%.1f km", telemetry.odometerKm)
        : String(format: "%.1f mi", telemetry.odometerKm * 0.621371)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("APTUM")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .tracking(3)
                        Text("8F CONTROLLER DASHBOARD")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.cyan)
                    }
                    Spacer()
                    ConnectionPill()
                }

                SpeedometerView(speed: speedValue, unit: settings.speedUnit.rawValue, rpm: telemetry.rpm)
                    .frame(height: 350)

                GlassCard {
                    HStack {
                        metricLabel("Odometer", odometerText)
                        Spacer()
                        Image(systemName: "road.lanes")
                            .foregroundStyle(.cyan)
                            .font(.title2)
                    }
                }

                HStack(spacing: 12) {
                    statCard("Voltage", String(format: "%.1f V", telemetry.voltage), "bolt.fill")
                    statCard("SOC", String(format: "%.0f %%", telemetry.soc), "battery.75percent")
                }

                HStack(spacing: 12) {
                    statCard("Motor Temp", String(format: "%.1f °C", telemetry.motorTemp), "thermometer.medium")
                    statCard("Controller", String(format: "%.1f °C", telemetry.controllerTemp), "cpu.fill")
                }

                connectionPanel
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 112)
        }
    }

    private var connectionPanel: some View {
        GlassCard(glow: ble.isConnected) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Connection").font(.headline)
                    Spacer()
                    Button(ble.isScanning ? "Scanning..." : "Scan") {
                        ble.startScan()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.cyan)
                    .disabled(ble.isScanning)
                }

                Text(ble.connectionStatus)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(ble.discoveredDevices) { device in
                    Button {
                        ble.connect(to: device)
                    } label: {
                        HStack {
                            Text(device.name)
                            Spacer()
                            Text("\(device.rssi) dBm")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    Divider().opacity(0.2)
                }
            }
        }
    }

    private func metricLabel(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.weight(.bold))
        }
    }

    private func statCard(_ title: String, _ value: String, _ icon: String) -> some View {
        GlassCard {
            HStack {
                metricLabel(title, value)
                Spacer()
                Image(systemName: icon)
                    .foregroundStyle(.cyan)
                    .font(.title2)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct SpeedometerView: View {
    let speed: Double
    let unit: String
    let rpm: Int

    var clamped: Double {
        min(max(speed, 0), 180)
    }

    var body: some View {
        GlassCard(glow: true) {
            ZStack {
                ForEach(0..<37) { i in
                    let angle = -135.0 + Double(i) * 270.0 / 36.0
                    Rectangle()
                        .fill(i % 3 == 0 ? .white.opacity(0.75) : .white.opacity(0.25))
                        .frame(width: i % 3 == 0 ? 3 : 1.4, height: i % 3 == 0 ? 22 : 12)
                        .offset(y: -135)
                        .rotationEffect(.degrees(angle))
                }

                Circle()
                    .stroke(.cyan.opacity(0.14), lineWidth: 22)
                    .frame(width: 260, height: 260)

                Circle()
                    .trim(from: 0, to: clamped / 180 * 0.75)
                    .stroke(
                        AngularGradient(colors: [.cyan, .blue, .cyan], center: .center),
                        style: StrokeStyle(lineWidth: 22, lineCap: .round)
                    )
                    .frame(width: 260, height: 260)
                    .rotationEffect(.degrees(135))

                VStack(spacing: 2) {
                    Text("\(Int(speed.rounded()))")
                        .font(.system(size: 78, weight: .heavy, design: .rounded))
                    Text(unit)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .trailing, spacing: 0) {
                    Text("RPM")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.cyan)
                    Text("\(rpm)")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.cyan)
                }
                .offset(x: 118, y: 116)
            }
            .frame(maxWidth: .infinity, minHeight: 320)
        }
    }
}
