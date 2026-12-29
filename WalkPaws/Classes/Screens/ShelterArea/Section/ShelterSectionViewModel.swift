/// Base de las secciones del refugio: todas enseñan los datos de `ShelterManager`.
class ShelterSectionViewModel: BaseViewModel
{
    // MARK: - Methods
    func refresh() async
    {
        async let calendar: Void = VisitManager.shared.load()
        await ShelterManager.shared.load()
        await calendar
    }
}
