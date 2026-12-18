# NewsKit

[![CI](https://github.com/lisa-appfellows/newskit/actions/workflows/ci.yml/badge.svg)](https://github.com/lisa-appfellows/newskit/actions/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/DocC-Documentation-FFA500?logo=apple)](https://lisa-appfellows.github.io/newskit/documentation/newskit/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Build a NewsAPI query, validate it, and fetch one page of articles.

**Platforms:** iOS 17+, macOS 14+
**Swift:** 5.9+

## Installation

Add NewsKit as a package dependency, starting at version 3.0.0:

```swift
dependencies: [
    .package(url: "https://github.com/lisa-appfellows/newskit.git", from: "3.0.0"),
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

`page.articles` holds the articles for the page you requested. `page.totalResults` is the match count NewsAPI reports for the query. That count can be larger than the free-plan depth. `publishedAt` on each article stays the API's original string. Use `DateSupport.date(from:)` when you need a `Date`.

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
- `EverythingQuery` and `TopHeadlinesQuery` store `pageSize` clamped to 1...100. Validation clamps a custom query the same way on the request. More than 20 sources fails validation. Page numbers below 1 become 1 on the request.
- `NewsLimit.FreeTier` is not applied during validation. The caller decides when to stop, as described below.

When validation fails, `fetch` throws `NewsAPIError.invalidRequest` with the validation message, and no request is sent. Calling `validatedParams(forPage:)` directly still throws `NewsValidationError`.

`DefaultNewsAPIClient` sends a GET to `https://newsapi.org/v2` with the key in `X-Api-Key`. It returns a page when the body status is `ok` and includes `totalResults` and `articles`.

Retries run for HTTP 408, 500, 502, 503, and 504, and for timed-out or dropped connections. 401 and 429 fail on the first attempt. `DefaultRetryClock` allows two retries after that first attempt. Pass a `RetryClock` with a different `maxRetryAttempts` to change the budget.

## Page size and when to stop

`EverythingQuery` and `TopHeadlinesQuery` clamp `pageSize` into `1...100` in their initializers. A query created with `200` has `pageSize == 100`, and the request sends `100`. `NewsPage` does not include `pageSize`; use the query's property for paging math. `validatedParams(forPage:)` still clamps `pageSize` for a custom `NewsQuery`.

`NewsPage.totalResults` is the match count NewsAPI reports. `NewsLimit.FreeTier.totalResults` is `100`, the free-plan result depth. `fetch` returns one page and does not stop for either number. Stop when the articles you have reached `totalResults`, or, on the free plan, before the next page would pass `100`. A request past that cap fails at NewsAPI with an error such as `maximumResultsReached`, which `fetch` throws as an API error. `NewsLimit.FreeTier.dayRange` is the same kind of limit: recorded on `NewsLimit`, enforced by NewsAPI.

## Documentation

[NewsKit documentation](https://lisa-appfellows.github.io/newskit/documentation/newskit/)

## License

NewsKit is available under the [MIT License](LICENSE).
