//
//  ReadingStatus.swift
//  PaperTrail
//
//  The two reading states a saved paper can have.
//

import Foundation

// The String raw values are exactly the text we store in Firestore
// and show in the segmented pickers.
enum ReadingStatus: String, CaseIterable, Codable {
    case toRead = "To Read"
    case completed = "Completed"

    // The opposite status. The Library's leading swipe action uses this
    // to flip a paper between To Read and Completed.
    var toggled: ReadingStatus {
        switch self {
        case .toRead:
            return .completed
        case .completed:
            return .toRead
        }
    }

    // SF Symbol shown next to the status in the Library list.
    var iconName: String {
        switch self {
        case .toRead:
            return "clock"
        case .completed:
            return "checkmark.circle.fill"
        }
    }
}
