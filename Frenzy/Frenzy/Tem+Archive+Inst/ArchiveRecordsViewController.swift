//
//  ArchiveRecordsViewController.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import UIKit

class ArchiveRecordsViewController: UIViewController {
    
    let eclipseBackground = EclipseBackgroundView()
    let meridianBackButton = MeridianNavigationButton()
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Game Records"
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No game records yet.\nStart playing to see your records here!"
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor(white: 1.0, alpha: 0.7)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()
    
    let clearAllButton = ZenithCustomButton()
    
    var recordsData: [OrchestrationGameRecord] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureInterface()
        configureLayoutConstraints()
        loadRecordsData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadRecordsData()
    }
}

extension ArchiveRecordsViewController {
    
    func configureInterface() {
        view.addSubview(eclipseBackground)
        eclipseBackground.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(meridianBackButton)
        meridianBackButton.translatesAutoresizingMaskIntoConstraints = false
        meridianBackButton.addTarget(self, action: #selector(handleBackNavigation), for: .touchUpInside)
        
        view.addSubview(titleLabel)
        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)
        view.addSubview(clearAllButton)
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(VortexRecordCell.self, forCellReuseIdentifier: "VortexRecordCell")
        
        clearAllButton.translatesAutoresizingMaskIntoConstraints = false
        clearAllButton.buttonStyle = .danger
        clearAllButton.setTitle("Clear All Records", for: .normal)
        clearAllButton.addTarget(self, action: #selector(handleClearAllRecords), for: .touchUpInside)
    }
    
    func configureLayoutConstraints() {
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        
        NSLayoutConstraint.activate([
            eclipseBackground.topAnchor.constraint(equalTo: view.topAnchor),
            eclipseBackground.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            eclipseBackground.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            eclipseBackground.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            meridianBackButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            meridianBackButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            meridianBackButton.widthAnchor.constraint(equalToConstant: 40),
            meridianBackButton.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isPad ? 80 : 60),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tableView.bottomAnchor.constraint(equalTo: clearAllButton.topAnchor, constant: -20),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            clearAllButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            clearAllButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            clearAllButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            clearAllButton.heightAnchor.constraint(equalToConstant: isPad ? 60 : 50)
        ])
    }
    
    func loadRecordsData() {
        recordsData = NexusRecordManager.sharedInstance.archivedRecords
        tableView.reloadData()
        
        emptyStateLabel.isHidden = !recordsData.isEmpty
        clearAllButton.isHidden = recordsData.isEmpty
    }
    
    @objc func handleBackNavigation() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc func handleClearAllRecords() {
        let alertController = UIAlertController(
            title: "Clear All Records?",
            message: "This action cannot be undone.",
            preferredStyle: .alert
        )
        
        let clearAction = UIAlertAction(title: "Clear", style: .destructive) { [weak self] _ in
            NexusRecordManager.sharedInstance.clearAllRecords()
            self?.loadRecordsData()
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        
        alertController.addAction(clearAction)
        alertController.addAction(cancelAction)
        
        present(alertController, animated: true)
    }
}

extension ArchiveRecordsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return recordsData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "VortexRecordCell", for: indexPath) as! VortexRecordCell
        let record = recordsData[indexPath.row]
        cell.configureWithRecord(record)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        return isPad ? 140 : 120
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.deleteRecord(at: indexPath)
            completion(true)
        }
        
        deleteAction.backgroundColor = UIColor(red: 0.90, green: 0.16, blue: 0.22, alpha: 1.0)
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    func deleteRecord(at indexPath: IndexPath) {
        NexusRecordManager.sharedInstance.removeRecord(at: indexPath.row)
        loadRecordsData()
    }
}

class VortexRecordCell: UITableViewCell {
    
    let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor(white: 1.0, alpha: 0.8)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let modeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let scoreLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let tapsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(white: 1.0, alpha: 0.9)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureAppearance()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configureAppearance() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(dateLabel)
        containerView.addSubview(modeLabel)
        containerView.addSubview(scoreLabel)
        containerView.addSubview(tapsLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 0),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 0),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            dateLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            dateLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            dateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            modeLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 8),
            modeLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            scoreLabel.topAnchor.constraint(equalTo: modeLabel.bottomAnchor, constant: 8),
            scoreLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            tapsLabel.topAnchor.constraint(equalTo: modeLabel.bottomAnchor, constant: 8),
            tapsLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])
    }
    
    func configureWithRecord(_ record: OrchestrationGameRecord) {
        dateLabel.text = record.formattedDateString
        
        var modeText = record.selectedMode.rawValue
        if let category = record.categoryName {
            modeText += " - \(category)"
        }
        modeLabel.text = modeText
        
        scoreLabel.text = "Score: \(record.achievedScore)"
        tapsLabel.text = "Taps: \(record.totalTapsCount)"
    }
}

