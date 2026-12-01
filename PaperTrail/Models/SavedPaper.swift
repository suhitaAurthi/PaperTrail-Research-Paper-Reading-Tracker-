//
//  SavedPaper.swift
//  PaperTrail
//
//  A paper the user bookmarked, together with its reading status.
//  This is what one Firestore document in users/{uid}/bookmarks holds.
//

import Foundation

struct SavedPaper: Identifiable {
    var paper: Paper
    var status: ReadingStatus

    // The paper's DOI is unique, so it works as the id.
    var id: String {
        return paper.id
    }

    // Normal init, used when the user saves a new paper.
    init(paper: Paper, status: ReadingStatus) {
        self.paper = paper
        self.status = status
    }

    // Failable init: builds a SavedPaper from a Firestore document dictionary.
    // Returns nil when the required fields (doi, title) are missing.
    init?(dictionary: [String: Any]) {
        guard let doi = dictionary["doi"] as? String,
              let title = dictionary["title"] as? String else {
            return nil
        }

        let authors = dictionary["authors"] as? [String] ?? []
        let year = dictionary["year"] as? Int
        let journal = dictionary["journal"] as? String
        let abstract = dictionary["abstract"] as? String

        // Turn the stored text back into the enum. Default to To Read.
        let statusText = dictionary["status"] as? String ?? ""
        let status = ReadingStatus(rawValue: statusText) ?? .toRead

        self.paper = Paper(id: doi,
                           title: title,
                           authors: authors,
                           year: year,
                           journal: journal,
                           abstract: abstract)
        self.status = status
    }

    // Converts this saved paper into a dictionary for Firestore's setData.
    // Firestore cannot store nil, so optional fields are only added when present.
    // (LibraryViewModel adds the "savedAt" server timestamp before saving.)
    func toDictionary() -> [String: Any] {
        var data: [String: Any] = [
            "doi": paper.id,
            "title": paper.title,
            "authors": paper.authors,
            "status": status.rawValue
        ]
        if let year = paper.year {
            data["year"] = year
        }
        if let journal = paper.journal {
            data["journal"] = journal
        }
        if let abstract = paper.abstract {
            data["abstract"] = abstract
        }
        return data
    }
}
