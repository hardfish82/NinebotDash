// SPDX-License-Identifier: GPL-3.0-only

package com.zyfzsi.ninebotdash.core.navigation

import kotlin.math.roundToInt

/** Consumes the same maneuver and route progress as the navigation HUD. */
class NavigationVoiceGuidance {
    private var routeRevision: Int? = null
    private var stepIndex = -1
    private var announcedAdvance = false
    private var announcedTurn = false
    private var wasRerouting = false

    fun nextPrompt(hud: NavigationHUDState): String? {
        if (hud.isDemoRoute) return null

        if (hud.status == NavigationStatus.REROUTING) {
            if (wasRerouting) return null
            wasRerouting = true
            return "正在重新规划路线"
        }
        if (hud.status != NavigationStatus.NAVIGATING) return null
        val step = hud.voiceStepIndex ?: return null
        wasRerouting = false

        var routePrompt: String? = null
        if (routeRevision != hud.voiceRouteRevision) {
            routePrompt = if (routeRevision == null) "导航开始" else "路线已更新"
            routeRevision = hud.voiceRouteRevision
            stepIndex = -1
        }
        if (step < stepIndex) return null
        if (step > stepIndex) {
            stepIndex = step
            announcedAdvance = false
            announcedTurn = false
        }

        val distance = hud.nextTurnDistanceMeters
        val action = spokenAction(hud.maneuver)
        if (action == null || !distance.isFinite() || distance < 0) return routePrompt

        val turnPrompt = when {
            distance <= 30 && !announcedTurn -> {
                announcedAdvance = true
                announcedTurn = true
                "即将$action"
            }
            distance <= 120 && !announcedAdvance -> {
                announcedAdvance = true
                val meters = (distance / 10).roundToInt() * 10
                "前方${meters}米，$action"
            }
            else -> return routePrompt
        }
        return routePrompt?.let { "$it。$turnPrompt" } ?: turnPrompt
    }

    private fun spokenAction(maneuver: NavigationManeuver): String? = when (maneuver) {
        NavigationManeuver.STRAIGHT, NavigationManeuver.UNKNOWN -> null
        NavigationManeuver.SLIGHT_LEFT -> "向左前方行驶"
        NavigationManeuver.SLIGHT_RIGHT -> "向右前方行驶"
        NavigationManeuver.ROUNDABOUT -> "进入环岛"
        NavigationManeuver.ARRIVE -> "到达目的地"
        else -> maneuver.shortChineseAction
    }
}
