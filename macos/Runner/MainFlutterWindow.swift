import Cocoa
import FlutterMacOS
import window_manager
import LaunchAtLogin

class MainFlutterWindow: NSWindow {
    private var appearanceObservation: NSKeyValueObservation?

    override func awakeFromNib() {
        let flutterViewController = FlutterViewController()
        let windowFrame = self.frame
        self.contentViewController = flutterViewController
        self.setFrame(windowFrame, display: true)

        setupTitlebar()

        FlutterMethodChannel(
            name: "launch_at_startup", binaryMessenger: flutterViewController.engine.binaryMessenger
        )
        .setMethodCallHandler { (_ call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "launchAtStartupIsEnabled":
                result(LaunchAtLogin.isEnabled)
            case "launchAtStartupSetEnabled":
                if let arguments = call.arguments as? [String: Any] {
                    LaunchAtLogin.isEnabled = arguments["setEnabledValue"] as! Bool
                }
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        observeAppearance(flutterViewController.engine)

        RegisterGeneratedPlugins(registry: flutterViewController)

        super.awakeFromNib()
    }

    private func observeAppearance(_ engine: FlutterEngine) {
        let channel = FlutterBasicMessageChannel(
            name: "flutter/settings", binaryMessenger: engine.binaryMessenger,
            codec: FlutterJSONMessageCodec.sharedInstance()
        )
        appearanceObservation = NSApp.observe(\.effectiveAppearance) { [weak engine] app, _ in
            if let engine {
                DistributedNotificationCenter.default().removeObserver(
                    engine,
                    name: NSNotification.Name("AppleInterfaceThemeChangedNotification"),
                    object: nil
                )
            }
            let isDark = app.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let hourFormat =
                DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current) ?? ""
            DispatchQueue.main.async {
                channel.sendMessage([
                    "platformBrightness": isDark ? "dark" : "light",
                    "textScaleFactor": 1.0,
                    "alwaysUse24HourFormat": !hourFormat.contains("a"),
                ])
            }
        }
    }

    private func setupTitlebar() {
        self.titleVisibility = .hidden
        self.titlebarAppearsTransparent = true
        self.styleMask.insert(.fullSizeContentView)

        let toolbar = NSToolbar(identifier: "MainAppToolbar")
        self.toolbar = toolbar
        if #available(macOS 11.0, *) {
            self.toolbarStyle = .unifiedCompact
            self.titlebarSeparatorStyle = .none
        }
    }

    override public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
        super.order(place, relativeTo: otherWin)
        hiddenWindowAtLaunch()
    }
}
