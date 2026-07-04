import Foundation

/// Placeholder for Zebra RFID iOS SDK integration.
/// Replace with Zebra API calls when Vendor/ZebraRFID is linked on Mac.
@MainActor
final class RfidReaderService: ObservableObject {
    static let shared = RfidReaderService()

    @Published private(set) var isConnected = false
    @Published private(set) var lastEpc: String?
    @Published private(set) var statusMessage = "Reader not connected"

    func connect() {
        // TODO: Zebra RFID SDK — discover + connect over Bluetooth
        statusMessage = "Zebra SDK not linked — add Vendor/ZebraRFID on Mac build"
        isConnected = false
    }

    func disconnect() {
        isConnected = false
        statusMessage = "Disconnected"
    }

    func simulateScan(epc: String) {
        lastEpc = epc
    }
}
