//
//  FrenzyImages.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import Foundation
import UIKit

enum ZephyrTileCategory: String, CaseIterable {
    case bamboo = "ac"
    case character = "bv"
    case circle = "mv"
    
    var displayName: String {
        switch self {
        case .bamboo: return "Bamboo"
        case .character: return "Character"
        case .circle: return "Circle"
        }
    }
}

struct VelocityTileAsset {
    let imageResource: UIImage
    let numericalValue: Int
    let categoryType: ZephyrTileCategory
    
    init(imageName: String, value: Int, category: ZephyrTileCategory) {
        self.imageResource = UIImage(named: imageName) ?? UIImage()
        self.numericalValue = value
        self.categoryType = category
    }
}

class CascadeTileRepository {
    static let sharedInstance = CascadeTileRepository()
    
    let bambooCollection: [VelocityTileAsset]
    let characterCollection: [VelocityTileAsset]
    let circleCollection: [VelocityTileAsset]
    
    private init() {
        bambooCollection = (1...9).map { 
            VelocityTileAsset(imageName: "ac \($0)", value: $0, category: .bamboo)
        }
        
        characterCollection = (1...9).map {
            VelocityTileAsset(imageName: "bv \($0)", value: $0, category: .character)
        }
        
        circleCollection = (1...9).map {
            VelocityTileAsset(imageName: "mv \($0)", value: $0, category: .circle)
        }
    }
    
    func fetchTilesForCategory(_ category: ZephyrTileCategory) -> [VelocityTileAsset] {
        switch category {
        case .bamboo: return bambooCollection
        case .character: return characterCollection
        case .circle: return circleCollection
        }
    }
    
    func fetchAllTiles() -> [VelocityTileAsset] {
        return bambooCollection + characterCollection + circleCollection
    }
    
    func fetchRandomTilesForCategory(_ category: ZephyrTileCategory, count: Int) -> [VelocityTileAsset] {
        let tiles = fetchTilesForCategory(category)
        var result: [VelocityTileAsset] = []
        for _ in 0..<count {
            if let randomTile = tiles.randomElement() {
                result.append(randomTile)
            }
        }
        return result
    }
    
    func fetchRandomMixedTiles(count: Int) -> [VelocityTileAsset] {
        let allTiles = fetchAllTiles()
        var result: [VelocityTileAsset] = []
        for _ in 0..<count {
            if let randomTile = allTiles.randomElement() {
                result.append(randomTile)
            }
        }
        return result
    }
}


