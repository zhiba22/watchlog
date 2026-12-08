# TEAM

Solo project: Zhibek Serikzhan works alone, with the instructor's permission (date: ____).
Lab 2 and the Final are the same codebase (see PROPOSAL.md).

## Backend

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) | TVMaze | https://api.tvmaze.com |
| Collection `entries` (CRUD) | MockAPI.io | https://YOUR-PROJECT-ID.mockapi.io/api/v1 |
| Login | dummyjson.com `/auth/login` (JWT) | https://dummyjson.com |

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| lib/features/shows | Zhibek | self-review checklist in each PR |
| lib/features/watchlist | Zhibek | self-review |
| lib/features/account | Zhibek | self-review |
| lib/core/api, lib/core/storage | Zhibek | self-review |
| test/ | Zhibek | self-review |
| release (keystore, signing, GitHub Releases) | Zhibek | self-review |

## Workflow

Branches `feature/<name>`, a pull request for every change, merged by Zhibek after a
self-review. All commits are made under her own name and email; messages name the change.

## Contributions

Paste the output of `git shortlog -sn` on the day of the defence.

## Decisions

1. Fake-first: every repository has a Fake... and the app runs with `USE_FAKES=true`. (Zhibek)
2. The token is added to requests only by ApiClient, and only for the host that owns it. (Zhibek)
3. A show can be on the watchlist only once; the rule lives in WatchlistNotifier. (Zhibek)
