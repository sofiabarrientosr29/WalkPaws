//
//  SearchShelterController.swift
//  WalkPaws
//
//  Created by Sofia Barrientos Raszkowska on 15/09/2026.
//

import UIKit

class SearchShelterController: UIViewController, UITableViewDelegate, UITableViewDataSource
{
    @IBOutlet weak var tableUsers: UITableView!
    
    private var shelters: [Shelter] = []
    
    
    // MARK: - Lifecycle
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        tableUsers.register(UINib(nibName: "ShelterCell", bundle: nil), forCellReuseIdentifier: "ShelterCell")
        tableUsers.rowHeight = 105
        
        loadShelters()
    }
    
    private func loadShelters()
    {
        Task {
            do {
                let shelters = try await SearchRequest.shared.getShelters()
                await MainActor.run
                {
                    self.shelters = shelters
                    self.tableUsers.reloadData()
                }
            }
        }
    }
    
    
    // MARK: - Methods Table
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return shelters.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ShelterCell", for: indexPath) as? ShelterCell else
        {
            return UITableViewCell()
        }
        
        let shelter = shelters[indexPath.row]
        cell.configure(shelter)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let shelter = shelters[indexPath.row]
    }
}
