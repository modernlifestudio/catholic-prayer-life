import AVFoundation
import Flutter
import Security
import StoreKit
import UIKit
import WatchConnectivity

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var entitlementBridge: EntitlementBridge?
  private var watchBridge: WatchBridge?
  private var audioBridge: AudioBridge?
  private var cloudBridge: CloudKeyValueBridge?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Process-level setup only. Since the iOS 27 SDK, UIKit requires the
    // UIScene lifecycle (see UIApplicationSceneManifest in Info.plist), so the
    // Flutter engine and its plugins are set up in
    // didInitializeImplicitFlutterEngine instead of here.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerLifeEntitlementBridge") {
      entitlementBridge = EntitlementBridge(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerLifeWatchBridge") {
      watchBridge = WatchBridge(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerLifeAudioBridge") {
      audioBridge = AudioBridge(registrar: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerLifeCloudBridge") {
      cloudBridge = CloudKeyValueBridge(messenger: registrar.messenger())
    }
  }
}

/// StoreKit 2 bridge for Prayer Life Complete (channel "prayerlife/entitlement").
/// The grant rules live in Dart (lib/core/entitlement.dart, unit-tested);
/// this side only reports what StoreKit says and keeps a small Keychain cache.
final class EntitlementBridge: NSObject {
  static let productID = "com.modernlife.catholicPrayer.complete"

  private let channel: FlutterMethodChannel
  private var updates: Task<Void, Never>?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "prayerlife/entitlement", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let bridge = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      bridge.handle(call, result: result)
    }
    // Purchases completed outside the app (Ask to Buy, refunds, Family
    // Sharing, other devices) arrive here.
    let channel = self.channel
    updates = Task { @MainActor in
      for await update in Transaction.updates {
        if case .verified(let transaction) = update {
          await transaction.finish()
        }
        channel.invokeMethod("entitlementsChanged", arguments: nil)
      }
    }
  }

  deinit {
    updates?.cancel()
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "cacheGet":
      let key = args?["key"] as? String ?? ""
      result(EntitlementKeychain.get(key))
    case "cacheSet":
      let key = args?["key"] as? String ?? ""
      let value = args?["value"] as? Bool ?? false
      EntitlementKeychain.set(key, value)
      result(nil)
    case "appTransaction":
      let refresh = args?["refresh"] as? Bool ?? false
      Task { @MainActor in
        let info = await EntitlementBridge.appTransaction(refresh: refresh)
        result(info)
      }
    case "ownership":
      Task { @MainActor in
        let info = await EntitlementBridge.ownership()
        result(info)
      }
    case "product":
      Task { @MainActor in
        let info = await EntitlementBridge.product()
        result(info)
      }
    case "purchase":
      Task { @MainActor in
        let outcome = await EntitlementBridge.purchase()
        result(outcome)
      }
    case "sync":
      Task { @MainActor in
        do {
          try await AppStore.sync()
        } catch {
          // The user may cancel the sign-in; the checks run anyway.
        }
        result(nil)
      }
    case "getBrightness":
      Task { @MainActor in
        result(Double(EntitlementBridge.activeScreen()?.brightness ?? 1.0))
      }
    case "setBrightness":
      let value = args?["value"] as? Double ?? 1.0
      Task { @MainActor in
        EntitlementBridge.activeScreen()?.brightness = CGFloat(max(0.0, min(1.0, value)))
        result(nil)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// The screen of the foreground window scene (Sanctuary dims it and
  /// restores the previous brightness on exit).
  @MainActor
  static func activeScreen() -> UIScreen? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let active = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    return active?.screen
  }

  /// Raw AppTransaction facts, or nil if StoreKit could not tell (offline,
  /// error). On iOS, originalAppVersion is the CFBundleVersion (build number).
  static func appTransaction(refresh: Bool) async -> [String: Any]? {
    do {
      let verification: VerificationResult<AppTransaction>
      if refresh {
        verification = try await AppTransaction.refresh()
      } else {
        verification = try await AppTransaction.shared
      }
      switch verification {
      case .verified(let transaction):
        return [
          "verified": true,
          "originalAppVersion": transaction.originalAppVersion,
          "originalPurchaseDateMs": transaction.originalPurchaseDate.timeIntervalSince1970 * 1000,
          "environment": transaction.environment.rawValue,
        ]
      case .unverified(let transaction, _):
        return [
          "verified": false,
          "originalAppVersion": transaction.originalAppVersion,
          "originalPurchaseDateMs": transaction.originalPurchaseDate.timeIntervalSince1970 * 1000,
          "environment": transaction.environment.rawValue,
        ]
      }
    } catch {
      return nil
    }
  }

  /// Whether a verified, non-revoked purchase is in currentEntitlements, and
  /// whether the latest transaction for the product was verifiably revoked.
  static func ownership() async -> [String: Any] {
    var owns = false
    for await entitlement in Transaction.currentEntitlements {
      if case .verified(let transaction) = entitlement,
        transaction.productID == productID,
        transaction.revocationDate == nil
      {
        owns = true
      }
    }
    var revoked = false
    if let latest = await Transaction.latest(for: productID) {
      if case .verified(let transaction) = latest, transaction.revocationDate != nil {
        revoked = true
      }
    }
    return ["owns": owns, "revoked": revoked]
  }

  static func product() async -> [String: Any]? {
    do {
      let products = try await Product.products(for: [productID])
      guard let product = products.first else { return nil }
      return ["id": product.id, "displayPrice": product.displayPrice]
    } catch {
      return nil
    }
  }

  @MainActor
  static func purchase() async -> String {
    do {
      let products = try await Product.products(for: [productID])
      guard let product = products.first else { return "failed" }
      var outcome: Product.PurchaseResult
      if #available(iOS 17.0, *) {
        if let scene = activeScene() {
          outcome = try await product.purchase(confirmIn: scene)
        } else {
          outcome = try await product.purchase()
        }
      } else {
        outcome = try await product.purchase()
      }
      switch outcome {
      case .success(let verification):
        switch verification {
        case .verified(let transaction):
          await transaction.finish()
          return transaction.revocationDate == nil ? "success" : "failed"
        case .unverified:
          return "failed"
        }
      case .pending:
        return "pending"
      case .userCancelled:
        return "cancelled"
      @unknown default:
        return "failed"
      }
    } catch {
      return "failed"
    }
  }

  @MainActor
  private static func activeScene() -> UIScene? {
    let scenes = UIApplication.shared.connectedScenes
    return scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first
  }
}

/// A tiny Keychain store for cached grants (true/false per key).
enum EntitlementKeychain {
  private static let service = "com.modernlife.catholicPrayer.entitlement"

  private static func baseQuery(_ key: String) -> [String: Any] {
    return [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: key,
    ]
  }

  static func get(_ key: String) -> Bool {
    var query = baseQuery(key)
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    guard status == errSecSuccess, let data = item as? Data else { return false }
    return data.first == 1
  }

  static func set(_ key: String, _ value: Bool) {
    let query = baseQuery(key)
    SecItemDelete(query as CFDictionary)
    var add = query
    add[kSecValueData as String] = Data([value ? 1 : 0])
    add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
    SecItemAdd(add as CFDictionary, nil)
  }
}

/// Phone side of the Apple Watch companion (channel "prayerlife/watch").
/// Dart (lib/data/watch_sync.dart) builds the payload; this passes it to the
/// paired watch with updateApplicationContext, which only keeps the latest
/// copy and delivers it when the watch app next runs. Device to device only;
/// nothing is sent to a server. UNTESTED on a real watch.
final class WatchBridge: NSObject, WCSessionDelegate {
  private let channel: FlutterMethodChannel
  private var pending: [String: Any]?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "prayerlife/watch", binaryMessenger: messenger)
    super.init()
    if WCSession.isSupported() {
      WCSession.default.delegate = self
      WCSession.default.activate()
    }
    channel.setMethodCallHandler { [weak self] call, result in
      guard let bridge = self, call.method == "update" else {
        result(FlutterMethodNotImplemented)
        return
      }
      if let payload = call.arguments as? [String: Any] {
        bridge.send(WatchBridge.plistSafe(payload) as? [String: Any] ?? [:])
      }
      result(nil)
    }
  }

  /// Application context must be property-list types only.
  static func plistSafe(_ value: Any) -> Any? {
    switch value {
    case let dict as [String: Any]:
      var out: [String: Any] = [:]
      for (k, v) in dict { if let safe = plistSafe(v) { out[k] = safe } }
      return out
    case let list as [Any]:
      return list.compactMap { plistSafe($0) }
    case is NSNull:
      return nil
    case is String, is NSNumber, is Bool, is Int, is Double, is Date, is Data:
      return value
    default:
      return nil
    }
  }

  private func send(_ payload: [String: Any]) {
    guard WCSession.isSupported(), !payload.isEmpty else { return }
    let session = WCSession.default
    guard session.activationState == .activated else {
      pending = payload
      return
    }
    guard session.isPaired, session.isWatchAppInstalled else { return }
    do {
      try session.updateApplicationContext(payload)
    } catch {
      // Too large or session unavailable; the next sync tries again.
    }
  }

  func session(
    _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    guard activationState == .activated, let payload = pending else { return }
    pending = nil
    DispatchQueue.main.async { self.send(payload) }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    // The user switched watches; activate again for the new one.
    WCSession.default.activate()
  }
}

/// Gentle background music for "A moment with Jesus" (channel
/// "prayerlife/audio"): plays one bundled Flutter asset on a loop.
/// Ambient session, so the silent switch mutes it and other audio is not
/// interrupted. UNTESTED on a device.
final class AudioBridge: NSObject {
  private let channel: FlutterMethodChannel
  private let registrar: FlutterPluginRegistrar
  private var player: AVAudioPlayer?

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    channel = FlutterMethodChannel(name: "prayerlife/audio", binaryMessenger: registrar.messenger())
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let bridge = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "play":
        let asset = (call.arguments as? [String: Any])?["asset"] as? String ?? ""
        result(bridge.play(asset))
      case "stop":
        bridge.player?.stop()
        bridge.player = nil
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func play(_ asset: String) -> Bool {
    let key = registrar.lookupKey(forAsset: asset)
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else {
      NSLog("PrayerLifeAudio asset not found %@", key)
      return false
    }
    do {
      try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
      try AVAudioSession.sharedInstance().setActive(true)
      let p = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
      p.numberOfLoops = -1
      p.volume = 0.6
      let ok = p.play()
      player = p
      NSLog("PrayerLifeAudio play %@ (%@)", ok ? "started" : "failed", asset)
      return ok
    } catch {
      NSLog("PrayerLifeAudio play error %@", String(describing: error))
      return false
    }
  }
}

/// iCloud key-value storage for the user's own prayer life (channel
/// "prayerlife/icloud", 1.2.1). The merge rules live in Dart
/// (lib/data/cloud_sync.dart, unit-tested); this side only reads and writes
/// NSUbiquitousKeyValueStore and reports changes made on other devices.
/// Only keys starting with "pl.sync." are touched.
final class CloudKeyValueBridge: NSObject {
  private static let prefix = "pl.sync."
  private let channel: FlutterMethodChannel
  private let store = NSUbiquitousKeyValueStore.default

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "prayerlife/icloud", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let bridge = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      bridge.handle(call, result: result)
    }
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(externalChange(_:)),
      name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
      object: store
    )
    // Ask iCloud for anything newer; changes arrive via the notification.
    store.synchronize()
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "getAll":
      let keys = (args?["keys"] as? [String] ?? []).filter { $0.hasPrefix(Self.prefix) }
      var out: [String: String] = [:]
      for key in keys {
        if let value = store.string(forKey: key) { out[key] = value }
      }
      result(out)
    case "setAll":
      let values = args?["values"] as? [String: String] ?? [:]
      for (key, value) in values where key.hasPrefix(Self.prefix) {
        store.set(value, forKey: key)
      }
      result(store.synchronize())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @objc private func externalChange(_ note: Notification) {
    let reason = note.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int ?? -1
    let keys = note.userInfo?[NSUbiquitousKeyValueStoreChangedKeysKey] as? [String] ?? []
    let label: String
    switch reason {
    case NSUbiquitousKeyValueStoreQuotaViolationChange: label = "quota"
    case NSUbiquitousKeyValueStoreAccountChange: label = "account"
    case NSUbiquitousKeyValueStoreInitialSyncChange: label = "initial"
    default: label = "server"
    }
    DispatchQueue.main.async { [weak self] in
      self?.channel.invokeMethod("changed", arguments: ["reason": label, "keys": keys])
    }
  }
}
