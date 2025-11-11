//
//  EclipseBackgroundView.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import UIKit

class EclipseBackgroundView: UIView {
    
    let backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let overlayVeilView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 0.0, alpha: 0.3)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureLayout()
    }
    
    func configureLayout() {
        // Disable user interaction for background view so it doesn't block touches
        isUserInteractionEnabled = false
        
        addSubview(backgroundImageView)
        addSubview(overlayVeilView)
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            overlayVeilView.topAnchor.constraint(equalTo: topAnchor),
            overlayVeilView.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlayVeilView.trailingAnchor.constraint(equalTo: trailingAnchor),
            overlayVeilView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        
        backgroundImageView.image = UIImage(named: "frenzyImage")
    }
}

