//
//  ViewController.swift
//  CombinePostsFetch
//
//  Created by Lena Hunanian on 04.08.25.
//

import UIKit
import Foundation
import Combine

struct Posts: Codable {
    let title: String
}

class ViewController: UIViewController {
    @Published private var titles: [String]     = []
    private var cancellable:         AnyCancellable?
    private var titlesCancellable:   AnyCancellable?
    private let tableView            = UITableView()
    private let url                  = URL(string: "https://jsonplaceholder.typicode.com/posts")
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        titlesCancellable = $titles
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
        fetchPosts()
        
        
        
    }
    
    func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource                                = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    func fetchPosts() {
        guard let url = url else { return }
        cancellable   = URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [Posts].self, decoder:JSONDecoder() )
            .map{$0.map{$0.title}}
            .replaceError(with: [])
            .receive(on: DispatchQueue.main)
            .assign(to: \.titles, on: self)
        
    }
    
}
extension ViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        titles.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell                        = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text            = titles[indexPath.row]
        cell.textLabel?.numberOfLines   = 0
        return cell
    }
    
    
}
#Preview{
    ViewController()
}
