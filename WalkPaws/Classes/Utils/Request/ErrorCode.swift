import Foundation

/// Motivos por los que falla una petición. Los que llevan texto son los que responde Supabase.
enum ErrorCode: String
{
    case unknown
    case noInternet
    case sessionExpired
    
    // Paseos
    case tooFar = "too_far"
    case alreadyWalking = "already_walking"
    case walkNotActive = "walk_not_active"
    case notAllowed = "not_allowed"
    
    // Perros
    case dogUnavailable = "dog_unavailable"
    case dogWalking = "dog_walking"
    case dogBusy = "dog_busy"
    
    // Puntos
    case notEnoughPoints = "not_enough_points"
    case goalReached = "goal_reached"
    case shelterBlocked = "shelter_blocked"
    
    // Visitas
    case invalidDate = "invalid_date"
    case visitOverlap = "visit_overlap"
    case tooManyVisits = "too_many_visits"
    case visitClosed = "visit_closed"
    case visitNotAllowed = "visit_not_allowed"
    
    // Mensajes
    case mustFollow = "must_follow"
    case chatNotAllowed = "chat_not_allowed"
    case tooManyMessages = "too_many_messages"
    case waitForAnswer = "wait_for_answer"
    case userBlocked = "user_blocked"
    
    // Cuenta de refugio
    case cifInUse = "cif_in_use"
    case alreadySent = "already_sent"
    case operationLocked = "operation_locked"
    case operationOpen = "operation_open"
    case invoicePending = "invoice_pending"
    case invoiceOverdue = "invoice_overdue"
    
    
    // MARK: - Texts
    var text: LocalizedStringResource
    {
        switch self
        {
        case .unknown, .noInternet, .sessionExpired: .checkConnection
        case .tooFar: .mustBeAtShelter
        case .alreadyWalking: .walkAlreadyActive
        case .walkNotActive: .walkNotActive
        case .notAllowed: .accountCantWalk
        case .dogUnavailable: .dogNoLongerAvailable
        case .dogWalking: .dogWalkingWait
        case .dogBusy: .dogAlreadyBooked
        case .notEnoughPoints: .notEnoughPoints
        case .goalReached: .alreadyCovered
        case .shelterBlocked: .shelterDonationsPaused
        case .invalidDate: .chooseFutureTime
        case .visitOverlap: .visitOverlap
        case .tooManyVisits: .tooManyVisits
        case .visitClosed: .visitAlreadyChanged
        case .visitNotAllowed: .cantRequestVisit
        case .mustFollow: .onlyFollowersCanChat
        case .chatNotAllowed: .chatNotAllowed
        case .tooManyMessages: .tooManyMessages
        case .waitForAnswer: .waitForAnswer
        case .userBlocked: .cantFollowAccount
        case .cifInUse: .taxIdInUse
        case .alreadySent: .requestAlreadySent
        case .operationLocked: .operationHasDonations
        case .operationOpen: .uncollectedDonations
        case .invoicePending: .previousInvoiceFirst
        case .invoiceOverdue: .overdueInvoiceInfo
        }
    }
}
