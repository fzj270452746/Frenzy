//
//  QuasarTileView.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import UIKit

protocol QuasarTileViewDelegate: AnyObject {
    func tileTapped(_ tileView: QuasarTileView)
    func tileCompleted(_ tileView: QuasarTileView, score: Int)
}

class QuasarTileView: UIView {
    
    let tileAsset: VelocityTileAsset
    var remainingTapsRequired: Int
    
    weak var tapDelegate: QuasarTileViewDelegate?
    
    let tileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let countdownLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 36, weight: .heavy)
        label.textColor = UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 2)
        label.layer.shadowRadius = 4
        label.layer.shadowOpacity = 0.8
        label.alpha = 0
        return label
    }()
    
    init(asset: VelocityTileAsset) {
        self.tileAsset = asset
        self.remainingTapsRequired = asset.numericalValue
        super.init(frame: .zero)
        configureAppearance()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configureAppearance() {
        backgroundColor = UIColor(white: 1.0, alpha: 0.15)
        layer.cornerRadius = 12
        layer.borderWidth = 2
        layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 6
        layer.shadowOpacity = 0.4
        
        // Ensure tile view can receive touches
        isUserInteractionEnabled = true
        
        addSubview(tileImageView)
        addSubview(countdownLabel)
        
        tileImageView.image = tileAsset.imageResource
        tileImageView.isUserInteractionEnabled = false
        countdownLabel.isUserInteractionEnabled = false
        
        NSLayoutConstraint.activate([
            tileImageView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            tileImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            tileImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            tileImageView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            
            countdownLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            countdownLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture))
        tapGesture.cancelsTouchesInView = false
        addGestureRecognizer(tapGesture)
    }
    
    @objc func handleTapGesture() {
        remainingTapsRequired -= 1
        tapDelegate?.tileTapped(self)
        
        displayCountdownAnimation()
        
        if remainingTapsRequired <= 0 {
            tapDelegate?.tileCompleted(self, score: tileAsset.numericalValue * 10)
        }
    }
    
    func registerTap() {
        // This method is called from delegate to sync state
    }
    
    func displayCountdownAnimation() {
        countdownLabel.text = "\(remainingTapsRequired)"
        countdownLabel.alpha = 1.0
        countdownLabel.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
        
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
            self.countdownLabel.transform = .identity
        }) { _ in
            UIView.animate(withDuration: 0.2, delay: 0.1, animations: {
                self.countdownLabel.alpha = 0
                self.countdownLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            })
        }
        
        layer.borderColor = UIColor.white.cgColor
        UIView.animate(withDuration: 0.2) {
            self.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        }
    }
}

