import SwiftUI

/// Barra de progreso dibujada, que se llena al aparecer.
struct SketchProgress: View
{
  /// De 0 a 1.
  let value: Double
  var color = Colors.orange
  var height: CGFloat = 22
  
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var shown = 0.0
  
  var body: some View
  {
    let shape = SketchShape(radius: height / 2, seed: 5, wobble: 0.8)
    
    Colors.beis
      .overlay(alignment: .leading)
      {
        GeometryReader { color.frame(width: $0.size.width * shown) }
      }
      .clipShape(shape)
      .overlay { shape.stroke(Colors.darkGreen, lineWidth: 1.8) }
      .frame(height: height)
      .onAppear { update() }
      .onChange(of: value) { update() }
      .accessibilityHidden(true)
  }
  
  private func update()
  {
    withAnimation(reduceMotion ? nil : .spring(duration: 0.9, bounce: 0.15)) { shown = min(max(value, 0), 1) }
  }
}


// MARK: - Preview
#Preview
{
  PreviewBox
  {
    SketchProgress(value: 0.64)
    SketchProgress(value: 0.3, color: Colors.yellow, height: 16)
  }
}
