//
//  ZenithCustomButton.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import UIKit

class ZenithCustomButton: UIButton {
    
    enum VortexButtonStyle {
        case primary
        case secondary
        case danger
        case transparent
    }
    
    var buttonStyle: VortexButtonStyle = .primary {
        didSet {
            applyStyleConfiguration()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupInitialConfiguration()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupInitialConfiguration()
    }
    
    func setupInitialConfiguration() {
        layer.cornerRadius = 12
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.3
        titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        applyStyleConfiguration()
    }
    
    func applyStyleConfiguration() {
        switch buttonStyle {
        case .primary:
            backgroundColor = UIColor(red: 0.95, green: 0.26, blue: 0.21, alpha: 1.0)
            setTitleColor(.white, for: .normal)
        case .secondary:
            backgroundColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
            setTitleColor(.white, for: .normal)
        case .danger:
            backgroundColor = UIColor(red: 0.90, green: 0.16, blue: 0.22, alpha: 1.0)
            setTitleColor(.white, for: .normal)
        case .transparent:
            backgroundColor = UIColor(white: 1.0, alpha: 0.2)
            setTitleColor(.white, for: .normal)
            layer.borderWidth = 2
            layer.borderColor = UIColor.white.cgColor
        }
    }
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
                self.alpha = self.isHighlighted ? 0.7 : 1.0
            }
        }
    }
}

class MeridianNavigationButton: UIButton {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureAppearance()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureAppearance()
    }
    
    func configureAppearance() {
        backgroundColor = UIColor(white: 0.0, alpha: 0.4)
        layer.cornerRadius = 20
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.3
        
        let arrowLabel = UILabel()
        arrowLabel.text = "←"
        arrowLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        arrowLabel.textColor = .white
        arrowLabel.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(arrowLabel)
        
        NSLayoutConstraint.activate([
            arrowLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            arrowLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.9, y: 0.9) : .identity
            }
        }
    }
}

