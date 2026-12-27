import MapKit
import SwiftUI

struct WalkSummaryView: View
{
    let summary: WalkSession.Summary
    let onClose: () -> Void
    
    @State private var isReviewing = false
    
    private var duration: String
    {
        let seconds = (summary.walk.ended_at ?? .now).timeIntervalSince(summary.walk.started_at)
        return Duration.seconds(max(0, seconds)).formatted(.time(pattern: seconds >= 3600 ? .hourMinuteSecond : .minuteSecond))
    }
    
    var body: some View
    {
        ScrollView
        {
            VStack(spacing: 18)
            {
                Image("dog_\(summary.dog.coat.rawValue)_1")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 150)
                    .accessibilityHidden(true)
                
                VStack(spacing: 2)
                {
                    Text("¡Gran paseo!")
                        .font(Fonts.hand(32))
                        .foregroundStyle(Colors.darkGreen)
                        .accessibilityAddTraits(.isHeader)
                    
                    Text("\(summary.dog.name) ya tiene su paseo registrado")
                        .font(Fonts.Manrope.medium(16))
                        .foregroundStyle(Colors.green)
                }
                
                HStack(spacing: 12)
                {
                    stat(duration, "Tiempo", fill: Colors.superLightGreen)
                    stat((Double(summary.walk.distance_m) / 1000).formatted(.number.precision(.fractionLength(2))), "Kilómetros", fill: Colors.softOrange)
                    stat("+\(summary.walk.points)", "Puntos", fill: Colors.softYellow)
                }
                
                if summary.route.count > 1
                {
                    Map(interactionModes: [])
                    {
                        MapPolyline(coordinates: summary.route)
                            .stroke(Colors.orange, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                    }
                    .mapStyle(.standard(pointsOfInterest: .excludingAll))
                    .frame(height: 180)
                    .clipShape(SketchShape(radius: 22, seed: 14))
                    .overlay { SketchShape(radius: 22, seed: 14).stroke(Colors.darkGreen, lineWidth: 2) }
                    .accessibilityLabel("Mapa del recorrido")
                }
                
                PrimaryButton(title: "Listo", action: onClose)
                
                Button("Dejar una reseña de \(summary.dog.name)") { isReviewing = true }
                    .font(Fonts.Manrope.bold(15))
                    .foregroundStyle(Colors.darkGreen)
                    .underline()
            }
            .padding(20)
        }
        .sheet(isPresented: $isReviewing) { WalkReviewView(dog: summary.dog) }
    }
    
    private func stat(_ value: String, _ title: String, fill: Color) -> some View
    {
        VStack(spacing: 0)
        {
            Text(value)
                .font(Fonts.hand(24))
                .foregroundStyle(Colors.darkGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            Text(title).font(Fonts.Manrope.medium(12)).foregroundStyle(Colors.green)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .sketchCard(fill: fill, seed: UInt64(title.count + 60))
        .accessibilityElement(children: .combine)
    }
}

/// Si ya había opinado de este perro, abre su reseña para editarla.
private struct WalkReviewView: View
{
    let dog: Dog
    
    @State private var review: Review?
    @State private var hasLoaded = false
    
    var body: some View
    {
        Group
        {
            if hasLoaded { ReviewEditorView(subject: .dog(dog.id), name: dog.name, review: review) }
            else { ProgressView().tint(Colors.darkGreen).frame(maxWidth: .infinity, maxHeight: .infinity).background(Colors.beis) }
        }
        .task
        {
            if let userId = try? await AuthRequest.shared.currentUserId()
            {
                review = (try? await ReviewRequest.shared.getReviews(.dog(dog.id)))?.first { $0.user_id == userId }
            }
            
            hasLoaded = true
        }
    }
}
