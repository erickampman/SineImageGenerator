//
//  SineImageMainView.swift
//  SineImageGenerator
//
//  Created by Eric Kampman on 11/24/25.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SineImageMainView: View {
    @State private var model = SineImageConfig()
    
    var body: some View {
        VStack {
            HStack(alignment: .top) {
                Form {
                    Stepper(
                        "Cycles: \(model.cycleCount, specifier: "%.1f")",
                        value: $model.cycleCount,
                        in: 0.5...3.0,
                        step: 0.5
                    )

                    HStack {
                        Text("Start (°)")
                        TextField(
                            "Start",
                            value: $model.startingDegrees,
                            format: .number
                        )
                        .frame(width: 80)
                    }

                    HStack {
                        Text("Width")
                        TextField(
                            "Width",
                            value: $model.width,
                            format: .number
                        )
                        .frame(width: 80)
                    }

                    HStack {
                        Text("Height")
                        TextField(
                            "Height",
                            value: $model.height,
                            format: .number
                        )
                        .frame(width: 80)
                    }

                    HStack {
                        Text("Line width")
                        TextField(
                            "Line width",
                            value: $model.lineWidth,
                            format: .number
                        )
                        .frame(width: 80)
                    }

                    Button("Export SVG…") {
                        exportSVG()
                    }
                    .padding(.top)
                }
                .frame(minWidth: 260)

                Spacer()
            }
            .padding([.top, .horizontal])

            Divider()

            SineWavePreview(config: model)
                .frame(minHeight: 200)
                .padding()
        }
    }
}

extension SineImageMainView {
    private func exportSVG() {
        let panel = NSSavePanel()
        panel.title = "Export Sine Wave as SVG"
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = "SineWave.svg"

        // UTType.svg exists on modern macOS; if it doesn’t, you can comment this line out
        let svgType = UTType.svg
        panel.allowedContentTypes = [svgType]

        if panel.runModal() == .OK, let url = panel.url {
            let data = SineImageSVGExporter.makeSVG(config: model)
            do {
                try data.write(to: url)
            } catch {
                // Minimal error handling; you can swap this for an alert if you like
                print("❌ Failed to write SVG: \(error)")
            }
        }
    }
}

