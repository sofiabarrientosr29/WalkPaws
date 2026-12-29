/// Tipo de cuenta, con las secciones que ve en la barra de abajo.
struct UserType: Equatable
{
    var id: String
    var sections: [ContainerSection]
    
    
    // MARK: - Init
    static func from(_ id: String?) -> UserType
    {
        all.first { $0.id == id } ?? .walker
    }
    
    
    // MARK: - Cases
    static let all: [UserType] = [walker, shelter, applicant]
    
    static let walker = UserType(id: "user", sections: ContainerSection.walker)
    static let shelter = UserType(id: "shelter", sections: ContainerSection.shelter)
    /// Quiere ser refugio y le falta enviar los datos o que se revisen.
    static let applicant = UserType(id: "applicant", sections: [])
    
    
    // MARK: - Equatable
    static func == (lhs: UserType, rhs: UserType) -> Bool
    {
        lhs.id == rhs.id
    }
}
