
import SwiftUI

struct DiagnosticsView: View {
    @EnvironmentObject var ble: DunenBLEManager
    @EnvironmentObject var settings: AppSettings
    let telemetry: Telemetry

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("Diagnostics")
                        .font(.largeTitle.weight(.heavy))
                    Spacer()
                    ConnectionPill()
                }

                GlassCard(glow: true) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Controller Identity")
                            .font(.headline)
                        row("Controller", "DUNEN312")
                        row("Product model", "DEMCC2416QS035ZFS01")
                        row("BLE service", "FFE0")
                        row("Characteristic", telemetry.characteristic)
                    }
                }

                if settings.showRawPackets {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Raw BLE Packet")
                                .font(.headline)
                            Text(telemetry.rawHex.isEmpty ? "No packet yet" : telemetry.rawHex)
                                .font(.system(size: 12, design: .monospaced))
                                .textSelection(.enabled)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.black.opacity(0.25))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            ForEach(ble.packetLog.prefix(10), id: \.self) { packet in
                                Text(packet)
                                    .font(.system(size: 10, design: .monospaced))
                                    .lineLimit(2)
                                    .textSelection(.enabled)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 112)
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .multilineTextAlignment(.trailing)
        }
    }
}
