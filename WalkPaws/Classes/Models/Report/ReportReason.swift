import Foundation

enum ReportReason: String, CaseIterable
{
    case spam, harassment, inappropriate, fake
    case animalAbuse = "animal_abuse"
    case other
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .spam: .reasonSpam
        case .harassment: .reasonHarassment
        case .inappropriate: .reasonInappropriate
        case .fake: .reasonFake
        case .animalAbuse: .reasonAnimalAbuse
        case .other: .reasonOther
        }
    }
}
