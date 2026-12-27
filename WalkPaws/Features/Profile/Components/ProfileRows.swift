import SwiftUI

struct WalkRow: View
{
    let walk: Walk
    
    var body: some View
    {
        VStack(spacing: 12)
        {
            HistoryHeader(dog: walk.dog, shelter: walk.shelter, date: walk.started_at, points: walk.points, sign: "+")
            
            HStack(spacing: 10)
            {
                fact((Double(walk.distance_m) / 1000).formatted(.number.precision(.fractionLength(2))) + " km", icon: "point.bottomleft.forward.to.point.topright.scurvepath")
                fact(walk.duration.durationText, icon: "clock")
            }
        }
        .padding(12)
        .sketchCard(seed: UInt64(walk.distance_m % 50 + 70))
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
    
    private func fact(_ text: String, icon: String) -> some View
    {
        HStack(spacing: 6)
        {
            Image(systemName: icon).foregroundStyle(Colors.orange).accessibilityHidden(true)
            Text(text).foregroundStyle(Colors.darkGreen)
        }
        .font(Fonts.Manrope.bold(14))
        .frame(maxWidth: .infinity)
        .frame(height: 34)
        .background(Colors.superLightGreen, in: .capsule)
    }
}

struct DonationRow: View
{
    let donation: PointDonation
    
    var body: some View
    {
        HistoryHeader(dog: donation.dog, shelter: donation.dog?.shelter, date: donation.created_at, points: donation.points)
            .padding(12)
            .sketchCard(seed: UInt64(donation.points % 50 + 90))
            .contentShape(.rect)
            .accessibilityElement(children: .combine)
    }
}

/// Perro, refugio y fecha a la izquierda; puntos a la derecha.
private struct HistoryHeader: View
{
    let dog: Dog?
    let shelter: Shelter?
    let date: Date
    let points: Int
    var sign = ""
    
    var body: some View
    {
        HStack(spacing: 12)
        {
            if let dog
            {
                DogPhoto(dog: dog)
                    .frame(width: 62, height: 62)
                    .clipShape(SketchShape(radius: 14, seed: 8))
            }
            
            VStack(alignment: .leading, spacing: 2)
            {
                Text(dog?.name ?? "Perro")
                    .font(Fonts.hand(18))
                    .foregroundStyle(Colors.darkGreen)
                
                if let shelter
                {
                    Text(shelter.name).font(Fonts.Manrope.medium(13)).foregroundStyle(Colors.green)
                }
                
                Text(date, format: .dateTime.day().month(.wide).year().hour().minute())
                    .font(Fonts.Manrope.regular(12))
                    .foregroundStyle(Colors.gray)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            
            Spacer(minLength: 0)
            
            VStack(spacing: 0)
            {
                Text(sign + points.formatted()).font(Fonts.hand(20))
                Text(points == 1 ? "punto" : "puntos").font(Fonts.Manrope.medium(11))
            }
            .foregroundStyle(Colors.darkGreen)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Colors.softYellow, in: SketchShape(radius: 14, seed: 4))
            .fixedSize()
        }
    }
}
