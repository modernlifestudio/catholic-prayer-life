import AVFoundation
import Flutter
import MediaPlayer
import Security
import StoreKit
import UIKit
import WatchConnectivity
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var entitlementBridge: EntitlementBridge?
  private var watchBridge: WatchBridge?
  private var audioBridge: AudioBridge?
  private var cloudBridge: CloudKeyValueBridge?
  private var widgetBridge: WidgetBridge?
  private var storeProductBridge: StoreProductBridge?
  private var guidedAudioBridge: GuidedAudioBridge?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Process-level setup only. Since the iOS 27 SDK, UIKit requires the
    // UIScene lifecycle (see UIApplicationSceneManifest in Info.plist), so the
    // Flutter engine and its plugins are set up in
    // didInitializeImplicitFlutterEngine instead of here.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    // 1.2.6: activate WatchConnectivity at launch (also a background launch
    // when the watch asks for data), so the watch gets the last payload
    // without the phone app being opened.
    WatchSyncHub.shared.activate()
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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerLifeWidgetBridge") {
      widgetBridge = WidgetBridge(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerLifeStoreProductBridge") {
      storeProductBridge = StoreProductBridge(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerLifeGuidedAudioBridge") {
      guidedAudioBridge = GuidedAudioBridge(messenger: registrar.messenger())
    }
  }
}

/// StoreKit 2 bridge for Prayer Life Complete (channel "prayerlife/entitlement").
/// The grant rules live in Dart (lib/core/entitlement.dart, unit-tested);
/// this side only reports what StoreKit says and keeps a small Keychain cache.
final class EntitlementBridge: NSObject {
  static let productID = "com.modernlife.catholicPrayer.complete"
  /// 1.3.0: auto-renewing monthly subscription, separate from the lifetime unlock.
  static let monthlyProductID = "com.modernlife.catholicPrayer.complete.monthly"
  /// 1.2.5: the 7-day free trial, a non-consumable at Price Tier 0
  /// (App Review Guideline 3.1.1). Created in App Store Connect.
  static let trialProductID = "com.modernlife.catholicPrayer.trial7day"

  private let channel: FlutterMethodChannel
  private var updates: Task<Void, Never>?
  private var intents: Task<Void, Never>?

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
    // 1.2.3: Promoted In-App Purchase. When someone taps Prayer Life
    // Complete on the App Store product page, StoreKit hands the app a
    // PurchaseIntent (iOS 16.4+); the app shows the normal purchase sheet.
    if #available(iOS 16.4, *) {
      intents = Task { @MainActor in
        for await intent in PurchaseIntent.intents {
          guard intent.product.id == EntitlementBridge.productID else { continue }
          let outcome = await EntitlementBridge.purchase(product: intent.product)
          channel.invokeMethod("promotedPurchase", arguments: outcome)
          channel.invokeMethod("entitlementsChanged", arguments: nil)
        }
      }
    }
  }

  deinit {
    updates?.cancel()
    intents?.cancel()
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
    case "cacheGetString":
      let key = args?["key"] as? String ?? ""
      result(EntitlementKeychain.getString(key))
    case "cacheSetString":
      let key = args?["key"] as? String ?? ""
      let value = args?["value"] as? String ?? ""
      EntitlementKeychain.setString(key, value)
      result(nil)
    case "trialOwnership":
      Task { @MainActor in
        let info = await EntitlementBridge.trialOwnership()
        result(info)
      }
    case "trialProduct":
      Task { @MainActor in
        let info = await EntitlementBridge.trialProduct()
        result(info)
      }
    case "trialPurchase":
      Task { @MainActor in
        let outcome = await EntitlementBridge.purchaseTrial()
        result(outcome)
      }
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
    case "subscriptionOwnership":
      Task { @MainActor in
        let info = await EntitlementBridge.subscriptionOwnership()
        result(info)
      }
    case "subscriptionProduct":
      Task { @MainActor in
        let info = await EntitlementBridge.subscriptionProduct()
        result(info)
      }
    case "subscriptionPurchase":
      Task { @MainActor in
        let info = await EntitlementBridge.ownership()
        if info["owns"] as? Bool == true {
          result("failed")
          return
        }
        do {
          let products = try await Product.products(for: [EntitlementBridge.monthlyProductID])
          guard let product = products.first,
            product.type == .autoRenewable else {
            result("failed")
            return
          }
          result(await EntitlementBridge.purchase(product: product))
        } catch {
          result("failed")
        }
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

  /// Verified monthly subscription only. Expired, refunded and revoked
  /// subscriptions do not grant access; an App Store billing grace period does.
  static func subscriptionOwnership() async -> [String: Any] {
    var latest: Date?
    for await entitlement in Transaction.currentEntitlements {
      guard case .verified(let transaction) = entitlement,
        transaction.productID == monthlyProductID,
        transaction.revocationDate == nil,
        !transaction.isUpgraded,
        let expiration = transaction.expirationDate
      else { continue }
      var end = expiration
      if expiration <= Date(),
        let status = await transaction.subscriptionStatus,
        status.state == .inGracePeriod,
        case .verified(let renewal) = status.renewalInfo,
        let grace = renewal.gracePeriodExpirationDate
      {
        end = grace
      }
      if end > Date() && (latest == nil || end > latest!) {
        latest = end
      }
    }
    guard let end = latest else { return ["active": false] }
    return [
      "active": true,
      "productId": monthlyProductID,
      "expiresMs": end.timeIntervalSince1970 * 1000,
    ]
  }

  static func subscriptionProduct() async -> [String: Any]? {
    do {
      let products = try await Product.products(for: [monthlyProductID])
      guard let product = products.first else { return nil }
      return ["id": product.id, "displayPrice": product.displayPrice]
    } catch {
      return nil
    }
  }

  /// 1.2.5: whether the free-trial purchase is owned, and the date it was
  /// first bought (the trial counts 7 days from it, so a reinstall or a new
  /// phone cannot restart it), and whether it was verifiably revoked.
  static func trialOwnership() async -> [String: Any] {
    var owns = false
    var purchaseMs: Double?
    for await entitlement in Transaction.currentEntitlements {
      if case .verified(let transaction) = entitlement,
        transaction.productID == trialProductID,
        transaction.revocationDate == nil
      {
        owns = true
        purchaseMs = transaction.originalPurchaseDate.timeIntervalSince1970 * 1000
      }
    }
    var revoked = false
    if let latest = await Transaction.latest(for: trialProductID) {
      if case .verified(let transaction) = latest, transaction.revocationDate != nil {
        revoked = true
      }
    }
    var out: [String: Any] = ["owns": owns, "revoked": revoked]
    if let ms = purchaseMs { out["purchaseDateMs"] = ms }
    return out
  }

  static func trialProduct() async -> [String: Any]? {
    do {
      let products = try await Product.products(for: [trialProductID])
      guard let product = products.first else { return nil }
      return ["id": product.id, "displayPrice": product.displayPrice]
    } catch {
      return nil
    }
  }

  @MainActor
  static func purchaseTrial() async -> String {
    do {
      let products = try await Product.products(for: [trialProductID])
      guard let product = products.first else { return "failed" }
      return await purchase(product: product)
    } catch {
      return "failed"
    }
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
      return await purchase(product: product)
    } catch {
      return "failed"
    }
  }

  /// Buys [product] (from the app's own sheet or a Promoted In-App
  /// Purchase) and reports "success", "pending", "cancelled" or "failed".
  @MainActor
  static func purchase(product: Product) async -> String {
    do {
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

  /// 1.2.5: small string values (the free-trial dates), in the same
  /// Keychain service, so a reinstall does not reset them.
  static func getString(_ key: String) -> String? {
    var query = baseQuery(key)
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    guard status == errSecSuccess, let data = item as? Data else { return nil }
    return String(data: data, encoding: .utf8)
  }

  static func setString(_ key: String, _ value: String) {
    let query = baseQuery(key)
    SecItemDelete(query as CFDictionary)
    var add = query
    add[kSecValueData as String] = Data(value.utf8)
    add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
    SecItemAdd(add as CFDictionary, nil)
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
/// Dart (lib/data/watch_sync.dart) builds the payload; [WatchSyncHub] passes
/// it to the paired watch. Device to device only; nothing is sent to a
/// server. UNTESTED on a real watch.
final class WatchBridge: NSObject {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "prayerlife/watch", binaryMessenger: messenger)
    super.init()
    WatchSyncHub.shared.activate()
    channel.setMethodCallHandler { call, result in
      guard call.method == "update" else {
        result(FlutterMethodNotImplemented)
        return
      }
      if let payload = call.arguments as? [String: Any],
        let safe = WatchSyncHub.plistSafe(payload) as? [String: Any]
      {
        WatchSyncHub.shared.update(safe)
      }
      result(nil)
    }
  }
}

/// 1.2.6: one WCSession delegate for the app's whole life. Keeps the last
/// payload on the phone, sends it with updateApplicationContext (only the
/// latest copy is kept and the watch gets it in the background), falls back
/// to transferUserInfo, and resends it when the watch asks or is (re)paired,
/// even if Flutter is not running (background launch).
final class WatchSyncHub: NSObject, WCSessionDelegate {
  static let shared = WatchSyncHub()
  private static let storageKey = "prayerlife.watch.lastPayload.v1"
  private let queue = DispatchQueue(label: "prayerlife.watch.sync")

  func activate() {
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    if session.delegate !== self { session.delegate = self }
    if session.activationState != .activated { session.activate() }
  }

  func update(_ payload: [String: Any]) {
    guard !payload.isEmpty else { return }
    queue.async {
      if let data = try? PropertyListSerialization.data(
        fromPropertyList: payload, format: .binary, options: 0)
      {
        UserDefaults.standard.set(data, forKey: Self.storageKey)
      }
      self.sendSaved(force: false)
    }
  }

  private func saved() -> [String: Any]? {
    guard let data = UserDefaults.standard.data(forKey: Self.storageKey) else { return nil }
    return (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil))
      as? [String: Any]
  }

  /// Must run on [queue].
  private func sendSaved(force: Bool) {
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    guard session.activationState == .activated else {
      activate()  // activationDidComplete sends it
      return
    }
    guard session.isPaired, session.isWatchAppInstalled, let payload = saved() else { return }
    if !force, (session.applicationContext as NSDictionary).isEqual(to: payload) { return }
    do {
      try session.updateApplicationContext(payload)
    } catch {
      // Fallback: queued delivery. Only the newest copy is kept queued.
      for transfer in session.outstandingUserInfoTransfers where transfer.userInfo["schema"] != nil {
        transfer.cancel()
      }
      session.transferUserInfo(payload)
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

  func session(
    _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    guard activationState == .activated else { return }
    queue.async { self.sendSaved(force: false) }
  }

  func sessionWatchStateDidChange(_ session: WCSession) {
    queue.async { self.sendSaved(force: false) }
  }

  /// The watch asks for the latest copy (watch app opened, or stale data).
  func session(
    _ session: WCSession, didReceiveMessage message: [String: Any],
    replyHandler: @escaping ([String: Any]) -> Void
  ) {
    queue.async {
      self.sendSaved(force: true)
      replyHandler(["ok": true])
    }
  }

  func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
    queue.async { self.sendSaved(force: true) }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    // The user switched watches; activate again for the new one.
    WCSession.default.activate()
  }
}

/// 1.2.6: the home-screen widget's prayer (channel "prayerlife/widget").
/// Dart (lib/data/widget_sync.dart) builds a small JSON; it is kept in a
/// Keychain item in the team's shared access group, which the widget reads,
/// and WidgetKit is asked to reload. No App Group is needed.
final class WidgetBridge: NSObject {
  static let accessGroup = "S9T6GF59C6.com.modernlife.catholicPrayer.shared"
  static let service = "com.modernlife.catholicPrayer.widget"
  static let account = "payload.v1"
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "prayerlife/widget", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { call, result in
      guard call.method == "update", let json = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      if WidgetBridge.write(Data(json.utf8)) {
        WidgetCenter.shared.reloadAllTimelines()
      }
      result(nil)
    }
  }

  private static func baseQuery() -> [String: Any] {
    return [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecAttrAccessGroup as String: accessGroup,
    ]
  }

  /// True when the stored value changed.
  static func write(_ data: Data) -> Bool {
    var read = baseQuery()
    read[kSecReturnData as String] = true
    read[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    if SecItemCopyMatching(read as CFDictionary, &item) == errSecSuccess,
      let old = item as? Data, old == data
    {
      return false
    }
    SecItemDelete(baseQuery() as CFDictionary)
    var add = baseQuery()
    add[kSecValueData as String] = data
    add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
    return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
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

/// Native App Store product sheet for Settings cross-links
/// (channel "prayerlife/store", method "showProduct" with an App Store id).
/// Only the Catholic apps from Modern Life Studio may be shown. If the sheet
/// cannot be loaded, Dart falls back to opening the App Store link.
final class StoreProductBridge: NSObject, SKStoreProductViewControllerDelegate {
  static let allowedIDs: Set<String> = ["6846537971", "6846736972", "6827214727"]

  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "prayerlife/store", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let bridge = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      bridge.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "showProduct" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let args = call.arguments as? [String: Any],
          let id = args["id"] as? String,
          StoreProductBridge.allowedIDs.contains(id),
          let item = Int64(id) else {
      result(false)
      return
    }
    DispatchQueue.main.async {
      guard let top = StoreProductBridge.topViewController() else {
        result(false)
        return
      }
      let sheet = SKStoreProductViewController()
      sheet.delegate = self
      sheet.loadProduct(withParameters: [SKStoreProductParameterITunesItemIdentifier: NSNumber(value: item)]) { loaded, _ in
        DispatchQueue.main.async {
          guard loaded, top.presentedViewController == nil else {
            result(false)
            return
          }
          top.present(sheet, animated: true) {
            result(true)
          }
        }
      }
    }
  }

  func productViewControllerDidFinish(_ viewController: SKStoreProductViewController) {
    viewController.dismiss(animated: true)
  }

  @MainActor
  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    let window = scene?.windows.first { $0.isKeyWindow } ?? scene?.windows.first
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}

/// Lock-screen and Control Centre controls for guided audio (channel
/// "prayerlife/guided_audio"). Playback itself is done by just_audio; this
/// only shows what is playing and passes play, pause, next and previous
/// back to Dart.
final class GuidedAudioBridge: NSObject {
  private let channel: FlutterMethodChannel
  private var commandsAdded = false

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "prayerlife/guided_audio", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let bridge = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      switch call.method {
      case "update":
        let args = call.arguments as? [String: Any] ?? [:]
        bridge.update(
          title: args["title"] as? String ?? "",
          subtitle: args["subtitle"] as? String ?? "",
          playing: args["playing"] as? Bool ?? false)
        result(nil)
      case "clear":
        bridge.clear()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func update(title: String, subtitle: String, playing: Bool) {
    addCommands()
    var info = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
    info[MPMediaItemPropertyTitle] = title
    info[MPMediaItemPropertyArtist] = subtitle
    info[MPNowPlayingInfoPropertyPlaybackRate] = playing ? 1.0 : 0.0
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    UIApplication.shared.beginReceivingRemoteControlEvents()
  }

  private func clear() {
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    removeCommands()
  }

  private func send(_ command: String) -> MPRemoteCommandHandlerStatus {
    DispatchQueue.main.async { [weak self] in
      self?.channel.invokeMethod("command", arguments: command)
    }
    return .success
  }

  private func addCommands() {
    if commandsAdded { return }
    commandsAdded = true
    let c = MPRemoteCommandCenter.shared()
    c.playCommand.isEnabled = true
    c.pauseCommand.isEnabled = true
    c.togglePlayPauseCommand.isEnabled = true
    c.nextTrackCommand.isEnabled = true
    c.previousTrackCommand.isEnabled = true
    c.playCommand.addTarget { [weak self] _ in self?.send("play") ?? .commandFailed }
    c.pauseCommand.addTarget { [weak self] _ in self?.send("pause") ?? .commandFailed }
    c.togglePlayPauseCommand.addTarget { [weak self] _ in self?.send("toggle") ?? .commandFailed }
    c.nextTrackCommand.addTarget { [weak self] _ in self?.send("next") ?? .commandFailed }
    c.previousTrackCommand.addTarget { [weak self] _ in self?.send("previous") ?? .commandFailed }
  }

  private func removeCommands() {
    if !commandsAdded { return }
    commandsAdded = false
    let c = MPRemoteCommandCenter.shared()
    for command in [c.playCommand, c.pauseCommand, c.togglePlayPauseCommand, c.nextTrackCommand, c.previousTrackCommand] {
      command.removeTarget(nil)
    }
  }
}
