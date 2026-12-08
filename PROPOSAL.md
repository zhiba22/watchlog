# PROPOSAL: WatchLog

**Author:** Zhibek Serikzhan (solo project, approved by the instructor — date: ____)
**Relationship to Lab 2:** by agreement with the instructor (date: ____), Lab 2 and the Final are one codebase. Lab 2 (R1–R45) is the preparation stage; the Final extends it to F1–F18.

## 1. The user and the sentence

A student who watches several TV series at once keeps one list of what they plan to watch, are watching and have finished, with progress and a rating for each, and finds new shows through search.

## 2. Features (each a folder under `lib/features/`, owner: Zhibek)

| Feature | What it covers |
|---|---|
| `shows` | Catalogue from the public API: paged browsing, search-as-you-type, show detail |
| `watchlist` | The user's own collection, full CRUD: add from a show, edit progress, rate, delete |
| `account` | Login / token, settings (dark mode, default status filter), profile photo, sign out |

## 3. Screens (8)

1. **Login** — validation, disabled button in flight, server error shown
2. **Shows list** — search + paged list, grid at 600 px; loading · error with Retry · empty · data; stale banner offline
3. **Show detail** — nested objects (rating, network, image, schedule), "Add to watchlist", link to the official site via `url_launcher`
4. **My watchlist** — status filter chips; the four states; swipe to delete with confirmation
5. **Entry detail** — joins the entry with its show (poster, network, next episode info); progress as a derived value
6. **Entry form** — create and edit in one screen: status dropdown, date picker, episodes watched, rating, review; `PopScope` on a dirty form
7. **Settings / profile** — dark mode, default filter, profile photo with the permission flow, sign out
8. **About** — version, build mode, environment, host

First launch: an empty watchlist shows a sentence and an action ("Find your first show").

## 4. Data

- **Catalogue (public, read-only):** TVMaze — `GET /shows?page=N` (real paging), `GET /search/shows?q=`, `GET /shows/:id`.
  `Show(id, name, genres, status, premiered?, rating{average?}, network{name, country{name}}?, image{medium, original}?, officialSite?, summary?)` — nested: `rating`, `network`, `image`; nullable: `premiered`, `officialSite`, `network`, `summary`.
- **Collection (CRUD backend):** MockAPI.io resource `entries`, base URL recorded in `TEAM.md`.
  `WatchEntry(id, showId, showName, status[planned|watching|completed|dropped], episodesWatched, totalEpisodes?, rating?, review?, platform, startedAt)` — 10 fields; `rating`, `review`, `totalEpisodes` nullable.
- **Auth:** fake sign-in for `USE_FAKES`; real sign-in against `dummyjson.com/auth/login` (JWT).
- **Join (F5):** `WatchEntryView(entry, show)` built in a model, with a test.
- **Derived values (R16):** `progress` (episodesWatched / totalEpisodes), `isFinished`.

## 5. Storage and device

- Token → `flutter_secure_storage`
- Settings (theme, default filter) → `shared_preferences`, read before `runApp`
- Shows cache (last good page) → file in `getApplicationDocumentsDirectory()` with a timestamp
- Device feature: camera/gallery for the profile photo (`image_picker` + `permission_handler`); path persisted in prefs

## 6. Split

Solo: Zhibek owns every folder (`features/*`, `core/api`, `core/storage`, tests, release); all commits under her own name and email. Process: branches and pull requests are still used so the history is readable (self-review checklist in each PR description); the instructor's permission to work alone is recorded here.

## 7. Risks

1. **TVMaze rate limit (about 20 requests per 10 s)** → debounce search, cache the last page, map the 429 response to its own `ApiException` with Retry.
2. **MockAPI.io free-tier limits or downtime** → the same repository interface runs against Mockoon locally; the exam demo always uses `USE_FAKES=true`.
3. **TVMaze `summary` is HTML** → strip tags in a small model getter without a package; covered by a test.
