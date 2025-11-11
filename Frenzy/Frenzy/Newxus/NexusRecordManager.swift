//
//  NexusRecordManager.swift
//  Frenzy
//
//  Created by Zhao on 2025/11/6.
//

import Foundation

enum AvalancheGameMode: String, Codable {
    case singleCategory = "Single Type"
    case mixedCategories = "Mixed Types"
}

struct OrchestrationGameRecord: Codable {
    let orchestrationIdentifier: String
    let timestampEpoch: TimeInterval
    let totalTapsCount: Int
    let achievedScore: Int
    let selectedMode: AvalancheGameMode
    let categoryName: String?
    
    var formattedDateString: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM dd, yyyy HH:mm"
        return dateFormatter.string(from: Date(timeIntervalSince1970: timestampEpoch))
    }
}

class NexusRecordManager {
    static let sharedInstance = NexusRecordManager()
    
    let persistenceKey = "VelocityGameRecordsArchive"
    
    var archivedRecords: [OrchestrationGameRecord] {
        get {
            guard let encodedData = UserDefaults.standard.data(forKey: persistenceKey),
                  let decodedRecords = try? JSONDecoder().decode([OrchestrationGameRecord].self, from: encodedData) else {
                return []
            }
            return decodedRecords.sorted { $0.timestampEpoch > $1.timestampEpoch }
        }
        set {
            if let encodedData = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(encodedData, forKey: persistenceKey)
            }
        }
    }
    
    func appendNewRecord(_ record: OrchestrationGameRecord) {
        var currentRecords = archivedRecords
        currentRecords.append(record)
        archivedRecords = currentRecords
    }
    
    func removeRecord(at index: Int) {
        var currentRecords = archivedRecords
        guard index >= 0 && index < currentRecords.count else { return }
        currentRecords.remove(at: index)
        archivedRecords = currentRecords
    }
    
    func clearAllRecords() {
        archivedRecords = []
    }
}

