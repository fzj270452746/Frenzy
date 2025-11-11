//
//  InstructionRulesViewController.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import UIKit

class InstructionRulesViewController: UIViewController {
    
    let eclipseBackground = EclipseBackgroundView()
    let meridianBackButton = MeridianNavigationButton()
    
    let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.showsVerticalScrollIndicator = true
        scroll.indicatorStyle = .white
        return scroll
    }()
    
    let contentStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "How to Play"
        label.font = UIFont.systemFont(ofSize: 36, weight: .heavy)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureInterface()
        configureLayoutConstraints()
        populateRulesContent()
    }
}

extension InstructionRulesViewController {
    
    func configureInterface() {
        view.addSubview(eclipseBackground)
        eclipseBackground.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(meridianBackButton)
        meridianBackButton.translatesAutoresizingMaskIntoConstraints = false
        meridianBackButton.addTarget(self, action: #selector(handleBackNavigation), for: .touchUpInside)
        
        view.addSubview(titleLabel)
        view.addSubview(scrollView)
        scrollView.addSubview(contentStackView)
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
            
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentStackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 30),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -30),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -30),
            contentStackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -60)
        ])
    }
    
    func populateRulesContent() {
        let rules = [
            ("Goal", "Tap mahjong tiles to clear them within 60 seconds and achieve the highest score possible."),
            ("Tile Values", "Each mahjong tile has a numerical value from 1 to 9. This value determines how many times you need to tap it."),
            ("Tapping", "Tap a tile multiple times equal to its value:\n• Value 5 = Tap 5 times\n• Value 9 = Tap 9 times\n• Value 1 = Tap once"),
            ("Countdown Display", "Each time you tap a tile, you'll see the remaining taps needed displayed as a countdown number."),
            ("Tile Completion", "When you complete all required taps, the tile explodes with a spectacular animation and you earn points!"),
            ("Scoring", "Each tile is worth points based on its value:\nTile Value × 10 = Score\n• Value 9 = 90 points\n• Value 5 = 50 points"),
            ("Time Limit", "You have 60 seconds to tap as many tiles as possible. Keep an eye on the countdown timer!"),
            ("Game Modes", "• Single Type Mode: Play with one type of mahjong tiles (Bamboo, Character, or Circle)\n• Mixed Types Mode: Play with all three types mixed together")
           
        ]
        
        for (title, description) in rules {
            let ruleCard = createRuleCard(title: title, description: description)
            contentStackView.addArrangedSubview(ruleCard)
        }
    }
    
    func createRuleCard(title: String, description: String) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        container.layer.cornerRadius = 16
        container.layer.borderWidth = 1.5
        container.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textColor = UIColor(white: 1.0, alpha: 0.9)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(titleLabel)
        container.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            descriptionLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
        ])
        
        return container
    }
    
    @objc func handleBackNavigation() {
        navigationController?.popViewController(animated: true)
    }
}

