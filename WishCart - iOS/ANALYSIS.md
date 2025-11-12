# WishCart iOS Client Analysis

## Project Overview
WishCart is a SwiftUI-based client for browsing fashion products and managing a wishlist backed by a Vapor API. The app launches into `ProductListView`, which displays a grid of products and lets the user toggle favorites that sync to the backend. A dummy `SessionManager` currently supplies a fixed `userID` while the wishlist and product catalogue load asynchronously.【F:WishCart - iOS/WishCart/WishCartApp.swift†L10-L18】【F:WishCart - iOS/WishCart/Manager/SessionManager.swift†L10-L17】【F:WishCart - iOS/WishCart/Views/ProductListView.swift†L24-L70】

## Architecture Breakdown
### Data Models
- `Product` mirrors the backend product payload, adds a local `UUID` for SwiftUI identity, and marks whether the user has favourited the item.【F:WishCart - iOS/WishCart/Model/Product.swift†L11-L42】
- `WishItem` represents wishlist entries returned by the backend and provides the wishlist identifier mapping for API operations.【F:WishCart - iOS/WishCart/Model/WishItem.swift†L13-L24】

### View Model
`ProductsViewModel` orchestrates product fetching, wishlist management, and local state updates. It exposes loading and error bindings for overlays, merges product data with wishlist membership, and wraps mutations (add/remove) in async tasks. Note the duplicate `import Foundation` and the misspelled `isFavourte` property carried through the model.【F:WishCart - iOS/WishCart/ModelView/ProductsViewModel.swift†L8-L125】

### Networking Layer
`APIService` centralizes REST calls against a hard-coded localhost base URL. It offers generic helpers for JSON requests, converts networking errors into domain-specific cases, and exposes typed endpoints for the product catalogue and wishlist actions.【F:WishCart - iOS/WishCart/Service/APIService.swift†L10-L187】

### Views
- `ProductListView` composes the product grid and pushes to `WishListView`, sharing a single view model instance across navigation.【F:WishCart - iOS/WishCart/Views/ProductListView.swift†L24-L70】
- `ProductGridItem` renders each product, including the heart toggle that delegates to the shared view model.【F:WishCart - iOS/WishCart/Views/ProductGridItem.swift†L20-L41】
- `WishListView` displays favourites in a `List`, allows deletions that invoke remote removals, and reloads after each item to stay in sync.【F:WishCart - iOS/WishCart/Views/WishListView.swift†L16-L68】
- Reusable components (`ProductImageView`, `ProductMetaDataView`, `LoadingOverlayView`) encapsulate visual concerns such as remote image loading via `SDWebImageSwiftUI`, metadata layout, and loading/error overlays.【F:WishCart - iOS/WishCart/Views/ProductImageView.swift†L11-L43】【F:WishCart - iOS/WishCart/Views/ProductMetaDataView.swift†L10-L45】【F:WishCart - iOS/WishCart/Views/LoadingOverlayView.swift†L9-L37】

### Utilities
A `Date` extension exists for "new arrival" logic but currently only prints debugging information and is not consumed anywhere in the app.【F:WishCart - iOS/WishCart/Extesnion/Date+Bool.swift†L8-L19】

## Data & Control Flow
1. `WishCartApp` initializes `SessionManager` with a static user and injects it into `ProductListView`.
2. `ProductListView` triggers `loadData` on appear, which concurrently fetches products and the user's wishlist.
3. The view model merges results, marking products as favourited and populating `wishListProducts` for downstream views.
4. Tapping the heart button updates local state immediately, then performs the network mutation to add or remove the item.
5. `WishListView` supports swipe-to-delete, optimistically updating local state and reloading from the server for confirmation.
6. Loading and error states surface through `LoadingOverlayView` overlays and alerts.

## Notable Observations
- Naming inconsistencies (`Extesnion` folder, `isFavourte` flag) may cause confusion or bugs when accessed via key paths.【F:WishCart - iOS/WishCart/Model/Product.swift†L20-L31】【F:WishCart - iOS/WishCart/Views/ProductGridItem.swift†L31-L33】
- `ProductsViewModel` reloads the entire catalogue after each wishlist deletion in `WishListView`, which could be optimized to avoid redundant network calls for batch deletes.【F:WishCart - iOS/WishCart/Views/WishListView.swift†L36-L45】
- The API layer assumes a localhost backend and lacks dependency injection for testability or environment configuration.【F:WishCart - iOS/WishCart/Service/APIService.swift†L60-L113】
- Error handling is user-visible via alerts, but background console `print` statements remain, which might be replaced with logging abstractions for production diagnostics.【F:WishCart - iOS/WishCart/ModelView/ProductsViewModel.swift†L34-L123】
- `Date.isOneWeekAgo` prints directly to the console and is unused; consider either integrating it into the UI (e.g., gating "NEW" badges) or removing the extension.【F:WishCart - iOS/WishCart/Extesnion/Date+Bool.swift†L8-L19】

## Potential Interview Concerns
Recruiters typically look for production-ready patterns, resilience, and polish. The following issues likely stood out during review:

- **Tight coupling to concrete services** – `ProductsViewModel` instantiates `APIService` directly, which prevents dependency injection, mocks, or environment switching. An interviewer would expect protocol abstractions and environment-driven configuration in a take-home project.【F:WishCart - iOS/WishCart/ModelView/ProductsViewModel.swift†L21-L24】【F:WishCart - iOS/WishCart/Service/APIService.swift†L48-L187】
- **State management pitfalls** – `ProductListView` owns the view model while `WishListView` receives a reference that continues to mutate shared arrays. Navigating away or recreating the root view recreates the model, losing state; additionally, `toggleFavourite` launches fire-and-forget tasks without error recovery, so failed network writes silently desync UI from the server.【F:WishCart - iOS/WishCart/Views/ProductListView.swift†L12-L67】【F:WishCart - iOS/WishCart/ModelView/ProductsViewModel.swift†L74-L105】
- **Inefficient wishlist updates** – Deleting a single row in `WishListView` triggers a full `loadData` refresh inside the loop, magnifying latency and backend load. That kind of N+1 network pattern suggests limited attention to performance.【F:WishCart - iOS/WishCart/Views/WishListView.swift†L31-L49】
- **Accessibility & layout rigidity** – Multiple views rely on `UIScreen.main.bounds` for layout rather than adaptive SwiftUI primitives, reducing support for Dynamic Type, multitasking, or different device classes.【F:WishCart - iOS/WishCart/Views/ProductGridItem.swift†L17-L41】【F:WishCart - iOS/WishCart/Views/WishListView.swift†L10-L40】
- **Unpolished details** – Duplicate imports, unused extensions, commented-out previews, and typos indicate a rush. Interviewers often equate these issues with weak attention to detail or limited mastery of SwiftUI tooling.【F:WishCart - iOS/WishCart/ModelView/ProductsViewModel.swift†L8-L11】【F:WishCart - iOS/WishCart/Extesnion/Date+Bool.swift†L8-L19】【F:WishCart - iOS/WishCart/Views/ProductGridItem.swift†L40-L43】
- **Testing and preview gaps** – There are no unit tests or fully configured previews. Because the problem statement mentions a Vapor backend, reviewers anticipate strategies to test the UI in isolation (mock services, sample data), and their absence weakens confidence.【F:WishCart - iOS/WishCart/ModelView/ProductsViewModel.swift†L21-L24】【F:WishCart - iOS/WishCart/Views/ProductGridItem.swift†L40-L43】

Collectively, these patterns signal architectural shortcuts and limited defensive coding, both of which are common reasons for rejection in a senior iOS interview.

## Recommendations
1. **Improve naming and typos**: Rename `isFavourte` to `isFavourite` (or `isFavorite`) and fix the `Extesnion` directory typo to avoid confusion and align with Swift naming conventions.【F:WishCart - iOS/WishCart/Model/Product.swift†L11-L31】
2. **Extract configuration**: Inject the API base URL via environment or build settings to support multiple backends (local, staging, production). Provide protocol-based dependency injection for easier testing.【F:WishCart - iOS/WishCart/Service/APIService.swift†L48-L187】
3. **Optimize wishlist sync**: Batch remote deletions and refresh once, or update local state without re-fetching the entire catalogue for each removal to reduce network load.【F:WishCart - iOS/WishCart/Views/WishListView.swift†L31-L45】
4. **Strengthen error handling**: Surface failures from `toggleFavourite`, reconcile UI state when requests fail, and remove debug prints in favor of structured logging.【F:WishCart - iOS/WishCart/ModelView/ProductsViewModel.swift†L34-L105】
5. **Invest in previews & tests**: Populate SwiftUI previews with mock data, add a lightweight fixtures layer, and exercise the view model through unit tests using a mock `APIServiceProtocol` implementation.
6. **Leverage date utility**: Replace the hard-coded "NEW" badge with logic that checks `addDate` against `Date.isOneWeekAgo` once parsing is available, or remove the unused extension.【F:WishCart - iOS/WishCart/Views/ProductMetaDataView.swift†L33-L39】【F:WishCart - iOS/WishCart/Extesnion/Date+Bool.swift†L8-L19】

