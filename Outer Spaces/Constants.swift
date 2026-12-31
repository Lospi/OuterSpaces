//
//  Constants.swift
//  Outer Spaces
//
//  Created by Sasindu Jayasinghe on 7/11/21.
//

import Foundation

enum Constants {
    static var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
            || NSClassFromString("XCTestCase") != nil
    }


    enum AppInfo {
        static var displayName: String {
            Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Outer Spaces"
        }

        #if DEBUG
        static let supportsUpdates = false
        #else
        static let supportsUpdates = true
        #endif

        static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        static let repo = URL(string: "https://github.com/Lospi/OuterSpaces")!
        static let website = URL(string: "https://github.com/Lospi/OuterSpaces")!
    }

    enum StorageKeys {
        static let defaultPresetID = "DefaultPresetID"
        static let focusPresets = "FocusPresets"
        static let availableSpaces = "AvailableSpaces"
        #if DEBUG
        static let suiteName = "dev.Lospi.OuterSpaces.Development"
        #else
        static let suiteName = "dev.Lospi.OuterSpaces"
        #endif
    }
}
