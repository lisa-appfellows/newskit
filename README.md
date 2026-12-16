# NewsKit

[![CI](https://github.com/lisa-appfellows/newskit/actions/workflows/ci.yml/badge.svg)](https://github.com/lisa-appfellows/newskit/actions/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/DocC-Documentation-FFA500?logo=apple)](https://lisa-appfellows.github.io/newskit/documentation/newskit/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Build a NewsAPI query, validate it, and fetch one page of articles.

**Platforms:** iOS 17+, macOS 14+
**Swift:** 5.9+

## Installation

Add NewsKit as a package dependency, starting at version 1.0.0:

```swift
dependencies: [
    .package(url: "https://github.com/lisa-appfellows/newskit.git", from: "1.0.0"),
]
```

Add the `NewsKit` product to your target.

## Usage

```swift
import NewsKit

let query = EverythingQuery(search: "swift", pageSize: 20)
let client = DefaultNewsAPIClient(config: NewsAPIConfig(apiKey: apiKey))
let page = try await client.fetch(query, page: 1)
```

`page.articles` holds the articles for the page you requested. `page.totalResults` is the total NewsAPI reports for the query. `publishedAt` on each article stays the API's original string. Use `DateSupport.date(from:)` when you need a `Date`.

`TopHeadlinesQuery` covers `/v2/top-headlines`:

```swift
let headlines = TopHeadlinesQuery(
    country: .us,
    category: .technology,
    pageSize: 20
)
```

## What `fetch` checks

`fetch` runs `validatedParams(forPage:)` before the request.

- An everything query needs at least one of `q`, `domains`, or `sources` after empty values are dropped.
- A top-headlines query is search only, sources with an optional search, or country with an optional category and search. Combining `sources` with `country` or `category` fails validation.
- `pageSize` is clamped to 1...100. More than 20 sources fails validation. Page numbers below 1 become 1.
- `NewsLimit.FreeTier` records the free-plan history window and result cap. Validation leaves those to NewsAPI, which returns an error when they are exceeded.

`DefaultNewsAPIClient` sends a GET to `https://newsapi.org/v2` with the key in `X-Api-Key`. It returns a page when the body status is `ok` and includes `totalResults` and `articles`.

Retries run for HTTP 408, 500, 502, 503, and 504, and for timed-out or dropped connections. 401 and 429 fail on the first attempt. `DefaultRetryClock` allows two retries after that first attempt. Pass a `RetryClock` with a different `maxRetryAttempts` to change the budget.

## Documentation

[NewsKit documentation](https://lisa-appfellows.github.io/newskit/documentation/newskit/)

## License

NewsKit is available under the [MIT License](LICENSE).
