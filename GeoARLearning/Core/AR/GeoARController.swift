
import SwiftUI
import Combine
import Foundation

#if canImport(ARKit)
import ARKit
import RealityKit
#endif

#if canImport(UIKit)
import UIKit
#endif

@MainActor
final class GeoARController: NSObject, ObservableObject {
    @Published var isReady = false
    @Published var message = "Scanning for nearby properties…"
    private(set) var arView: Any?

    var isSupported: Bool {
        #if os(iOS) && !targetEnvironment(simulator) && canImport(ARKit)
        return ARWorldTrackingConfiguration.isSupported
        #else
        return false
        #endif
    }

    func makeARView() -> Any {
        if let arView { return arView }

        #if os(iOS) && !targetEnvironment(simulator) && canImport(ARKit)
        let view = ARView(frame: .zero)
        view.automaticallyConfigureSession = false
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravityAndHeading
        if ARWorldTrackingConfiguration.isSupported {
            view.session.run(config, options: [.resetTracking, .removeExistingAnchors])
            isReady = true
            message = "AR ready"
        } else {
            message = "AR is not supported on this device"
        }
        arView = view
        return view
        #else
        isReady = false
        message = "ARKit is not available on this platform"
        #if canImport(UIKit)
        return UIView(frame: .zero)
        #else
        return NSObject()
        #endif
        #endif
    }

    func pause() {
        #if os(iOS) && !targetEnvironment(simulator) && canImport(ARKit)
        (arView as? ARView)?.session.pause()
        #endif
    }

    func resume() {
        #if os(iOS) && !targetEnvironment(simulator) && canImport(ARKit)
        guard let view = arView as? ARView, ARWorldTrackingConfiguration.isSupported else { return }
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravityAndHeading
        view.session.run(config)
        #endif
    }
}


#if canImport(UIKit) && canImport(ARKit)
struct ARViewRepresentable: UIViewRepresentable {
    let controller: GeoARController

    func makeUIView(context: Context) -> UIView {
        guard controller.isSupported else {
            return UIView(frame: .zero)
        }
        return (controller.makeARView() as? ARView) ?? UIView(frame: .zero)
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    static func dismantleUIView(_ uiView: UIView, coordinator: ()) {
        (uiView as? ARView)?.session.pause()
    }
}
#endif
