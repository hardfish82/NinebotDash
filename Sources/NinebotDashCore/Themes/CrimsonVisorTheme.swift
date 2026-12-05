// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).

import Foundation

// @ninebot-theme
// id: crimsonvisor
// tier: official
// order: 140
// name: JARVIS 目镜
// shortTag: 头盔第一视角 HUD
// subtitle: 赤金装甲内框 · 反应堆功率仪 · 导航优先
// description: 从装甲头盔内向外看的第一视角 HUD。巡航时以赤金内框、分段速度环、飞行装甲全身模型和反应堆功率仪呈现遥测，开启导航后地图与转向指引占据主要视野，车速环缩入侧栏。
// author: NinebotDash
// appearance: dark
// brands: all
// screens: all
// tags: navigation, scifi
// entry: drawCrimsonVisorTheme
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true

private let visorArmor = rgba(115.0, 25.0, 38.0)
private let visorArmorEdge = rgba(204.0, 58.0, 64.0)
private let visorGoldEdge = rgba(229.0, 166.0, 76.0)
private let visorGoldReadout = rgba(255.0, 219.0, 145.0)

private let visorPalette = DashThemePalette(
    isDark: true,
    bgPrimary: rgba(0.0, 0.0, 0.0),
    surfaceFill: rgba(9.0, 24.0, 32.0),
    surfaceStroke: rgba(38.0, 111.0, 137.0),
    trackFill: rgba(24.0, 69.0, 86.0),
    textPrimary: rgba(232.0, 250.0, 255.0),
    textSecondary: rgba(155.0, 208.0, 223.0),
    textMuted: rgba(106.0, 160.0, 177.0),
    accentPrimary: rgba(122.0, 229.0, 255.0),
    accentSecondary: rgba(119.0, 190.0, 216.0),
    accentWarn: rgba(255.0, 192.0, 74.0),
    accentDanger: rgba(255.0, 86.0, 94.0),
    accentRegen: rgba(92.0, 230.0, 172.0)
)

private func drawVisorScale(
    canvas: DashCanvas, cx: Double, cy: Double, radius: Double,
    progress: Double, warning: Bool
) {
    let pal = visorPalette
    canvas.drawArc(cx: cx, cy: cy, radius: radius * 1.095, startDeg: 146.0, endDeg: 255.0,
                   color: visorArmorEdge, lineWidth: radius * 0.051, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: radius * 1.095, startDeg: 277.0, endDeg: 395.0,
                   color: visorGoldEdge, lineWidth: radius * 0.035, cap: DashLineCap.butt)
    let active = warning ? pal.accentDanger : visorGoldReadout
    canvas.drawArc(cx: cx, cy: cy, radius: radius, startDeg: 140.0, endDeg: 400.0,
                   color: visorArmor, lineWidth: radius * 0.045, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: radius * 0.86, startDeg: 135.0, endDeg: 225.0,
                   color: visorArmorEdge, lineWidth: radius * 0.015, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: radius * 0.86, startDeg: 267.0, endDeg: 365.0,
                   color: visorGoldEdge, lineWidth: radius * 0.024, cap: DashLineCap.butt)
    for segment in 0...20 {
        let start = 140.0 + toDouble(segment) * 13.0
        let lit = toDouble(segment) / 21.0 < progress
        let major = segment % 5 == 0
        canvas.drawArc(cx: cx, cy: cy, radius: radius, startDeg: start, endDeg: start + 8.0,
                       color: lit ? active : visorArmorEdge,
                       lineWidth: radius * (major ? 0.087 : 0.058), cap: DashLineCap.butt)
    }
}

private func drawVisorHeading(canvas: DashCanvas, ctx: DashThemeContext, cx: Double, cy: Double, radius: Double) {
    let pal = visorPalette
    let heading = ctx.s.headingDegrees
    let north = (-heading - 90.0) * DASH_PI / 180.0
    canvas.drawArc(cx: cx, cy: cy, radius: radius, startDeg: 12.0, endDeg: 165.0,
                   color: pal.surfaceStroke, lineWidth: radius * 0.025, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: radius, startDeg: 191.0, endDeg: 347.0,
                   color: pal.accentPrimary, lineWidth: radius * 0.024, cap: DashLineCap.butt)
    for tick in 0...23 {
        let angle = toDouble(tick) * DASH_PI / 12.0
        let inset = tick % 6 == 0 ? 0.77 : 0.88
        let dx = dCos(angle) * radius
        let dy = dSin(angle) * radius
        canvas.drawLine(x1: cx + dx * inset, y1: cy + dy * inset, x2: cx + dx, y2: cy + dy,
                        color: pal.surfaceStroke, width: radius * 0.022, cap: DashLineCap.butt)
    }
    canvas.fillCircle(cx: cx + dCos(north) * radius, cy: cy + dSin(north) * radius,
                      radius: radius * 0.065, color: pal.accentPrimary)
    canvas.drawText(text: "\(roundInt(heading))°", x: cx, y: cy, size: radius * 0.51,
                    weight: DashFontWeight.bold, color: visorGoldReadout, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "航向", x: cx, y: cy + radius * 0.39, size: mSp(ctx.metrics, 13.0),
                    weight: DashFontWeight.bold, color: pal.textMuted, align: DashTextAlign.center)
}

private func drawVisorEdge(canvas: DashCanvas, ctx: DashThemeContext, rect: DashRect, mirrored: Bool) {
    let pal = visorPalette
    let x = mirrored ? rect.maxX : rect.minX
    let direction = mirrored ? -1.0 : 1.0
    let span = rect.width * direction
    let y = rect.minY + rect.height * 0.035
    let edge = DashPath()
    edge.moveTo(x + span * 0.025, y + rect.height * 0.48)
    edge.lineTo(x + span * 0.025, y + rect.height * 0.16)
    edge.lineTo(x + span * 0.088, y)
    edge.lineTo(x + span * 0.22, y)
    edge.lineTo(x + span * 0.26, y + rect.height * 0.042)
    edge.lineTo(x + span * 0.335, y + rect.height * 0.042)
    let armor = DashPath()
    armor.moveTo(x + span * 0.014, y + rect.height * 0.61)
    armor.lineTo(x + span * 0.014, y + rect.height * 0.15)
    armor.lineTo(x + span * 0.078, y - rect.height * 0.032)
    armor.lineTo(x + span * 0.23, y - rect.height * 0.032)
    armor.lineTo(x + span * 0.27, y + rect.height * 0.014)
    armor.lineTo(x + span * 0.345, y + rect.height * 0.014)
    armor.lineTo(x + span * 0.318, y + rect.height * 0.047)
    armor.lineTo(x + span * 0.26, y + rect.height * 0.047)
    armor.lineTo(x + span * 0.22, y + rect.height * 0.006)
    armor.lineTo(x + span * 0.088, y + rect.height * 0.006)
    armor.lineTo(x + span * 0.025, y + rect.height * 0.167)
    armor.lineTo(x + span * 0.025, y + rect.height * 0.49)
    armor.close()
    canvas.fillPath(path: armor, color: visorArmor)
    canvas.strokePath(path: armor, color: visorArmorEdge, lineWidth: mLine(ctx.metrics, 1.1),
                      cap: DashLineCap.butt, join: DashLineJoin.bevel, dash: nil)
    canvas.strokePath(path: edge, color: visorGoldEdge, lineWidth: mLine(ctx.metrics, 1.4),
                      cap: DashLineCap.butt, join: DashLineJoin.bevel, dash: nil)
    for tick in 0...7 {
        let tickY = y + rect.height * (0.20 + toDouble(tick) * 0.031)
        let end = tick % 3 == 0 ? 0.054 : 0.041
        canvas.drawLine(x1: x + span * 0.031, y1: tickY, x2: x + span * end, y2: tickY,
                        color: pal.surfaceStroke, width: mLine(ctx.metrics, 1.15), cap: DashLineCap.butt)
    }
}

private func drawVisorBottomEdge(canvas: DashCanvas, ctx: DashThemeContext, work: DashRect, mirrored: Bool) {
    let pal = visorPalette
    let x = mirrored ? work.minX : work.maxX
    let direction = mirrored ? 1.0 : -1.0
    let span = work.width * direction
    let h = work.height * 0.50
    let y = work.maxY - work.height * 0.028

    let edge = DashPath()
    edge.moveTo(x + span * 0.018, y - h * 0.46)
    edge.lineTo(x + span * 0.018, y - h * 0.16)
    edge.lineTo(x + span * 0.068, y)
    edge.lineTo(x + span * 0.21, y)
    edge.lineTo(x + span * 0.25, y - h * 0.042)
    edge.lineTo(x + span * 0.34, y - h * 0.042)

    let armor = DashPath()
    armor.moveTo(x + span * 0.010, y - h * 0.58)
    armor.lineTo(x + span * 0.010, y - h * 0.15)
    armor.lineTo(x + span * 0.060, y + h * 0.032)
    armor.lineTo(x + span * 0.22, y + h * 0.032)
    armor.lineTo(x + span * 0.26, y - h * 0.016)
    armor.lineTo(x + span * 0.35, y - h * 0.016)
    armor.lineTo(x + span * 0.325, y - h * 0.047)
    armor.lineTo(x + span * 0.25, y - h * 0.047)
    armor.lineTo(x + span * 0.21, y - h * 0.006)
    armor.lineTo(x + span * 0.068, y - h * 0.006)
    armor.lineTo(x + span * 0.018, y - h * 0.167)
    armor.lineTo(x + span * 0.018, y - h * 0.47)
    armor.close()

    canvas.fillPath(path: armor, color: visorArmor)
    canvas.strokePath(path: armor, color: visorArmorEdge, lineWidth: mLine(ctx.metrics, 1.1),
                      cap: DashLineCap.butt, join: DashLineJoin.bevel, dash: nil)
    canvas.strokePath(path: edge, color: visorGoldEdge, lineWidth: mLine(ctx.metrics, 1.4),
                      cap: DashLineCap.butt, join: DashLineJoin.bevel, dash: nil)
    for tick in 0...6 {
        let tickY = y - h * (0.19 + toDouble(tick) * 0.032)
        let end = tick % 3 == 0 ? 0.040 : 0.030
        canvas.drawLine(x1: x + span * 0.023, y1: tickY, x2: x + span * end, y2: tickY,
                        color: pal.surfaceStroke, width: mLine(ctx.metrics, 1.15), cap: DashLineCap.butt)
    }
}

private func drawVisorLoad(canvas: DashCanvas, ctx: DashThemeContext, slot: SlotPlacement) {
    let pal = visorPalette
    let rect = slot.rect
    let load = ctx.fx.loadOutFrac - ctx.fx.loadRegenFrac
    let m = ctx.metrics
    let spacing = rect.width * 0.022
    let barY = rect.y + rect.height * 0.61
    let barHeight = rect.height * 0.14
    for side in 0...1 {
        let left = side == 0
        let direction = left ? -1.0 : 1.0
        let strength = dClamp(load * direction, 0.0, 1.0)
        let accent = left ? pal.accentRegen : (ctx.fx.redlineGlow > 0.6 ? pal.accentDanger : visorGoldReadout)
        let trackColor = left ? pal.trackFill : visorArmor
        let labelX = rect.midX + direction * rect.width * 0.325
        let labelY = rect.y + rect.height * 0.32
        let powerLabel = left ? "能量回收" : "电机输出"
        let motionLabel = left ? "减速" : "加速"
        canvas.drawText(text: ctx.signals.hasPower ? powerLabel : motionLabel,
                        x: labelX, y: labelY, size: mSp(m, 15.0), weight: DashFontWeight.bold,
                        color: accent, align: DashTextAlign.center)

        for tick in 0...9 {
            let x = rect.midX + direction * (rect.width * 0.226 + toDouble(tick) * spacing)
            let half = barHeight * (0.36 + toDouble(tick) * 0.049)
            let color = toDouble(tick) / 10.0 < strength ? accent : trackColor
            let segment = DashPath()
            segment.moveTo(x - spacing * 0.35, barY + half)
            segment.lineTo(x + spacing * 0.20, barY + half)
            segment.lineTo(x + spacing * 0.35, barY - half)
            segment.lineTo(x - spacing * 0.20, barY - half)
            segment.close()
            canvas.fillPath(path: segment, color: color)
        }
    }

    let coreY = rect.y + rect.height * 0.25
    let coreRadius = rect.height * 0.23
    let coreColor = load < -0.02 ? pal.accentRegen : pal.accentPrimary
    let pulse = 0.88 + 0.12 * dSin(ctx.fx.ambientPhase * 3.4)
    let activeGlow = 0.55 + 0.45 * dClamp(ctx.fx.loadOutFrac + ctx.fx.speedFrac * 0.45, 0.0, 1.0)

    // 1. Outer ambient plasma bleed around the recessed housing
    canvas.drawRadialGlow(
        cx: rect.midX,
        cy: coreY,
        radius: coreRadius * 1.95,
        innerColor: withAlpha(coreColor, 0.36 * activeGlow * pulse),
        outerColor: withAlpha(coreColor, 0.0)
    )

    // 2. Machined recessed armor socket (outer chamfered rim + deep sunken cavity)
    canvas.fillCircle(cx: rect.midX, cy: coreY, radius: coreRadius * 1.28, color: rgba(24.0, 28.0, 36.0))
    canvas.drawArc(cx: rect.midX, cy: coreY, radius: coreRadius * 1.28, startDeg: 135.0, endDeg: 315.0,
                   color: rgba(4.0, 6.0, 10.0, 0.92), lineWidth: mLine(m, 2.2), cap: DashLineCap.butt)
    canvas.drawArc(cx: rect.midX, cy: coreY, radius: coreRadius * 1.28, startDeg: 315.0, endDeg: 495.0,
                   color: withAlpha(visorGoldEdge, 0.72), lineWidth: mLine(m, 1.6), cap: DashLineCap.butt)

    // Deep sunken well gradient (dark rim -> plasma glow cavity -> hot white-cyan center)
    canvas.drawRadialGradient(
        cx: rect.midX,
        cy: coreY,
        radius: coreRadius * 1.14,
        colors: [
            rgba(242.0, 252.0, 255.0, 0.92 * activeGlow),
            withAlpha(coreColor, 0.72 * activeGlow),
            rgba(7.0, 20.0, 32.0, 0.96),
            rgba(2.0, 5.0, 10.0, 0.99)
        ],
        locations: [0.0, 0.34, 0.76, 1.0]
    )

    // 3. Recessed inner bevel shadow (top-left deep shadow, bottom-right metallic catch-light)
    canvas.drawArc(cx: rect.midX, cy: coreY, radius: coreRadius * 1.11, startDeg: 145.0, endDeg: 325.0,
                   color: rgba(0.0, 0.0, 0.0, 0.85), lineWidth: mLine(m, 2.6), cap: DashLineCap.butt)
    canvas.drawArc(cx: rect.midX, cy: coreY, radius: coreRadius * 1.11, startDeg: 325.0, endDeg: 505.0,
                   color: withAlpha(coreColor, 0.42), lineWidth: mLine(m, 1.4), cap: DashLineCap.butt)

    // 4. 6 machined induction coils recessed inside the reactor ring
    for segment in 0...5 {
        let start = 8.0 + toDouble(segment) * 60.0
        canvas.drawArc(cx: rect.midX, cy: coreY, radius: coreRadius * 0.95,
                       startDeg: start, endDeg: start + 42.0,
                       color: rgba(14.0, 22.0, 30.0), lineWidth: mLine(m, 5.2), cap: DashLineCap.butt)
        canvas.drawArc(cx: rect.midX, cy: coreY, radius: coreRadius * 0.95,
                       startDeg: start + 3.0, endDeg: start + 39.0,
                       color: withAlpha(coreColor, 0.88 * pulse), lineWidth: mLine(m, 2.6), cap: DashLineCap.butt)
        canvas.drawArc(cx: rect.midX, cy: coreY, radius: coreRadius * 1.04,
                       startDeg: start + 6.0, endDeg: start + 36.0,
                       color: withAlpha(visorGoldEdge, 0.65), lineWidth: mLine(m, 1.0), cap: DashLineCap.butt)
    }

    // 5. Sunken 3D beveled triangular Arc Reactor core (outer recessed frame + luminous inner crystal)
    let outerTri = DashPath()
    outerTri.moveTo(rect.midX, coreY - coreRadius * 0.72)
    outerTri.lineTo(rect.midX + coreRadius * 0.64, coreY + coreRadius * 0.37)
    outerTri.lineTo(rect.midX - coreRadius * 0.64, coreY + coreRadius * 0.37)
    outerTri.close()
    canvas.fillPath(path: outerTri, color: rgba(4.0, 12.0, 20.0, 0.92))
    canvas.strokePath(path: outerTri, color: rgba(0.0, 0.0, 0.0, 0.92), lineWidth: mLine(m, 3.0),
                      cap: DashLineCap.butt, join: DashLineJoin.bevel, dash: nil)
    canvas.strokePath(path: outerTri, color: withAlpha(visorGoldEdge, 0.78), lineWidth: mLine(m, 1.15),
                      cap: DashLineCap.butt, join: DashLineJoin.bevel, dash: nil)

    let innerTri = DashPath()
    innerTri.moveTo(rect.midX, coreY - coreRadius * 0.54)
    innerTri.lineTo(rect.midX + coreRadius * 0.48, coreY + coreRadius * 0.27)
    innerTri.lineTo(rect.midX - coreRadius * 0.48, coreY + coreRadius * 0.27)
    innerTri.close()
    canvas.fillPath(path: innerTri, color: withAlpha(coreColor, 0.62 * activeGlow))
    canvas.strokePath(path: innerTri, color: rgba(244.0, 253.0, 255.0, 0.96), lineWidth: mLine(m, 1.75),
                      cap: DashLineCap.butt, join: DashLineJoin.bevel, dash: nil)
    canvas.drawRadialGlow(
        cx: rect.midX,
        cy: coreY,
        radius: coreRadius * 0.45,
        innerColor: rgba(255.0, 255.0, 255.0, 0.85 * pulse),
        outerColor: withAlpha(coreColor, 0.0)
    )

    let readout = DashRect(x: rect.x, y: rect.y + rect.height * 0.49,
                           width: rect.width, height: rect.height * 0.48)
    drawSharedLoadReadoutWidget(canvas: canvas,
                                slot: SlotPlacement(rect: readout, alpha: slot.alpha, scale: slot.scale * 0.88),
                                ctx: ctx, pal: pal, skew: 0.0, showSubtitle: false)
}

private func drawVisorSuit(canvas: DashCanvas, ctx: DashThemeContext, rect: DashRect) {
    let edge = visorPalette.accentPrimary
    let h = dMin(rect.height * 0.85, rect.width * 1.45)
    let w = h * 2.0 / 3.0
    let x = rect.midX
    let y = rect.minY + (rect.height - h) * 0.50
    let thrust = h * (0.055 + 0.065 * dClamp(ctx.fx.loadOutFrac, 0.0, 1.0))

    canvas.drawRadialGlow(
        cx: x,
        cy: y + h * 0.48,
        radius: h * 0.48,
        innerColor: withAlpha(edge, 0.16),
        outerColor: withAlpha(edge, 0.0)
    )
    canvas.drawArc(cx: x, cy: y + h * 0.42, radius: h * 0.32, startDeg: 188.0, endDeg: 331.0,
                   color: withAlpha(edge, 0.32), lineWidth: h * 0.008, cap: DashLineCap.butt)
    canvas.drawArc(cx: x, cy: y + h * 0.62, radius: h * 0.32, startDeg: 24.0, endDeg: 151.0,
                   color: withAlpha(edge, 0.20), lineWidth: h * 0.007, cap: DashLineCap.butt)

    for boot in 0...1 {
        let nozzleX = x + w * (boot == 0 ? -0.147 : -0.015)
        let nozzleY = y + h * (boot == 0 ? 0.885 : 0.957)
        let plume = DashPath()
        plume.moveTo(nozzleX - h * 0.013, nozzleY)
        plume.lineTo(nozzleX + h * 0.013, nozzleY)
        plume.lineTo(nozzleX - h * 0.008, nozzleY + thrust)
        plume.close()
        canvas.save()
        canvas.clipPath(path: plume, evenOdd: false)
        canvas.fillLinearGradient(
            rect: DashRect(x: nozzleX - h * 0.013, y: nozzleY, width: h * 0.026, height: thrust),
            x1: nozzleX, y1: nozzleY, x2: nozzleX, y2: nozzleY + thrust,
            colors: [visorPalette.textPrimary, withAlpha(edge, 0.67), withAlpha(edge, 0.0)],
            locations: [0.0, 0.29, 1.0]
        )
        canvas.restore()
    }
    canvas.drawImage(name: "crimson_visor_suit", cx: x, cy: y + h * 0.5,
                     width: w, height: h, anchorX: 0.5, anchorY: 0.5,
                     rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 1.0, additive: false)
}

private func drawVisorSpeed(canvas: DashCanvas, ctx: DashThemeContext, rect: DashRect, size: Double) {
    canvas.drawText(
        text: "\(iMax(0, roundInt(ctx.s.speedKmh)))", x: rect.midX, y: rect.midY - size * 0.12,
        size: size, weight: DashFontWeight.heavy, color: visorGoldReadout,
        align: DashTextAlign.center, monoDigits: true
    )
    canvas.drawText(
        text: "km/h", x: rect.midX, y: rect.midY + size * 0.43,
        size: mSp(ctx.metrics, 17.0), weight: DashFontWeight.bold,
        color: visorGoldEdge, align: DashTextAlign.center
    )
}

private func drawVisorDetails(canvas: DashCanvas, ctx: DashThemeContext, rect: DashRect, compact: Bool) {
    let pal = visorPalette
    let m = ctx.metrics
    let clock = formatSingleMetric(kind: MetricKind.clock, ctx: ctx, pal: pal)
    let trip = formatSingleMetric(kind: MetricKind.tripDistance, ctx: ctx, pal: pal)
    let distance = formatSingleMetric(kind: MetricKind.vehicleRange, ctx: ctx, pal: pal)
    let charge = ctx.battery.percent
    let voltage = ctx.battery.voltageText ?? ""
    var battery = voltage
    if let pct = charge {
        battery = "\(pct)%  \(voltage)"
    }
    var rideDistance = "\(trip.value) \(trip.unit)"
    if ctx.s.vehicleRangeKm != nil {
        rideDistance = "续航 \(distance.value) \(distance.unit)"
    }
    let textSize = dMin(mSp(m, 19.0), rect.width * 0.11)
    let lineHeight = rect.height / 3.0
    var rideText = "\(clock.value)   ·   \(rideDistance)"
    if compact {
        rideText = clock.value
    }
    canvas.drawText(
        text: rideText, x: rect.midX, y: rect.y + lineHeight * 0.5,
        size: textSize, weight: DashFontWeight.bold, color: pal.textPrimary,
        align: DashTextAlign.center, monoDigits: true
    )
    canvas.drawText(
        text: battery, x: rect.midX, y: rect.y + lineHeight * 1.5,
        size: textSize, weight: DashFontWeight.bold, color: visorGoldReadout,
        align: DashTextAlign.center, monoDigits: true
    )
    if compact {
        canvas.drawText(
            text: rideDistance, x: rect.midX, y: rect.y + lineHeight * 2.5,
            size: textSize, weight: DashFontWeight.bold, color: visorGoldReadout,
            align: DashTextAlign.center, monoDigits: true
        )
    }
}

private func drawVisorNavigation(canvas: DashCanvas, ctx: DashThemeContext, stage: ResponsiveStage) {
    let work = stage.workRect
    let sp = ctx.screen
    let m = ctx.metrics
    let gap = mWx(m, 10.0)
    let leftKeepout = sp.floatingAnchor == KeepoutAnchor.topLeft || sp.floatingAnchor == KeepoutAnchor.bottomLeft
    let topKeepout = sp.floatingAnchor == KeepoutAnchor.topLeft || sp.floatingAnchor == KeepoutAnchor.topRight
    var divider = leftKeepout ? work.minX + work.width * 0.27 : work.maxX - work.width * 0.27
    var sideTop = work.minY
    var sideBottom = work.maxY - gap
    if let keepout = sp.floatingKeepout {
        divider = leftKeepout ? dMax(divider, keepout.maxX) : dMin(divider, keepout.minX)
        if topKeepout {
            sideTop = dMax(sideTop, keepout.maxY)
        } else {
            sideBottom = dMin(sideBottom, keepout.minY)
        }
    }
    let navMinX = leftKeepout ? divider + gap : work.minX + gap
    let navMaxX = leftKeepout ? work.maxX - gap : divider - gap
    let navRect = DashRect(x: navMinX, y: work.minY, width: navMaxX - navMinX, height: work.height - gap)
    drawNavViewportWidget(
        canvas: canvas, slot: SlotPlacement(rect: navRect, alpha: 1.0, scale: 1.0),
        slideOffsetX: 0.0, ctx: ctx, pal: visorPalette, frameStyle: NavFrameStyle.clearMap
    )

    let sideX = leftKeepout ? work.minX + gap : divider + gap
    let sideRight = leftKeepout ? divider - gap : work.maxX - gap
    let side = DashRect(x: sideX, y: sideTop, width: sideRight - sideX, height: sideBottom - sideTop)
    let speedY = side.minY + side.height * 0.06
    let speedRect = DashRect(x: side.minX, y: speedY, width: side.width * 0.57, height: side.height * 0.48)
    let suit = DashRect(x: side.minX + side.width * 0.59, y: side.minY, width: side.width * 0.41, height: side.height * 0.58)
    drawVisorSuit(canvas: canvas, ctx: ctx, rect: suit)
    let radius = dMin(speedRect.width * 0.43, side.height * 0.235)
    drawVisorScale(canvas: canvas, cx: speedRect.midX, cy: speedRect.midY, radius: radius,
                   progress: ctx.fx.speedFrac, warning: ctx.fx.redlineGlow > 0.6)
    drawVisorSpeed(canvas: canvas, ctx: ctx, rect: speedRect, size: radius * 0.91)
    let tireHeight = ctx.signals.hasTirePressure ? mHy(m, 25.0) : 0.0
    let detailsTop = side.minY + side.height * 0.59
    let tireTop = side.maxY - tireHeight
    let details = DashRect(x: side.minX, y: detailsTop, width: side.width, height: tireTop - detailsTop)
    drawVisorDetails(canvas: canvas, ctx: ctx, rect: details, compact: true)
    let tires = DashRect(x: side.minX, y: tireTop, width: side.width, height: tireHeight)
    drawTirePressureWidget(canvas: canvas, rect: tires, ctx: ctx, pal: visorPalette, showFrame: false)
}

private func visorMixColor(_ a: DashColor, _ b: DashColor, _ t: Double) -> DashColor {
    let k = dClamp(t, 0.0, 1.0)
    return rgba(dLerp(a.r, b.r, k), dLerp(a.g, b.g, k), dLerp(a.b, b.b, k), dLerp(a.a, b.a, k))
}

private func drawVisorEnergyInjection(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    coreX: Double,
    coreY: Double,
    coreRadius: Double,
    speedCx: Double,
    speedCy: Double,
    speedRadius: Double
) {
    let speed = ctx.s.speedKmh
    if speed <= 0.4 {
        return
    }
    let pal = visorPalette
    let load = ctx.fx.loadOutFrac - ctx.fx.loadRegenFrac
    let isRegen = load < -0.02
    let flow = dClamp(speed / 12.0, 0.0, 1.0)
    let energy = dClamp(0.45 + 0.55 * (ctx.fx.speedFrac * 0.65 + ctx.fx.loadOutFrac * 0.55), 0.35, 1.0)
    let intensity = flow * energy

    let startY = coreY - coreRadius * 0.55
    let endY = speedCy + speedRadius * 0.72
    let baseSpread = dMax(16.0, speedRadius * 0.44)
    let phase = ctx.fx.ambientPhase * (0.95 + ctx.fx.speedFrac * 1.15)
    let startColor = isRegen ? pal.accentRegen : pal.accentPrimary
    let endColor = isRegen
        ? pal.accentRegen
        : (ctx.fx.redlineGlow > 0.6 ? pal.accentDanger : visorGoldReadout)

    // 1. Soft atomized vapor column connecting reactor core to speedometer lower aperture
    let breathe = 0.86 + 0.14 * dSin(ctx.fx.ambientPhase * 3.1)
    for layer in 0...2 {
        let t = (toDouble(layer) + 0.5) / 3.0
        let ly = dLerp(startY, endY, t)
        let lx = dLerp(coreX, speedCx, t)
        let mistColor = visorMixColor(startColor, endColor, t)
        let mistR = speedRadius * (0.26 + 0.18 * t) * breathe
        canvas.drawRadialGlow(
            cx: lx,
            cy: ly,
            radius: mistR,
            innerColor: withAlpha(mistColor, (0.14 + 0.06 * t) * intensity),
            outerColor: withAlpha(mistColor, 0.0)
        )
    }

    // 2. Speedometer bottom intake absorption halo
    canvas.drawRadialGlow(
        cx: speedCx,
        cy: speedCy + speedRadius * 0.78,
        radius: speedRadius * 0.48 * breathe,
        innerColor: withAlpha(endColor, 0.24 * intensity),
        outerColor: withAlpha(endColor, 0.0)
    )

    // 3. 14 staggered rising mist puffs & micro-sparks (reverses smoothly during regen)
    for idx in 0...13 {
        let fi = toDouble(idx)
        let rate = 0.72 + dRem(fi * 0.19, 0.48)
        let rawU = dRem(phase * rate + fi * 0.273, 1.0)
        let uNorm = rawU < 0.0 ? (rawU + 1.0) : rawU
        let u = isRegen ? (1.0 - uNorm) : uNorm
        let env = dSin(u * DASH_PI)
        if env <= 0.02 {
            continue
        }
        let sway = dSin(u * DASH_PI * 2.1 + phase * 1.6 + fi * 1.37)
        let lane = (dRem(fi * 0.618, 1.0) - 0.5) * 2.0
        let fan = 0.34 + 0.66 * u
        let px = dLerp(coreX, speedCx, u) + (lane * 0.58 + sway * 0.42) * baseSpread * fan
        let py = dLerp(startY, endY, u)
        let pCol = visorMixColor(startColor, endColor, u)
        let puffR = speedRadius * (0.095 + 0.075 * dRem(fi * 0.37, 1.0)) * (0.75 + 0.45 * u)

        canvas.drawRadialGlow(
            cx: px,
            cy: py,
            radius: puffR,
            innerColor: withAlpha(pCol, 0.30 * env * intensity),
            outerColor: withAlpha(pCol, 0.0)
        )
        let sparkR = dMax(1.0, speedRadius * (0.015 + 0.010 * dRem(fi * 0.29, 1.0)))
        canvas.fillCircle(
            cx: px,
            cy: py,
            radius: sparkR,
            color: withAlpha(lightenColor(pCol, 0.45), 0.72 * env * intensity)
        )
    }
}

public func drawCrimsonVisorTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "crimsonvisor", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let pal = visorPalette
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: ctx.screen.width, height: ctx.screen.height), color: pal.bgPrimary)
    canvas.save()
    canvas.clipOutKeepouts()

    if ctx.signals.isNavActive {
        drawVisorNavigation(canvas: canvas, ctx: ctx, stage: stage)
    } else {
        let hero = stage.upperFreeRect
        drawVisorEdge(canvas: canvas, ctx: ctx, rect: hero, mirrored: !stage.navDockedLeft)
        drawVisorBottomEdge(canvas: canvas, ctx: ctx, work: stage.workRect, mirrored: !stage.navDockedLeft)
        let speedW = dMin(hero.width * 0.44, hero.height * 1.28)
        let speedCx = stage.navDockedLeft
            ? dClamp(stage.workRect.midX, hero.x + hero.width * 0.56, hero.maxX - speedW * 0.52)
            : dClamp(stage.workRect.midX, hero.x + speedW * 0.52, hero.x + hero.width * 0.44)
        let speed = DashRect(x: speedCx - speedW * 0.5, y: hero.y + hero.height * 0.04,
                             width: speedW, height: hero.height * 0.96)
        let suitW = hero.width * 0.34
        let suitX = stage.navDockedLeft ? (hero.x + hero.width * 0.08) : (hero.maxX - hero.width * 0.08 - suitW)
        let suit = DashRect(x: suitX, y: hero.minY + hero.height * 0.15,
                            width: suitW, height: hero.height * 0.83)
        drawVisorSuit(canvas: canvas, ctx: ctx, rect: suit)
        let radius = dMin(speed.width * 0.40, speed.height * 0.455)
        let loadRect = stage.midLoadSlot.rect
        drawVisorEnergyInjection(
            canvas: canvas,
            ctx: ctx,
            coreX: loadRect.midX,
            coreY: loadRect.y + loadRect.height * 0.25,
            coreRadius: loadRect.height * 0.208,
            speedCx: speed.midX,
            speedCy: speed.midY,
            speedRadius: radius
        )
        drawVisorScale(canvas: canvas, cx: speed.midX, cy: speed.midY, radius: radius,
                       progress: ctx.fx.speedFrac, warning: ctx.fx.redlineGlow > 0.6)
        drawVisorSpeed(canvas: canvas, ctx: ctx, rect: speed, size: radius * 1.12)
        drawVisorLoad(canvas: canvas, ctx: ctx, slot: stage.midLoadSlot)
        drawVisorDetails(canvas: canvas, ctx: ctx, rect: stage.lowerLeftSlot.rect, compact: false)
        drawTirePressureWidget(canvas: canvas, rect: stage.lowerRightSlot.rect, ctx: ctx, pal: pal, showFrame: false)
    }

    canvas.restore()
}
