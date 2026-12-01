//
//  PaperAPIService.swift
//  PaperTrail
//
//  Talks to the free Crossref API (no API key needed):
//  GET https://api.crossref.org/works?query.bibliographic=<query>&rows=20&mailto=<email>
//
//  It downloads the JSON with URLSession (async/await), decodes it with
//  JSONDecoder into the Codable structs in CrossrefResponse.swift, and turns
//  every item into our own Paper model.
//

import Foundation

// Errors with readable messages. The Discover tab shows `errorDescription`.
enum PaperAPIError: LocalizedError {
    case badURL
    case badResponse
    case badStatus(Int)

    var errorDescription: String? {
        switch self {
        case .badURL:
            return "Could not build the search address."
        case .badResponse:
            return "The server sent an answer the app could not read."
        case .badStatus(let code):
            return "Crossref returned an error (status code \(code)). Please try again."
        }
    }
}

struct PaperAPIService {

    // CHANGE THIS to your own email address.
    // Crossref asks apps to send a contact email with every request
    // (their "polite pool"). It is not a password and needs no account.
    static let contactEmail = "student@example.com"

    // Searches Crossref by title / keyword and returns up to 20 papers.
    func searchPapers(query: String) async throws -> [Paper] {
        // 1. Build the URL safely. URLComponents encodes spaces and symbols for us.
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.crossref.org"
        components.path = "/works"
        components.queryItems = [
            URLQueryItem(name: "query.bibliographic", value: query),
            URLQueryItem(name: "rows", value: "20"),
            URLQueryItem(name: "mailto", value: PaperAPIService.contactEmail)
        ]

        guard let url = components.url else {
            throw PaperAPIError.badURL
        }

        // 2. Download the data. `await` pauses here until the answer arrives,
        //    without freezing the screen.
        let (data, response) = try await URLSession.shared.data(from: url)

        // 3. Only accept HTTP status 200 (OK).
        guard let httpResponse = response as? HTTPURLResponse else {
            throw PaperAPIError.badResponse
        }
        guard httpResponse.statusCode == 200 else {
            throw PaperAPIError.badStatus(httpResponse.statusCode)
        }

        // 4. Turn the JSON into [Paper].
        return try PaperAPIService.decodePapers(from: data)
    }

    // Decodes Crossref JSON into papers. SampleData uses this SAME function
    // for the offline backup, so both paths share one decoder.
    static func decodePapers(from data: Data) throws -> [Paper] {
        let decoder = JSONDecoder()
        let response = try decoder.decode(CrossrefResponse.self, from: data)

        let items = response.message?.items ?? []
        var papers: [Paper] = []
        for item in items {
            // makePaper returns nil for items without a title, so they are skipped.
            if let paper = makePaper(from: item) {
                papers.append(paper)
            }
        }
        return papers
    }

    // Converts one Crossref item into our Paper model.
    static func makePaper(from item: CrossrefItem) -> Paper? {
        // Skip items without a title.
        guard let rawTitle = item.title?.first else {
            return nil
        }
        let title = cleanText(rawTitle)
        if title.isEmpty {
            return nil
        }

        // Author names: "Given Family", or the organisation name.
        var authors: [String] = []
        for author in item.author ?? [] {
            if let given = author.given, let family = author.family {
                authors.append(given + " " + family)
            } else if let family = author.family {
                authors.append(family)
            } else if let name = author.name {
                authors.append(name)
            }
        }

        // Year: the first number of the first date, e.g. [[2016, 6, 1]] -> 2016.
        var year: Int? = nil
        if let firstDate = item.issued?.dateParts?.first, let firstPart = firstDate.first {
            year = firstPart   // firstPart is still optional because the JSON can say null
        }

        // Journal / conference name, or the publisher if there is none.
        let journal = item.containerTitle?.first ?? item.publisher

        // Abstract without its XML tags. Many start with the word "Abstract".
        var abstract: String? = nil
        if let rawAbstract = item.abstract {
            var cleaned = cleanText(rawAbstract)
            if cleaned.hasPrefix("Abstract ") {
                cleaned = String(cleaned.dropFirst("Abstract ".count))
            }
            if !cleaned.isEmpty {
                abstract = cleaned
            }
        }

        return Paper(id: item.doi,
                     title: title,
                     authors: authors,
                     year: year,
                     journal: journal,
                     abstract: abstract)
    }

    // Removes XML tags such as <jats:p> and tidies the spaces.
    static func cleanText(_ text: String) -> String {
        // 1. Replace every tag with a space using the regex <[^>]+>
        //    ("<", then one or more characters that are not ">", then ">").
        var result = text.replacingOccurrences(of: "<[^>]+>",
                                               with: " ",
                                               options: .regularExpression)
        // 2. Collapse runs of spaces, tabs and new lines into one space.
        result = result.replacingOccurrences(of: "\\s+",
                                             with: " ",
                                             options: .regularExpression)
        // 3. Remove spaces at the start and the end.
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
