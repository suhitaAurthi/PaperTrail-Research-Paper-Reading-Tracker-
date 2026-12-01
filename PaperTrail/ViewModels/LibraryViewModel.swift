//
//  LibraryViewModel.swift
//  PaperTrail
//
//  The user's saved papers, stored in Firestore at users/{uid}/bookmarks.
//  Firestore CRUD:
//    Create = save()           -> setData
//    Read   = startListening() -> addSnapshotListener (real-time)
//    Update = updateStatus()   -> updateData
//    Delete = delete()         -> delete
//

import Foundation
import FirebaseFirestore

@MainActor
class LibraryViewModel: ObservableObject {

    // Newest first. The Firestore listener keeps this up to date.
    @Published var savedPapers: [SavedPaper] = []
    @Published var errorMessage: String?

    // The logged-in user's id, and the running Firestore listener.
    private var userID: String?
    private var listener: ListenerRegistration?

    // MARK: - Helpers

    // Firestore document ids cannot contain "/", but every DOI does,
    // e.g. "10.1109/CVPR.2016.90" -> "10.1109_CVPR.2016.90".
    // This ONE function is used for every bookmark document id.
    static func documentID(for doi: String) -> String {
        return doi.replacingOccurrences(of: "/", with: "_")
    }

    // The collection users/{uid}/bookmarks.
    private func bookmarksCollection(for uid: String) -> CollectionReference {
        return Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("bookmarks")
    }

    // MARK: - Read (real-time listener)

    // Called by RootView when a user logs in (or is still logged in at launch).
    func startListening(userID: String) {
        // Already listening for this user? Then there is nothing to do.
        if self.userID == userID && listener != nil {
            return
        }
        stopListening()   // never keep two listeners at once
        self.userID = userID

        listener = bookmarksCollection(for: userID)
            .order(by: "savedAt", descending: true)   // newest first
            .addSnapshotListener { [weak self] snapshot, error in
                // This closure runs now AND every time a bookmark changes.
                guard let self = self else { return }

                if let error = error {
                    self.errorMessage = error.localizedDescription
                    return
                }
                guard let documents = snapshot?.documents else { return }

                var papers: [SavedPaper] = []
                for document in documents {
                    if let savedPaper = SavedPaper(dictionary: document.data()) {
                        papers.append(savedPaper)
                    }
                }
                self.savedPapers = papers
            }
    }

    // Called on logout: removes the listener and clears the library.
    func stopListening() {
        listener?.remove()
        listener = nil
        userID = nil
        savedPapers = []
    }

    // MARK: - Questions the screens ask

    func isSaved(_ paper: Paper) -> Bool {
        return savedPapers.contains { $0.paper.id == paper.id }
    }

    // The reading status of a saved paper, or nil if it is not saved.
    func status(of paper: Paper) -> ReadingStatus? {
        return savedPapers.first { $0.paper.id == paper.id }?.status
    }

    // Counts for the Profile tab.
    var totalCount: Int {
        return savedPapers.count
    }

    var toReadCount: Int {
        return savedPapers.filter { $0.status == .toRead }.count
    }

    var completedCount: Int {
        return savedPapers.filter { $0.status == .completed }.count
    }

    // MARK: - Create / Delete

    // The bookmark button: save if not saved yet, otherwise remove.
    func toggleBookmark(_ paper: Paper) {
        if isSaved(paper) {
            delete(paper)
        } else {
            save(paper)
        }
    }

    // CREATE: users/{uid}/bookmarks/{docId} with setData.
    func save(_ paper: Paper) {
        guard let uid = userID else { return }

        let savedPaper = SavedPaper(paper: paper, status: .toRead)
        var data = savedPaper.toDictionary()
        data["savedAt"] = FieldValue.serverTimestamp()

        let document = bookmarksCollection(for: uid)
            .document(LibraryViewModel.documentID(for: paper.id))

        // Firestore updates the listener right away (even before the server
        // answers), so the bookmark icon changes instantly.
        Task {
            do {
                try await document.setData(data)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // DELETE: removes the bookmark document.
    func delete(_ paper: Paper) {
        guard let uid = userID else { return }

        let document = bookmarksCollection(for: uid)
            .document(LibraryViewModel.documentID(for: paper.id))

        Task {
            do {
                try await document.delete()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Update

    // UPDATE: changes only the "status" field with updateData.
    func updateStatus(_ paper: Paper, to status: ReadingStatus) {
        guard let uid = userID else { return }

        let document = bookmarksCollection(for: uid)
            .document(LibraryViewModel.documentID(for: paper.id))

        Task {
            do {
                try await document.updateData(["status": status.rawValue])
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
