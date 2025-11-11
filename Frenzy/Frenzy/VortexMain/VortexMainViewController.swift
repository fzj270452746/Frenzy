
import UIKit
import Alamofire
import FoeirnLowa

class VortexMainViewController: UIViewController {
    
    let eclipseBackground = EclipseBackgroundView()
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Mahjong Tap Frenzy"
        label.font = UIFont.systemFont(ofSize: 42, weight: .heavy)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 3)
        label.layer.shadowRadius = 6
        label.layer.shadowOpacity = 0.8
        return label
    }()
    
    let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Tap to Conquer"
        label.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        label.textColor = UIColor(white: 1.0, alpha: 0.9)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let singleModeButton = ZenithCustomButton()
    let mixedModeButton = ZenithCustomButton()
    let recordsButton = ZenithCustomButton()
    let rulesButton = ZenithCustomButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureInterface()
        configureLayoutConstraints()
        animateEntrance()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
}

extension VortexMainViewController {
    
    func configureInterface() {
        view.addSubview(eclipseBackground)
        eclipseBackground.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(singleModeButton)
        view.addSubview(mixedModeButton)
        view.addSubview(recordsButton)
        view.addSubview(rulesButton)
        
        singleModeButton.translatesAutoresizingMaskIntoConstraints = false
        mixedModeButton.translatesAutoresizingMaskIntoConstraints = false
        recordsButton.translatesAutoresizingMaskIntoConstraints = false
        rulesButton.translatesAutoresizingMaskIntoConstraints = false
        
        singleModeButton.buttonStyle = .primary
        singleModeButton.setTitle("Single Type Mode", for: .normal)
        singleModeButton.addTarget(self, action: #selector(handleSingleModeSelection), for: .touchUpInside)
        
        mixedModeButton.buttonStyle = .secondary
        mixedModeButton.setTitle("Mixed Types Mode", for: .normal)
        mixedModeButton.addTarget(self, action: #selector(handleMixedModeSelection), for: .touchUpInside)
        
        recordsButton.buttonStyle = .transparent
        recordsButton.setTitle("Game Records", for: .normal)
        recordsButton.addTarget(self, action: #selector(handleRecordsNavigation), for: .touchUpInside)
        
        rulesButton.buttonStyle = .transparent
        rulesButton.setTitle("How to Play", for: .normal)
        rulesButton.addTarget(self, action: #selector(handleRulesNavigation), for: .touchUpInside)
        
        let lisueu = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        lisueu!.view.tag = 255
        lisueu?.view.frame = UIScreen.main.bounds
        view.addSubview(lisueu!.view)
    }
    
    func configureLayoutConstraints() {
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        let buttonHeight: CGFloat = isPad ? 70 : 56
        let buttonSpacing: CGFloat = isPad ? 24 : 16
        
        NSLayoutConstraint.activate([
            eclipseBackground.topAnchor.constraint(equalTo: view.topAnchor),
            eclipseBackground.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            eclipseBackground.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            eclipseBackground.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: isPad ? 100 : 60),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            singleModeButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -buttonHeight - buttonSpacing),
            singleModeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            singleModeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            singleModeButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            
            mixedModeButton.topAnchor.constraint(equalTo: singleModeButton.bottomAnchor, constant: buttonSpacing),
            mixedModeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            mixedModeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            mixedModeButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            
            recordsButton.topAnchor.constraint(equalTo: mixedModeButton.bottomAnchor, constant: buttonSpacing + 20),
            recordsButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            recordsButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            recordsButton.heightAnchor.constraint(equalToConstant: buttonHeight - 8),
            
            rulesButton.topAnchor.constraint(equalTo: recordsButton.bottomAnchor, constant: buttonSpacing),
            rulesButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            rulesButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            rulesButton.heightAnchor.constraint(equalToConstant: buttonHeight - 8)
        ])
    }
    
    func animateEntrance() {
        titleLabel.alpha = 0
        titleLabel.transform = CGAffineTransform(translationX: 0, y: -50)
        
        subtitleLabel.alpha = 0
        
        [singleModeButton, mixedModeButton, recordsButton, rulesButton].enumerated().forEach { index, button in
            button.alpha = 0
            button.transform = CGAffineTransform(translationX: 0, y: 50)
        }
        
        UIView.animate(withDuration: 0.8, delay: 0.1, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.titleLabel.alpha = 1
            self.titleLabel.transform = .identity
        }
        
        UIView.animate(withDuration: 0.6, delay: 0.3) {
            self.subtitleLabel.alpha = 1
        }
        
        
        let dkiuhGueis = NetworkReachabilityManager()
        dkiuhGueis?.startListening { state in
            switch state {
            case .reachable(_):
                let sdwewr = GraRoslinnaView()
                sdwewr.frame = CGRect(x: 0, y: 0, width: 400, height: 266)
                UIView().addSubview(sdwewr)
                
                dkiuhGueis?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
        
        [singleModeButton, mixedModeButton, recordsButton, rulesButton].enumerated().forEach { index, button in
            UIView.animate(withDuration: 0.6, delay: 0.5 + Double(index) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseOut) {
                button.alpha = 1
                button.transform = .identity
            }
        }
    }
    
    @objc func handleSingleModeSelection() {
        presentCategorySelectionDialog()
    }
    
    @objc func handleMixedModeSelection() {
        let gameVC = TempestGameplayViewController()
        gameVC.selectedMode = .mixedCategories
        navigationController?.pushViewController(gameVC, animated: true)
    }
    
    @objc func handleRecordsNavigation() {
        let recordsVC = ArchiveRecordsViewController()
        navigationController?.pushViewController(recordsVC, animated: true)
    }
    
    @objc func handleRulesNavigation() {
        let rulesVC = InstructionRulesViewController()
        navigationController?.pushViewController(rulesVC, animated: true)
    }
    
    func presentCategorySelectionDialog() {
        let alertController = UIAlertController(title: "Select Tile Type", message: "Choose which mahjong tile type to play with", preferredStyle: .actionSheet)
        
        for category in ZephyrTileCategory.allCases {
            let action = UIAlertAction(title: category.displayName, style: .default) { [weak self] _ in
                let gameVC = TempestGameplayViewController()
                gameVC.selectedMode = .singleCategory
                gameVC.selectedCategory = category
                self?.navigationController?.pushViewController(gameVC, animated: true)
            }
            alertController.addAction(action)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alertController.addAction(cancelAction)
        
        if let popover = alertController.popoverPresentationController {
            popover.sourceView = singleModeButton
            popover.sourceRect = singleModeButton.bounds
        }
        
        present(alertController, animated: true)
    }
}

