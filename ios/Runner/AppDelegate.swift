import EventKit
import EventKitUI
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, EKEventEditViewDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "cv_app/calendario",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "agregar" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let self = self,
            let data = call.arguments as? [String: Any],
            let start = data["inicio"] as? NSNumber,
            let end = data["fin"] as? NSNumber else {
        result(FlutterError(code: "datos", message: "Faltan las fechas", details: nil))
        return
      }
      let store = EKEventStore()
      let presentEditor = {
        guard let root = UIApplication.shared.connectedScenes
          .compactMap({ $0 as? UIWindowScene })
          .flatMap({ $0.windows })
          .first(where: { $0.isKeyWindow })?.rootViewController,
          root.presentedViewController == nil else {
          result(FlutterError(code: "no_disponible", message: "Sin ventana", details: nil))
          return
        }
        let event = EKEvent(eventStore: store)
        event.title = data["titulo"] as? String
        event.location = data["lugar"] as? String
        event.notes = data["descripcion"] as? String
        event.startDate = Date(timeIntervalSince1970: start.doubleValue / 1000)
        event.endDate = Date(timeIntervalSince1970: end.doubleValue / 1000)
        let editor = EKEventEditViewController()
        editor.eventStore = store
        editor.event = event
        editor.editViewDelegate = self
        root.present(editor, animated: true) { result(nil) }
      }
      if #available(iOS 17.0, *) {
        presentEditor()
      } else {
        store.requestAccess(to: .event) { granted, _ in
          DispatchQueue.main.async {
            if granted {
              presentEditor()
            } else {
              result(FlutterError(code: "permiso", message: "Acceso denegado", details: nil))
            }
          }
        }
      }
    }
  }

  func eventEditViewController(
    _ controller: EKEventEditViewController,
    didCompleteWith action: EKEventEditViewAction
  ) {
    controller.dismiss(animated: true)
  }
}
