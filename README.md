# PaperTrail

**PaperTrail** is an iOS research-paper reading tracker built with SwiftUI and Firebase. It lets users search academic papers through Crossref, bookmark them, track reading progress, and keep that information synchronized across devices.

<p align="center">
  <img src="Screenshots/overview.png" alt="PaperTrail app overview" width="900">
</p>

## Features

- Email/password authentication with Firebase Authentication
- Persistent login sessions
- Crossref search by title or keyword
- Paper metadata, abstract, DOI, year, journal, and DOI link
- Personal bookmark library stored in Cloud Firestore
- Real-time library synchronization
- **To Read** and **Completed** reading statuses
- Swipe right to change status and swipe left to delete
- Library filters for All, To Read, and Completed
- Account profile with saved-paper and reading counts
- Built-in sample papers when Crossref is unavailable
- Loading, retry, validation, and Firebase error states

## App Screens

| Login and account creation | Discover and search |
|---|---|
| <img src="Screenshots/01-login.png" alt="Login screen" width="260"> | <img src="Screenshots/03-discover.png" alt="Discover screen" width="260"> |

| Paper details and abstract | Personal library |
|---|---|
| <img src="Screenshots/05-details.png" alt="Paper details screen" width="260"> | <img src="Screenshots/07-library.png" alt="Library screen" width="260"> |

| Profile and reading counts | Offline fallback |
|---|---|
| <img src="Screenshots/11-profile.png" alt="Profile screen" width="260"> | <img src="Screenshots/12-offline-error.png" alt="Offline error screen" width="260"> |

More screenshots are available in [`Screenshots/`](Screenshots/), including account creation, search results, abstract view, swipe actions, filters, and sample papers.

## Technology

| Area | Technology |
|---|---|
| UI | SwiftUI |
| Language | Swift 5 |
| Minimum deployment | iOS 16.0 |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Paper search | Crossref REST API |
| Networking | `URLSession` with async/await |
| Data format | `Codable` |
| Dependencies | Firebase iOS SDK 10.24.0 |
| IDE | Xcode 14.1 or newer |

## How It Works

### 1. Authentication

The app creates or signs in to a Firebase user with an email and password. The authentication listener in `AuthViewModel` maintains the current session, so a previously signed-in user is returned directly to the main tab interface after app restart.

### 2. Paper discovery

The Discover tab sends a bibliographic search to Crossref:

```text
https://api.crossref.org/works?query.bibliographic=<query>&rows=20&mailto=<email>
```

Crossref JSON is decoded into the app's `Paper` model. XML tags and extra whitespace in abstracts are cleaned before display.

### 3. Saving papers

When a paper is bookmarked, it is stored under the current user's Firestore document:

```text
users/{uid}/bookmarks/{documentId}
```

Each DOI becomes the bookmark identity. `/` characters in a DOI are replaced with `_` to produce a valid Firestore document ID.

### 4. Reading progress

Saved papers have one of two statuses:

- `To Read`
- `Completed`

The Library listener updates the UI in real time after status changes, deletions, or additions.

### 5. Offline state

If Crossref cannot be reached, the Discover screen offers:

- **Retry** - repeat the Crossref request
- **Load sample papers** - display five built-in papers without network access

The sample-paper fallback is independent of Firebase, but authentication and saving a paper still require Firebase.

## Requirements

- macOS with Xcode 14.1 or newer
- iOS 16.0 or newer
- An Apple Developer account only if deploying to a physical device
- A Firebase project
- Internet access for Firebase and Crossref

> Windows and Linux do not include Xcode or the iOS Simulator. This project must be opened and built on macOS.

## Setup

### 1. Clone the repository

```bash
git clone https://github.com/suhitaAurthi/PaperTrail-Research-Paper-Reading-Tracker-.git
cd PaperTrail-Research-Paper-Reading-Tracker-
```

Open `PaperTrail.xcodeproj` in Xcode.

### 2. Create a Firebase project

1. Open [Firebase Console](https://console.firebase.google.com/).
2. Create a project or select an existing project.
3. Add an iOS app.
4. Use `com.example.PaperTrail` as the bundle ID if you have not changed it in Xcode.
5. Download `GoogleService-Info.plist`.
6. Add the downloaded file to the top-level `PaperTrail` group in Xcode.
7. Enable **Copy items if needed** and add it to the **PaperTrail** target.

The app configures Firebase from `GoogleService-Info.plist` during launch.

### 3. Enable Firebase Authentication

In Firebase Console:

1. Open **Authentication**.
2. Select **Get started**.
3. Open **Sign-in method**.
4. Enable **Email/Password**.

### 4. Enable Cloud Firestore

In Firebase Console:

1. Open **Firestore Database**.
2. Create a database.
3. Choose a location and production or test mode for initial development.

For development only, a temporary test mode rule is convenient. Before publishing, replace it with rules that require authenticated access and restrict every read/write to the signed-in user's document.

Recommended ownership-based rules:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;

      match /bookmarks/{bookmarkId} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
    }
  }
}
```

Deploy rules through Firebase Console or the Firebase CLI.

### 5. Set the Crossref contact email

Crossref recommends identifying a contact address through the `mailto` request parameter. Before release, replace the placeholder in [`PaperAPIService.swift`](PaperTrail/Services/PaperAPIService.swift):

```swift
static let contactEmail = "student@example.com"
```

Use a real, project-owned contact email.

### 6. Run the app

1. Open `PaperTrail.xcodeproj`.
2. Wait for Swift Package Manager to resolve Firebase packages.
3. Select an iOS 16.0+ simulator or connected device.
4. Press **Cmd+R** or choose **Product > Run**.

Create an account from the app, search for a paper, open its details, and tap the bookmark icon to add it to the Library.

## Firestore Data Model

The account document is created during registration:

```text
users/{uid}
├── email: String
└── createdAt: Timestamp
```

Each bookmark is a separate document:

```text
users/{uid}/bookmarks/{documentId}
├── doi: String
├── title: String
├── authors: [String]
├── year: Number (optional)
├── journal: String (optional)
├── abstract: String (optional)
├── status: "To Read" | "Completed"
└── savedAt: Timestamp
```

## Project Structure

```text
PaperTrail/
├── Models/
│   ├── Paper.swift
│   ├── ReadingStatus.swift
│   ├── SavedPaper.swift
│   └── CrossrefResponse.swift
├── Services/
│   ├── PaperAPIService.swift
│   └── SampleData.swift
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── DiscoverViewModel.swift
│   └── LibraryViewModel.swift
└── Views/
    ├── LoginView.swift
    ├── MainTabView.swift
    ├── DiscoverView.swift
    ├── LibraryView.swift
    ├── ProfileView.swift
    └── PaperDetailView.swift
```

## Troubleshooting

### Firebase configuration error

Confirm that `GoogleService-Info.plist` is present in the project, included in the PaperTrail target, and downloaded from the same Firebase project that owns the app registration.

### Authentication failures

Confirm that Email/Password sign-in is enabled and that the entered password has at least six characters.

### Firestore permission denied

Confirm that Firestore rules allow the signed-in user's UID to access `users/{uid}` and `users/{uid}/bookmarks`.

### Package resolution failures

In Xcode, choose **File > Packages > Reset Package Caches**, then resolve packages again.

### Crossref returns no results or an error

Check the network connection, retry the request, or use **Load sample papers** to inspect the UI without network access.

## Repository

- Source: [suhitaAurthi/PaperTrail-Research-Paper-Reading-Tracker-](https://github.com/suhitaAurthi/PaperTrail-Research-Paper-Reading-Tracker-.git)
