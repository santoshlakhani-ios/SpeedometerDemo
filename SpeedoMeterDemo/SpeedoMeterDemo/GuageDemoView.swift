//
//  GuageDemoView.swift
//  SpeedoMeterDemo
//
//  Created by Santosh Lakhani on 04/08/25.
//

import SwiftUI

private let kThemeColor = Color(red: 84/255, green: 159/255, blue: 205/255)

struct GaugeDemoView: View {
    @State private var valueText: String = ""
    @State private var value: Double = 0
    @State private var needleRotation: Double = -120
    @State private var speedText: String = "0k"
    @State private var progressTrim: Double = 0
    
    private let gaugeLabels = ["0", "1k", "5k", "10k", "25k", "50k", "100k+"]
    private let angleRange: Double = 240
    
    var body: some View {
        VStack(spacing: 40) {
            ZStack {
                // Creates the guage view
                GuageView(progressTrim: progressTrim)
                
                // Display the Speed text view
                SpeedTextView(speedText: speedText)
                
                // Gauge Labels
                GaugeLabelsView(labels: gaugeLabels, size: 328)
                
                // Needle
                NeedleView(rotationAngle: needleRotation)
            }
            
            SpeedInputView(valueText: $valueText, speedText: $speedText, needleRotation: $needleRotation, progressTrim: $progressTrim)
            
        }
        .padding()
    }
}
 
struct GuageView: View {
    var progressTrim: Double = 0
    
    var body: some View {
        ZStack {
            // Full gray background circle
            Circle()
                .fill(.gray.opacity(0.5))
                .frame(width: 328, height: 328)
            
            // Gradient fill circle (gray → black) inner circle
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.gray, Color.black]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 308, height: 308)
            
            // Progress arc (240° non-linear) circle
            Circle()
                .trim(from: 0, to: progressTrim)
                .stroke(kThemeColor,
                        style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-210))
                .animation(.easeInOut(duration: 0.8), value: progressTrim)
                .frame(width: 308, height: 308)
            
            
            // Center Cap
            Circle()
                .frame(width: 62, height: 62)
                .foregroundColor(.black)
        }
    }
}
    
struct SpeedTextView: View {
    var speedText: String
    
    var body: some View {
        Text(speedText)
            .font(.headline)
            .fontWeight(.bold)
            .foregroundStyle(kThemeColor)
            .padding(.top, 200)
    }
}

struct GaugeLabelsView: View {
    let labels: [String]
    let size: CGFloat
    let angleRange: Double = 240
    let startAngle: Double = -210

    var body: some View {
        GeometryReader { geo in
            let radius = size / 2
            let labelRadius = radius - 35

            ZStack {
                ForEach(labels.indices, id: \.self) { index in
                    let t = Double(index) / Double(labels.count - 1)
                    let angle = startAngle + t * angleRange
                    let radians = angle * .pi / 180

                    Text(labels[index])
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .position(
                            x: geo.size.width / 2 + cos(radians) * labelRadius,
                            y: geo.size.height / 2 + sin(radians) * labelRadius
                        )
                }
            }
        }
        .frame(width: size, height: size)
    }
}

struct NeedleView: View {
    var rotationAngle: Double
    
    var body: some View {
        Capsule()
            .fill(kThemeColor)
            .frame(width: 10, height: 124)
            .offset(y: -60)
            .rotationEffect(.degrees(rotationAngle))
            .animation(.easeInOut(duration: 0.8), value: rotationAngle)
    }
}

struct SpeedInputView: View {
    @Binding var valueText: String
    @Binding var speedText: String
    @Binding var needleRotation: Double
    @Binding var progressTrim: Double
    
    var body: some View {
        HStack(spacing: 20) {
            TextField("Enter value", text: $valueText)
                .keyboardType(.decimalPad)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)

            Button("Submit") {
                if let newValue = Double(valueText) {
                        withAnimation {
                            let angle = mapValueToNonLinearAngle(newValue)
                            needleRotation = angle
                            progressTrim = mapAngleToTrimValue(angle)
                        }
                    speedText = "\(formatAsThousands(newValue))k"
                } else {
                    speedText = "0k"
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
        }
        .padding()
    }
    
    /// Interpolates rotation angle based on a non-linear value range
    func mapValueToNonLinearAngle(_ input: Double) -> Double {
        // Define breakpoints
        let breakpoints: [(value: Double, angle: Double)] = [
            (0, -120),
            (1_000, -80),
            (5_000, -40),
            (10_000, 0),
            (25_000, 40),
            (50_000, 80),
            (100_000, 120)
        ]

        // Clamp below minimum or above maximum
        if input <= breakpoints.first!.value { return breakpoints.first!.angle }
        if input >= breakpoints.last!.value { return breakpoints.last!.angle }

        // Find the range the input belongs to
        for i in 0..<breakpoints.count - 1 {
            let (v0, a0) = breakpoints[i]
            let (v1, a1) = breakpoints[i + 1]

            if input >= v0 && input <= v1 {
                // Linear interpolation between v0→v1 mapped to a0→a1
                let t = (input - v0) / (v1 - v0)
                return a0 + t * (a1 - a0)
            }
        }
        
        return 0 // fallback (should never reach here)
    }
    
    func mapAngleToTrimValue(_ angle: Double) -> CGFloat {
        let normalized = (angle + 120) / 240 // maps -120° → 0, +120° → 1
        return CGFloat(normalized * (2.0 / 3.0)) // scale to 2/3 circle
    }

    func formatAsThousands(_ value: Double) -> String {
        let divided = value / 1000
        return String(format: "%.1f", divided)
    }
}

#Preview {
    GaugeDemoView()
}

