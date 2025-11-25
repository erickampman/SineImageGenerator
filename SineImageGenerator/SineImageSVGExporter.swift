//
//  SineImageSVGExporter.swift
//  SineImage
//
//  Created by Eric Kampman on 11/24/25.
//

import Foundation

import Foundation

struct SineImageSVGExporter {

    static func makeSVG(config: SineImageConfig) -> Data {
        let width  = max(config.width,  1)
        let height = max(config.height, 1)

        let pathData = makeBezierPathData(config: config,
                                          width: width,
                                          height: height)

        let svg = """
        <?xml version="1.0" encoding="UTF-8"?>
        <svg xmlns="http://www.w3.org/2000/svg"
             width="\(width)"
             height="\(height)"
             viewBox="0 0 \(width) \(height)"
             version="1.1">
          <path d="\(pathData)"
                fill="none"
                stroke="black"
                stroke-width="\(config.lineWidth)"/>
        </svg>
        """

        return Data(svg.utf8)
    }

    /// Piecewise cubic Bézier approximation of a sine wave.
    /// We parameterize in θ, then map θ → x across the SVG width.
    private static func makeBezierPathData(config: SineImageConfig,
                                           width: Double,
                                           height: Double) -> String {

        let cycles = max(config.cycleCount, 0.5)

        let thetaStart = config.startingDegrees * .pi / 180.0
        let thetaTotal = cycles * 2.0 * .pi

        // Vertical placement
        let midY      = height / 2.0
        let amplitude = height * 0.4   // same spirit as your preview

        // How many Bézier segments per cycle?
        let segmentsPerCycle = 16
        let totalSegments = max(Int(round(cycles * Double(segmentsPerCycle))), 1)
        let dTheta = thetaTotal / Double(totalSegments)

        var components: [String] = []
        components.reserveCapacity(totalSegments * 7)

        // Helper: small numeric formatter to keep SVG smaller
        func fmt(_ value: Double) -> String {
            String(format: "%.4f", value)
        }

        /// Convert a parametric (θ, ySin) point into SVG coords
        func svgPoint(theta: Double, ySin: Double) -> (x: Double, y: Double) {
            // Normalize θ across total span
            let tNorm = (theta - thetaStart) / thetaTotal  // 0..1
            let x = tNorm * width
            let y = midY - amplitude * ySin                // y-down SVG
            return (x, y)
        }

        // March through θ in equal steps, building cubic segments
        for seg in 0..<totalSegments {
            let theta0 = thetaStart + Double(seg) * dTheta
            let theta1 = theta0 + dTheta

            let s0 = sin(theta0)
            let s1 = sin(theta1)
            let c0 = cos(theta0)
            let c1 = cos(theta1)

            // In (θ, sin θ) space:
            // P0 = (θ0, s0)
            // P3 = (θ1, s1)
            // Tangent d/dθ at θ is (1, cos θ)
            // Hermite → Bézier:
            //   P1 = P0 + (dθ/3) * (1, cos θ0)
            //   P2 = P3 - (dθ/3) * (1, cos θ1)

            let p0_theta = theta0
            let p0_y     = s0

            let p3_theta = theta1
            let p3_y     = s1

            let p1_theta = p0_theta + (dTheta / 3.0) * 1.0
            let p1_y     = p0_y     + (dTheta / 3.0) * c0

            let p2_theta = p3_theta - (dTheta / 3.0) * 1.0
            let p2_y     = p3_y     - (dTheta / 3.0) * c1

            let p0 = svgPoint(theta: p0_theta, ySin: p0_y)
            let p1 = svgPoint(theta: p1_theta, ySin: p1_y)
            let p2 = svgPoint(theta: p2_theta, ySin: p2_y)
            let p3 = svgPoint(theta: p3_theta, ySin: p3_y)

            if seg == 0 {
                components.append("M\(fmt(p0.x)) \(fmt(p0.y))")
            }

            components.append(
                "C\(fmt(p1.x)) \(fmt(p1.y)) " +
                "\(fmt(p2.x)) \(fmt(p2.y)) " +
                "\(fmt(p3.x)) \(fmt(p3.y))"
            )
        }

        return components.joined(separator: " ")
    }
}
