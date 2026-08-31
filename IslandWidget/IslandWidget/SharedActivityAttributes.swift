//
//  SharedActivityAttributes.swift
//  IslandWidget
//
//  Shared between the main app and the widget extension.
//

import ActivityKit

struct IslandWidgetExtensionAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var swordActive: Bool
        var petalsVisible: Bool
    }

    var name: String
}
