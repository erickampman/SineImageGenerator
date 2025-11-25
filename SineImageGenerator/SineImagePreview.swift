//
//  SineImagePreview.swift
//  SineImage
//
//  Created by Eric Kampman on 11/24/25.
//

import SwiftUI

struct SineWavePreview: View {
    let config: SineImageConfig

    var body: some View {
        GeometryReader { geo in
            let targetAspect = max(config.width, 1) / max(config.height, 1)
            let availableSize = geo.size

            // Compute fitted size + offset OUTSIDE the ViewBuilder logic
            let layout = fittedLayout(for: availableSize, targetAspect: targetAspect)
            let fittedSize = layout.size
            let offset = layout.offset

            ZStack {
                // Optional border box
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .frame(width: fittedSize.width, height: fittedSize.height)
                    .opacity(0.4)

                sinePath(in: fittedSize)
                    .stroke(.primary, lineWidth: config.lineWidth)
                    .frame(width: fittedSize.width, height: fittedSize.height)
            }
            .offset(x: offset.x, y: offset.y)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }

    /// Pure Swift helper – no ViewBuilder here, so we can use `if` and assignments freely.
    private func fittedLayout(for availableSize: CGSize,
                              targetAspect: CGFloat) -> (size: CGSize, offset: CGPoint) {

        let widthOverHeight = availableSize.width / max(availableSize.height, 1)

        let fittedWidth: CGFloat
        let fittedHeight: CGFloat

        if widthOverHeight > targetAspect {
            // Limited by height
            fittedHeight = availableSize.height
            fittedWidth = fittedHeight * targetAspect
        } else {
            // Limited by width
            fittedWidth = availableSize.width
            fittedHeight = fittedWidth / targetAspect
        }

        let offsetX = (availableSize.width - fittedWidth) / 2
        let offsetY = (availableSize.height - fittedHeight) / 2

        return (
            CGSize(width: fittedWidth, height: fittedHeight),
            CGPoint(x: offsetX, y: offsetY)
        )
    }

    private func sinePath(in size: CGSize) -> Path {
        var path = Path()

        let w = size.width
        let h = size.height

        let cycles = max(config.cycleCount, 0.5)   // allow half-cycle minimum
        let startAngle = config.startingDegrees * .pi / 180.0
        
        let amplitude = h * 0.4           // 80% of half-height
        let midY = h / 2

        let samples = max(Int(w), 200)    // sample density

        for i in 0...samples {
            let t = Double(i) / Double(samples)
            let x = CGFloat(t) * w
            let theta = startAngle + t * cycles * 2.0 * .pi
            let y = midY - CGFloat(sin(theta)) * amplitude

            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        return path
    }
}
