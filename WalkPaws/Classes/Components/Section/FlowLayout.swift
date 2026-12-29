import SwiftUI

/// Coloca los elementos en fila y salta de línea cuando no caben.
struct FlowLayout: Layout
{
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize
    {
        arrange(subviews, width: proposal.width ?? .infinity).size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ())
    {
        for (subview, point) in zip(subviews, arrange(subviews, width: bounds.width).points)
        {
            subview.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }
    
    private func arrange(_ subviews: Subviews, width: CGFloat) -> (points: [CGPoint], size: CGSize)
    {
        var points: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, maxX: CGFloat = 0
        
        for subview in subviews
        {
            let size = subview.sizeThatFits(.unspecified)
            
            if x > 0, x + size.width > width
            {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        
        return (points, CGSize(width: maxX, height: y + rowHeight))
    }
}
