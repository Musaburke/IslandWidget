//
//  IslandWidgetExtensionLiveActivity.swift
//  IslandWidgetExtension
//
//  Created by Musa Ibraheem Burke on 30/08/2026.
//

import ActivityKit
import WidgetKit
import SwiftUI

// Torii gate image, cropped tighter for the small compact/minimal slots
struct ToriiGateImage: View {
    enum Style { case compact, expanded, minimal }
    var style: Style = .expanded

    var body: some View {
        switch style {
        case .expanded:
            Image("torii_icon")
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 42)   // bumped up from 38x28 — more presence in the expanded island

        case .compact:
            Image("torii_icon")
                .resizable()
                .scaledToFit()                  // was .fill + .clipped() — fill was cropping the gate
                .frame(width: 27, height: 27)   // nudged up slightly from 24x24

        case .minimal:
            Image("torii_icon")
                .resizable()
                .scaledToFit()                  // was .fill + .clipped() — same cropping issue as compact
                .frame(width: 22, height: 22)
        }
    }
}

// Katana blade with an optional animated shine sweep across it
struct KatanaImage: View {
    enum Style { case compact, expanded, minimal, square, lockScreen }
    var style: Style = .expanded
    var shining: Bool = false

    @State private var shinePhase: CGFloat = 0

    private var frameSize: (width: CGFloat, height: CGFloat) {
        switch style {
        case .expanded, .minimal: return (150, 26)   // same as expanded — bigger, more horizontal, better color
        case .compact: return (40, 16)   // was 46x20 — smaller so it fits the slot with room to spare
        case .square: return (34, 34)    // compact square icon — for space-constrained rows like the lock screen
        case .lockScreen: return (70, 30)   // independent from .compact — adjust freely without affecting the Dynamic Island
        }
    }

    private var imageName: String {
        return "katana_icon"  // wide, horizontal blade — used everywhere now for consistent color/visibility
    }

    private var bladeTiltDegrees: Double {
        // matches the shallow diagonal of the wide blade art
        -6
    }

    var body: some View {
        let size = frameSize

        if style == .square {
            // Wide blade art doesn't fit a square as-is — oversize it, rotate
            // diagonally, then clip to a rounded square so it reads as a
            // compact badge rather than a thin sliver.
            ZStack {
                Image(imageName)
                    .renderingMode(.original)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width * 1.8, height: size.height * 1.8)
                    .rotationEffect(.degrees(45))
                    .frame(width: size.width, height: size.height)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                if shining {
                    GeometryReader { geo in
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.85), .pink.opacity(0.5), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .blur(radius: 1.2)
                        .offset(x: shinePhase * geo.size.width * 1.6 - geo.size.width * 0.3)
                    }
                    .frame(width: size.width, height: size.height)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .frame(width: size.width, height: size.height)
            .onChange(of: shining) { _, newValue in
                if newValue {
                    shinePhase = 0
                    withAnimation(.easeInOut(duration: 1.1)) {
                        shinePhase = 1
                    }
                }
            }
        } else {
            ZStack {
                Image(imageName)
                    .renderingMode(.original)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size.width, height: size.height)

                if shining {
                    GeometryReader { geo in
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.85), .pink.opacity(0.5), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .rotationEffect(.degrees(bladeTiltDegrees))
                        .frame(width: geo.size.width * 0.9)
                        .blur(radius: 1.2)
                        .offset(x: shinePhase * geo.size.width * 1.6 - geo.size.width * 0.3)
                    }
                    .mask(
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: size.width, height: size.height)
                    )
                    .frame(width: size.width, height: size.height)
                }
            }
            .frame(width: size.width, height: size.height)
            .onChange(of: shining) { _, newValue in
                if newValue {
                    shinePhase = 0
                    withAnimation(.easeInOut(duration: 1.1)) {
                        shinePhase = 1
                    }
                }
            }
        }
    }
}

// A single cherry blossom petal shape (soft teardrop, not a plain ellipse)
struct PetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w / 2, y: 0))
        path.addCurve(
            to: CGPoint(x: w / 2, y: h),
            control1: CGPoint(x: w, y: h * 0.15),
            control2: CGPoint(x: w * 0.75, y: h * 0.85)
        )
        path.addCurve(
            to: CGPoint(x: w / 2, y: 0),
            control1: CGPoint(x: w * 0.25, y: h * 0.85),
            control2: CGPoint(x: 0, y: h * 0.15)
        )
        return path
    }
}

// MARK: - Petal flight, driven by PhaseAnimator (same pattern as FlowerAnimation:
// each petal is its own small phase-animated view with per-phase easing/delay)

/// One petal's position/rotation/opacity at each of 4 flight phases:
/// resting on the branch, two mid-flight points swaying in opposite
/// directions (so the path curves instead of a straight diagonal), and
/// a faded-out end point once the wind has carried it away.
private struct PetalConfig {
    let id: Int
    let size: CGFloat
    let positions: [CGPoint]
    let rotations: [Double]
    let opacities: [Double]
    let phaseDurations: [Double]   // duration for the transition INTO phase 1, 2, 3
    let delay: Double

    static func random(id: Int) -> PetalConfig {
        let windDistance = CGFloat.random(in: 90...170)
        let fallDistance = CGFloat.random(in: 20...42)
        let swayWidth = CGFloat.random(in: 14...30)
        let swayDirection: CGFloat = Bool.random() ? 1 : -1
        let spin = Double.random(in: 200...420) * (Bool.random() ? 1 : -1)

        let start = CGPoint(x: CGFloat.random(in: -8...8), y: CGFloat.random(in: -6...4))
        let quarter = CGPoint(
            x: start.x + windDistance * 0.35 + swayWidth * swayDirection,
            y: start.y + fallDistance * 0.2
        )
        let threeQuarter = CGPoint(
            x: start.x + windDistance * 0.75 - swayWidth * swayDirection,
            y: start.y + fallDistance * 0.65
        )
        let end = CGPoint(x: start.x + windDistance, y: start.y + fallDistance)

        return PetalConfig(
            id: id,
            size: CGFloat.random(in: 4...8),
            positions: [start, quarter, threeQuarter, end],
            rotations: [0, spin * 0.3, spin * 0.7, spin],
            opacities: [1, 1, 0.75, 0],
            // slow-ish start (still on the branch), then quicker as the
            // wind catches it, matching gravity's acceleration
            phaseDurations: [0.55, 0.6, 0.55],
            delay: Double.random(in: 0...0.3)
        )
    }
}

private struct PetalFlightView: View {
    let config: PetalConfig
    var trigger: Bool

    var body: some View {
        PhaseAnimator(Array(0...3), trigger: trigger) { phase in
            PetalShape()
                .fill(
                    LinearGradient(
                        colors: [Color.pink.opacity(0.95), Color.pink.opacity(0.55)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: config.size, height: config.size * 1.4)
                .rotationEffect(.degrees(config.rotations[phase]))
                .offset(x: config.positions[phase].x, y: config.positions[phase].y)
                .opacity(trigger ? config.opacities[phase] : 0)
        } animation: { phase in
            switch phase {
            case 1: return .easeIn(duration: config.phaseDurations[0]).delay(config.delay)
            case 2: return .easeInOut(duration: config.phaseDurations[1])
            case 3: return .easeOut(duration: config.phaseDurations[2])
            default: return .linear(duration: 0.01)
            }
        }
    }
}

// A gust of pink petals that scatter left-to-right, each with its own
// randomized wind/sway/spin so the group reads as blown rather than dropped
struct PetalDriftView: View {
    var visible: Bool

    private let petals: [PetalConfig] = (0..<12).map { PetalConfig.random(id: $0) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(petals, id: \.id) { config in
                PetalFlightView(config: config, trigger: visible)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

struct IslandWidgetExtensionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandWidgetExtensionAttributes.self) { context in
            // Lock screen/banner UI — day/date on the left, square katana on the right.
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Date.now, format: .dateTime.weekday(.wide))
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(Date.now, format: .dateTime.month(.abbreviated).day())
                        .font(.caption)
                        .foregroundColor(.pink)
                }
                Spacer()
                KatanaImage(style: .lockScreen, shining: context.state.swordActive)
            }
            .padding()
            .activityBackgroundTint(Color.black)
            .activitySystemActionForegroundColor(Color.pink)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack {
                        Spacer(minLength: 0)
                        ToriiGateImage(style: .expanded)
                    }
                    .padding(.top, 2)
                    .padding(.leading, 6)   // was 16 — reduced so it doesn't get clipped by the island's rounded edge
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack {
                        Spacer(minLength: 0)
                        KatanaImage(style: .expanded, shining: context.state.swordActive)
                            .offset(y: -3)   // nudged up slightly
                    }
                    .padding(.top, 2)
                    .padding(.trailing, 2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ZStack {
                        PetalDriftView(visible: context.state.petalsVisible)
                        Text("The blade stirs...")
                            .font(.caption2)
                            .foregroundColor(.pink)
                            .opacity(context.state.swordActive ? 1 : 0)
                    }
                }
            } compactLeading: {
                ToriiGateImage(style: .compact)   // removed .padding(.leading, 4) — was eating into the already-tight compact budget
            } compactTrailing: {
                KatanaImage(style: .compact, shining: context.state.swordActive)
                    .offset(y: 2)   // nudged down slightly to sit a touch lower
            } minimal: {
                KatanaImage(style: .minimal, shining: context.state.swordActive)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension IslandWidgetExtensionAttributes {
    fileprivate static var preview: IslandWidgetExtensionAttributes {
        IslandWidgetExtensionAttributes(name: "World")
    }
}

extension IslandWidgetExtensionAttributes.ContentState {
    fileprivate static var resting: IslandWidgetExtensionAttributes.ContentState {
        IslandWidgetExtensionAttributes.ContentState(swordActive: false, petalsVisible: false)
    }

    fileprivate static var active: IslandWidgetExtensionAttributes.ContentState {
        IslandWidgetExtensionAttributes.ContentState(swordActive: true, petalsVisible: true)
    }
}

#Preview("Notification", as: .content, using: IslandWidgetExtensionAttributes.preview) {
   IslandWidgetExtensionLiveActivity()
} contentStates: {
    IslandWidgetExtensionAttributes.ContentState.resting
    IslandWidgetExtensionAttributes.ContentState.active
}
