//
//  CrossrefResponse.swift
//  PaperTrail
//
//  Codable structs that match the JSON returned by
//  https://api.crossref.org/works. JSONDecoder fills them in automatically.
//
//  Shape of the JSON:
//  { "status": "ok", "message": { "items": [ { "DOI": ..., "title": [...], ... } ] } }
//
//  Every field except DOI can be missing, so they are all optionals.
//

import Foundation

// The top level of the response.
struct CrossrefResponse: Codable {
    let status: String?
    let message: CrossrefMessage?
}

// The "message" object holds the list of papers.
struct CrossrefMessage: Codable {
    let items: [CrossrefItem]?
}

// One paper ("work") in Crossref's format.
struct CrossrefItem: Codable {
    let doi: String
    let title: [String]?            // Crossref sends the title as an array
    let author: [CrossrefAuthor]?
    let issued: CrossrefDate?
    let containerTitle: [String]?   // journal or conference name
    let publisher: String?
    let abstract: String?           // contains XML tags like <jats:p>

    // CodingKeys map JSON names that are not valid Swift names.
    enum CodingKeys: String, CodingKey {
        case doi = "DOI"
        case title
        case author
        case issued
        case containerTitle = "container-title"
        case publisher
        case abstract
    }
}

// One author. People have given + family names,
// organisations only have a "name".
struct CrossrefAuthor: Codable {
    let given: String?
    let family: String?
    let name: String?
}

// The publication date, for example { "date-parts": [[2016, 6, 1]] }.
// The first number is the year. Crossref can send [[null]], so the inner
// numbers are optional too.
struct CrossrefDate: Codable {
    let dateParts: [[Int?]]?

    enum CodingKeys: String, CodingKey {
        case dateParts = "date-parts"
    }
}
