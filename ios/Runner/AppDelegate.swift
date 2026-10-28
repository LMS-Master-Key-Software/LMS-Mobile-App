import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let captureChannel = FlutterEventChannel(
      name: "com.masterkeyacademy/capture-events",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    captureChannel.setStreamHandler(ScreenCaptureStreamHandler())
  }
}

private final class ScreenCaptureStreamHandler: NSObject, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
  private var observers: [NSObjectProtocol] = []

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    eventSink = events
    let center = NotificationCenter.default
    for name in [
      UIScreen.capturedDidChangeNotification,
      UIScreen.didConnectNotification,
      UIScreen.didDisconnectNotification,
    ] {
      observers.append(center.addObserver(
        forName: name,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        self?.sendCaptureState()
      })
    }
    sendCaptureState()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    for observer in observers {
      NotificationCenter.default.removeObserver(observer)
    }
    observers.removeAll()
    eventSink = nil
    return nil
  }

  private func sendCaptureState() {
    eventSink?(
      UIScreen.screens.count > 1 || UIScreen.screens.contains(where: \.isCaptured)
    )
  }

  deinit {
    for observer in observers {
      NotificationCenter.default.removeObserver(observer)
    }
  }
}
