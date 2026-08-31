//
//  IslandWidgetExtensionBundle.swift
//  IslandWidgetExtension
//
//  Created by Musa Ibraheem Burke on 30/08/2026.
//

import WidgetKit
import SwiftUI

@main
struct IslandWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        IslandWidgetExtension()
        IslandWidgetExtensionControl()
        IslandWidgetExtensionLiveActivity()
    }
}
