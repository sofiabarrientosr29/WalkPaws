/// Cambia cuando hay que lanzar una búsqueda nueva.
struct SearchQuery: Hashable
{
    var type: SearchType = .shelters
    var text = ""
}
