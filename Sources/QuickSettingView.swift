
import SwiftUI

struct QuickSettingView: View {
    let telemetry: Telemetry

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("Quick Setting")
                        .font(.largeTitle.weight(.heavy))
                    Spacer()
                    ConnectionPill()
                }

                HStack(spacing: 18) {
                    GaugeCircle(title: "RPM", value: "\(telemetry.rpm)", progress: min(Double(telemetry.rpm) / 9000, 1))
                    GaugeCircle(title: "Voltage", value: String(format: "%.0f", telemetry.voltage), progress: min(telemetry.voltage / 90, 1))
                }

                GlassCard {
                    VStack(spacing: 12) {
                        HStack {
                            Text("WarningCode: \(telemetry.warningCode)")
                                .fontWeight(.bold)
                            Spacer()
                            Text("ErrCode: \(telemetry.errorCode)")
                                .fontWeight(.bold)
                        }

                        Divider().opacity(0.2)

                        row("DC Current", String(format: "%.2f", telemetry.dcCurrent), "Phase Current", String(format: "%.2f", telemetry.phaseCurrent))
                        row("Phase Voltage", String(format: "%.2f", telemetry.phaseVoltage), "Motor Angle", "\(telemetry.motorAngle)")
                        row("Torque", String(format: "%.2f", telemetry.torque), "Zero Angle", "\(telemetry.zeroAngle)")
                        row("Motor Temp", String(format: "%.2f", telemetry.motorTemp), "Controller Temp", String(format: "%.2f", telemetry.controllerTemp))
                    }
                }

                GlassCard {
                    Text("Self Learn and direct write actions are not included here. Use Tuning after reading and backing up settings.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 112)
        }
    }

    private func row(_ a: String, _ av: String, _ b: String, _ bv: String) -> some View {
        HStack {
            Text("\(a):").foregroundStyle(.secondary)
            Text(av)
            Spacer()
            Text("\(b):").foregroundStyle(.secondary)
            Text(bv)
        }
        .font(.subheadline)
    }
}

struct GaugeCircle: View {
    let title: String
    let value: String
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.07), lineWidth: 18)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(.blue, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack {
                Text(title).foregroundStyle(.secondary)
                Text(value).font(.title2.weight(.bold))
            }
        }
        .frame(height: 150)
    }
}
