import UIKit
import Capacitor

/// Bridge view controller for SoapOnce. Registers the app-local
/// SoapOnceBridgePlugin plugin before the page loads.
class ViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(SoapOnceBridgePlugin())
    }
}
