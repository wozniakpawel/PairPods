//
//  TestDefaults.swift
//  PairPodsTests
//

import Foundation

/// A fresh, isolated `UserDefaults` per test.
///
/// Swift Testing runs suites in parallel, and `AudioDeviceManager` persists device
/// exclusions and device order while `AudioSharingManager` persists the reconnect
/// timeout. Sharing `.standard` across concurrent tests meant one test's exclusions
/// could drop another test's selection below two devices, which is what made the
/// reconnect tests fail intermittently, and reliably so under the sanitizers, where the
/// timing shifts.
///
/// The store lives in memory only. A real suite per test left a
/// `PairPodsTests.<uuid>.plist` in `~/Library/Preferences` for every test that wrote a
/// value, and deleting them afterwards does not hold: the preferences daemon writes
/// its cached copy back a few seconds after the test process has gone.
enum TestDefaults {
    static func make() -> UserDefaults {
        InMemoryDefaults(unusedSuite: "PairPodsTests.InMemory") ?? .standard
    }
}

/// `UserDefaults` backed by a dictionary, so nothing reaches the preferences daemon.
private final class InMemoryDefaults: UserDefaults, @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [String: Any] = [:]

    /// The suite name is never written to: every read and write is overridden below.
    init?(unusedSuite name: String) {
        super.init(suiteName: name)
    }

    private func value(_ key: String) -> Any? {
        lock.lock()
        defer { lock.unlock() }
        return storage[key]
    }

    private func store(_ value: Any?, _ key: String) {
        lock.lock()
        storage[key] = value
        lock.unlock()
    }

    override func object(forKey defaultName: String) -> Any? { value(defaultName) }
    override func set(_ value: Any?, forKey defaultName: String) { store(value, defaultName) }
    override func removeObject(forKey defaultName: String) { store(nil, defaultName) }

    override func set(_ value: Int, forKey defaultName: String) { store(value, defaultName) }
    override func set(_ value: Float, forKey defaultName: String) { store(value, defaultName) }
    override func set(_ value: Double, forKey defaultName: String) { store(value, defaultName) }
    override func set(_ value: Bool, forKey defaultName: String) { store(value, defaultName) }

    override func string(forKey defaultName: String) -> String? { value(defaultName) as? String }
    override func array(forKey defaultName: String) -> [Any]? { value(defaultName) as? [Any] }
    override func stringArray(forKey defaultName: String) -> [String]? { value(defaultName) as? [String] }
    override func dictionary(forKey defaultName: String) -> [String: Any]? { value(defaultName) as? [String: Any] }
    override func data(forKey defaultName: String) -> Data? { value(defaultName) as? Data }
    override func integer(forKey defaultName: String) -> Int { (value(defaultName) as? NSNumber)?.intValue ?? 0 }
    override func float(forKey defaultName: String) -> Float { (value(defaultName) as? NSNumber)?.floatValue ?? 0 }
    override func double(forKey defaultName: String) -> Double { (value(defaultName) as? NSNumber)?.doubleValue ?? 0 }
    override func bool(forKey defaultName: String) -> Bool { (value(defaultName) as? NSNumber)?.boolValue ?? false }
}
