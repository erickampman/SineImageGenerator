//
//  SineImageModel.swift
//  SineImageGenerator
//
//  Created by Eric Kampman on 11/24/25.
//

import Foundation
import Observation

@Observable
class SineImageConfig: Codable, Equatable {
    static func == (lhs: SineImageConfig, rhs: SineImageConfig) -> Bool {
        lhs.cycleCount == rhs.cycleCount &&
        lhs.startingDegrees == rhs.startingDegrees &&
        lhs.height == rhs.height &&
        lhs.width == rhs.width &&
        lhs.lineWidth == rhs.lineWidth
    }

    // now Double, not Int
    var cycleCount: Double = 1.0
    var startingDegrees: Double = 0
    var height: Double = 200      // target image height in points/px
    var width: Double = 400       // target image width in points/px
    var lineWidth: Double = 2
}
