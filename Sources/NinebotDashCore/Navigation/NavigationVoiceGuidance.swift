// SPDX-License-Identifier: GPL-3.0-only

import Foundation

/// Consumes the same maneuver and route progress as the navigation HUD.
public struct NavigationVoiceGuidance: Sendable {
    private var routeRevision: Int?
    private var stepIndex = -1
    private var announcedAdvance = false
    private var announcedTurn = false
    private var wasRerouting = false

    public init() {}

    public mutating func nextPrompt(for hud: NavigationHUDState) -> String? {
        guard !hud.isDemoRoute else { return nil }

        if hud.status == .rerouting {
            guard !wasRerouting else { return nil }
            wasRerouting = true
            return "正在重新规划路线"
        }
        guard hud.status == .navigating, let step = hud.voiceStepIndex else { return nil }
        wasRerouting = false

        var routePrompt: String?
        if routeRevision != hud.voiceRouteRevision {
            routePrompt = routeRevision == nil ? "导航开始" : "路线已更新"
            routeRevision = hud.voiceRouteRevision
            stepIndex = -1
        }
        guard step >= stepIndex else { return nil }
        if step > stepIndex {
            stepIndex = step
            announcedAdvance = false
            announcedTurn = false
        }

        let distance = hud.nextTurnDistanceMeters
        guard let action = Self.spokenAction(hud.maneuver), distance.isFinite, distance >= 0 else {
            return routePrompt
        }
        let turnPrompt: String
        if distance <= 30, !announcedTurn {
            announcedAdvance = true
            announcedTurn = true
            turnPrompt = "即将\(action)"
        } else if distance <= 120, !announcedAdvance {
            announcedAdvance = true
            let meters = Int((distance / 10).rounded()) * 10
            turnPrompt = "前方\(meters)米，\(action)"
        } else {
            return routePrompt
        }
        return routePrompt.map { "\($0)。\(turnPrompt)" } ?? turnPrompt
    }

    private static func spokenAction(_ maneuver: NavigationManeuver) -> String? {
        switch maneuver {
        case .straight, .unknown: return nil
        case .slightLeft: return "向左前方行驶"
        case .slightRight: return "向右前方行驶"
        case .roundabout: return "进入环岛"
        case .arrive: return "到达目的地"
        default: return maneuver.shortChineseAction
        }
    }
}
