//
//  TempestGameplayViewController.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import UIKit

class TempestGameplayViewController: UIViewController {
    
    var selectedMode: AvalancheGameMode = .mixedCategories
    var selectedCategory: ZephyrTileCategory?
    
    let eclipseBackground = EclipseBackgroundView()
    
    var chronosTimer: Timer?
    var remainingDuration = 60
    var cumulativeScore = 0
    var totalTapsExecuted = 0
    
    var activeTileViews: [QuasarTileView] = []
    
    let meridianBackButton = MeridianNavigationButton()
    
    let chronosLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.monospacedDigitSystemFont(ofSize: 32, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 2)
        label.layer.shadowRadius = 4
        label.layer.shadowOpacity = 0.6
        return label
    }()
    
    let scoreLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let tapsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.showsVerticalScrollIndicator = true
        scroll.showsHorizontalScrollIndicator = false
        scroll.indicatorStyle = .white
        scroll.bounces = true
        scroll.isUserInteractionEnabled = true
        scroll.delaysContentTouches = false
        scroll.clipsToBounds = true
        return scroll
    }()
    
    let tileContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isUserInteractionEnabled = true
        view.clipsToBounds = false
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureInterface()
        configureLayoutConstraints()
        initializeGameSession()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        chronosTimer?.invalidate()
    }
}

extension TempestGameplayViewController {
    
    func configureInterface() {
        view.addSubview(eclipseBackground)
        eclipseBackground.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(scrollView)
        scrollView.addSubview(tileContainerView)
        
        view.addSubview(meridianBackButton)
        meridianBackButton.translatesAutoresizingMaskIntoConstraints = false
        meridianBackButton.addTarget(self, action: #selector(handleBackNavigation), for: .touchUpInside)
        
        view.addSubview(chronosLabel)
        view.addSubview(scoreLabel)
        view.addSubview(tapsLabel)
        
        updateDisplayLabels()
    }
    
    func configureLayoutConstraints() {
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        let topMargin: CGFloat = isPad ? 80 : 60
        
        NSLayoutConstraint.activate([
            eclipseBackground.topAnchor.constraint(equalTo: view.topAnchor),
            eclipseBackground.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            eclipseBackground.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            eclipseBackground.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            meridianBackButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            meridianBackButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            meridianBackButton.widthAnchor.constraint(equalToConstant: 40),
            meridianBackButton.heightAnchor.constraint(equalToConstant: 40),
            
            chronosLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: topMargin),
            chronosLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            scoreLabel.topAnchor.constraint(equalTo: chronosLabel.bottomAnchor, constant: 20),
            scoreLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            scoreLabel.trailingAnchor.constraint(equalTo: view.centerXAnchor, constant: -10),
            
            tapsLabel.topAnchor.constraint(equalTo: chronosLabel.bottomAnchor, constant: 20),
            tapsLabel.leadingAnchor.constraint(equalTo: view.centerXAnchor, constant: 10),
            tapsLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            scrollView.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 30),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            tileContainerView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            tileContainerView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            tileContainerView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            tileContainerView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            tileContainerView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40)
        ])
    }
    
    func initializeGameSession() {
        generateTileArrangement()
        commenceChronosCountdown()
    }
    
    func generateTileArrangement() {
        let repository = CascadeTileRepository.sharedInstance
        let tileCount = 20
        
        let tileAssets: [VelocityTileAsset]
        
        switch selectedMode {
        case .singleCategory:
            guard let category = selectedCategory else { return }
            tileAssets = repository.fetchRandomTilesForCategory(category, count: tileCount)
        case .mixedCategories:
            tileAssets = repository.fetchRandomMixedTiles(count: tileCount)
        }
        
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        let columns = isPad ? 5 : 4
        let tileSize: CGFloat = isPad ? 120 : 80
        let spacing: CGFloat = isPad ? 20 : 12
        
        for (index, asset) in tileAssets.enumerated() {
            let row = index / columns
            let col = index % columns
            
            let tileView = QuasarTileView(asset: asset)
            tileView.translatesAutoresizingMaskIntoConstraints = false
            tileView.tapDelegate = self
            
            tileContainerView.addSubview(tileView)
            
            NSLayoutConstraint.activate([
                tileView.widthAnchor.constraint(equalToConstant: tileSize),
                tileView.heightAnchor.constraint(equalToConstant: tileSize * 1.3),
                tileView.leadingAnchor.constraint(equalTo: tileContainerView.leadingAnchor, constant: CGFloat(col) * (tileSize + spacing)),
                tileView.topAnchor.constraint(equalTo: tileContainerView.topAnchor, constant: CGFloat(row) * (tileSize * 1.3 + spacing))
            ])
            
            activeTileViews.append(tileView)
            
            tileView.alpha = 0
            tileView.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
            
            UIView.animate(withDuration: 0.5, delay: Double(index) * 0.05, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: [.curveEaseOut, .allowUserInteraction]) {
                tileView.alpha = 1
                tileView.transform = .identity
            }
        }
        
        // Calculate required height for all tiles
        let totalRows = (tileCount + columns - 1) / columns
        let requiredHeight = CGFloat(totalRows) * (tileSize * 1.3) + CGFloat(totalRows - 1) * spacing
        
        // Remove old height constraint if exists
        tileContainerView.constraints.forEach { constraint in
            if constraint.firstAttribute == .height {
                tileContainerView.removeConstraint(constraint)
            }
        }
        
        // Add height constraint to tileContainerView
        let heightConstraint = tileContainerView.heightAnchor.constraint(equalToConstant: requiredHeight)
        heightConstraint.isActive = true
        
        // Update layout to ensure scrollView content size is calculated correctly
        view.layoutIfNeeded()
    }
    
    func commenceChronosCountdown() {
        chronosTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.remainingDuration -= 1
            self.updateDisplayLabels()
            
            if self.remainingDuration <= 0 {
                self.concludeGameSession()
            }
        }
    }
    
    func updateDisplayLabels() {
        chronosLabel.text = String(format: "%02d:%02d", remainingDuration / 60, remainingDuration % 60)
        scoreLabel.text = "Score: \(cumulativeScore)"
        tapsLabel.text = "Taps: \(totalTapsExecuted)"
    }
    
    func concludeGameSession() {
        chronosTimer?.invalidate()
        
        let categoryName = selectedMode == .singleCategory ? selectedCategory?.displayName : nil
        
        let record = OrchestrationGameRecord(
            orchestrationIdentifier: UUID().uuidString,
            timestampEpoch: Date().timeIntervalSince1970,
            totalTapsCount: totalTapsExecuted,
            achievedScore: cumulativeScore,
            selectedMode: selectedMode,
            categoryName: categoryName
        )
        
        NexusRecordManager.sharedInstance.appendNewRecord(record)
        
        presentCompletionDialog()
    }
    
    func presentCompletionDialog() {
        let alertController = UIAlertController(
            title: "Time's Up!",
            message: "Score: \(cumulativeScore)\nTotal Taps: \(totalTapsExecuted)",
            preferredStyle: .alert
        )
        
        let playAgainAction = UIAlertAction(title: "Play Again", style: .default) { [weak self] _ in
            self?.resetGameSession()
        }
        
        let mainMenuAction = UIAlertAction(title: "Main Menu", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }
        
        alertController.addAction(playAgainAction)
        alertController.addAction(mainMenuAction)
        
        present(alertController, animated: true)
    }
    
    func resetGameSession() {
        chronosTimer?.invalidate()
        remainingDuration = 60
        cumulativeScore = 0
        totalTapsExecuted = 0
        
        activeTileViews.forEach { $0.removeFromSuperview() }
        activeTileViews.removeAll()
        
        updateDisplayLabels()
        initializeGameSession()
    }
    
    func initiateNextRound() {
        // Show brief congratulations message
        let congratsLabel = UILabel()
        congratsLabel.text = "Round Complete!"
        congratsLabel.font = UIFont.systemFont(ofSize: 36, weight: .heavy)
        congratsLabel.textColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        congratsLabel.textAlignment = .center
        congratsLabel.translatesAutoresizingMaskIntoConstraints = false
        congratsLabel.alpha = 0
        congratsLabel.layer.shadowColor = UIColor.black.cgColor
        congratsLabel.layer.shadowOffset = CGSize(width: 0, height: 3)
        congratsLabel.layer.shadowRadius = 6
        congratsLabel.layer.shadowOpacity = 0.8
        
        view.addSubview(congratsLabel)
        
        NSLayoutConstraint.activate([
            congratsLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            congratsLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        // Animate congratulations message
        UIView.animate(withDuration: 0.3, animations: {
            congratsLabel.alpha = 1.0
            congratsLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.2, delay: 0.5, animations: {
                congratsLabel.alpha = 0
                congratsLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            }) { _ in
                congratsLabel.removeFromSuperview()
                // Generate new tiles after animation
                self.generateTileArrangement()
            }
        }
    }
    
    @objc func handleBackNavigation() {
        chronosTimer?.invalidate()
        
        let alertController = UIAlertController(
            title: "Exit Game?",
            message: "Your progress will be lost.",
            preferredStyle: .alert
        )
        
        let exitAction = UIAlertAction(title: "Exit", style: .destructive) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }
        
        let cancelAction = UIAlertAction(title: "Continue", style: .cancel) { [weak self] _ in
            self?.commenceChronosCountdown()
        }
        
        alertController.addAction(exitAction)
        alertController.addAction(cancelAction)
        
        present(alertController, animated: true)
    }
}

extension TempestGameplayViewController: QuasarTileViewDelegate {
    
    func tileTapped(_ tileView: QuasarTileView) {
        totalTapsExecuted += 1
        tileView.registerTap()
        updateDisplayLabels()
        
        UIView.animate(withDuration: 0.1, animations: {
            tileView.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                tileView.transform = .identity
            }
        }
    }
    
    func tileCompleted(_ tileView: QuasarTileView, score: Int) {
        cumulativeScore += score
        updateDisplayLabels()
        
        if let index = activeTileViews.firstIndex(of: tileView) {
            activeTileViews.remove(at: index)
        }
        
        executeExplosionAnimation(at: tileView)
        
        // Check if all tiles are completed
        if activeTileViews.isEmpty {
            initiateNextRound()
        }
    }
    
    func executeExplosionAnimation(at tileView: QuasarTileView) {
        let explosionParticles = (0..<12).map { _ -> UIView in
            let particle = UIView()
            particle.backgroundColor = [UIColor.red, UIColor.orange, UIColor.yellow, UIColor.white].randomElement()
            let size = CGFloat.random(in: 8...16)
            particle.frame = CGRect(x: 0, y: 0, width: size, height: size)
            particle.layer.cornerRadius = size / 2
            particle.center = tileView.center
            return particle
        }
        
        explosionParticles.forEach { view.addSubview($0) }
        
        UIView.animate(withDuration: 0.3, animations: {
            tileView.alpha = 0
            tileView.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        }) { _ in
            tileView.removeFromSuperview()
        }
        
        explosionParticles.forEach { particle in
            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 50...100)
            let endX = particle.center.x + cos(angle) * distance
            let endY = particle.center.y + sin(angle) * distance
            
            UIView.animate(withDuration: 0.6, delay: 0, options: .curveEaseOut, animations: {
                particle.center = CGPoint(x: endX, y: endY)
                particle.alpha = 0
                particle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            }) { _ in
                particle.removeFromSuperview()
            }
        }
    }
}

