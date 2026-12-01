//
//  Paper.swift
//  PaperTrail
//
//  The app's own model for one research paper. The Crossref API data and the
//  Firestore data are both turned into this simple struct.
//

import Foundation

// Identifiable: List and ForEach can tell the rows apart by `id`.
// Hashable:     NavigationLink(value:) needs it to open the details screen.
// Codable:      the struct can be turned into / read from JSON.
struct Paper: Identifiable, Hashable, Codable {
    let id: String          // the DOI, for example "10.1109/CVPR.2016.90"
    let title: String
    let authors: [String]
    let year: Int?          // optional: some papers have no date
    let journal: String?    // journal, conference or publisher name
    let abstract: String?   // optional: many papers have no abstract

    // "First Author, Second Author et al." for the list rows.
    var authorsShort: String {
        if authors.isEmpty {
            return "Unknown authors"
        }
        let firstTwo = authors.prefix(2).joined(separator: ", ")
        if authors.count > 2 {
            return firstTwo + " et al."
        }
        return firstTwo
    }

    // All authors, used on the details screen.
    var authorsFull: String {
        if authors.isEmpty {
            return "Unknown authors"
        }
        return authors.joined(separator: ", ")
    }

    // The year as text, or a fallback when the date is missing.
    var yearText: String {
        if let year = year {
            return String(year)
        }
        return "Year unknown"
    }

    // https://doi.org/<DOI> opens the paper on the publisher's website.
    // Some DOIs contain characters like < > that are not allowed in a URL,
    // so we percent-encode the DOI first.
    var doiURL: URL? {
        let encodedDOI = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
        return URL(string: "https://doi.org/" + encodedDOI)
    }
}
