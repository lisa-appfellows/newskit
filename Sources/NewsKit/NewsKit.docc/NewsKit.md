# ``NewsKit``

Build a NewsAPI query, validate it, and fetch one page of articles.

## Overview

``EverythingQuery`` and ``TopHeadlinesQuery`` describe `/v2/everything` and `/v2/top-headlines`. ``NewsQuery/validatedParams(forPage:)`` checks required values, forbidden parameters, and illegal combinations for that endpoint. It throws when `sources` has more than ``NewsLimit/Global/totalSources`` identifiers. Page numbers below `1` become `1` on the request.

``EverythingQuery`` and ``TopHeadlinesQuery`` store `pageSize` clamped into ``NewsLimit/Global/pageSizeRange`` (`1...100`). A query created with `200` has `pageSize == 100`. ``NewsQuery/validatedParams(forPage:)`` clamps ``NewsParam/pageSize(_:)`` the same way for a custom query. ``NewsPage`` does not include `pageSize`; paging math uses the query's property.

``NewsPage/totalResults`` is the match count NewsAPI reports for the query. ``NewsLimit/FreeTier/totalResults`` (`100`) is the free-plan result depth. Validation does not apply that cap, and ``NewsAPIClient/fetch(_:page:)`` does not stop when a later page would pass it. The caller stops when the articles it has reached `totalResults`, or, on the free plan, before the next request would pass `100`. Past that depth, NewsAPI returns an error such as `maximumResultsReached`. ``NewsLimit/FreeTier/dayRange`` is the same kind of limit: recorded here, enforced by NewsAPI.

An everything query needs at least one of `q`, `domains`, or `sources` after empty values are dropped. A top-headlines query takes one of three shapes: search only, sources with an optional search, or country with an optional category and search. Combining `sources` with `country` or `category` fails validation. ``NewsQuery/validatedParams(forPage:)`` throws ``NewsValidationError``; ``NewsAPIClient/fetch(_:page:)`` throws that failure as ``NewsAPIError/invalidRequest(_:)`` before sending a request.

``DefaultNewsAPIClient`` sends the validated query as a GET to `https://newsapi.org/v2` with the API key in `X-Api-Key`. It returns a ``NewsPage`` when the body status is `ok` and includes `totalResults` and `articles`. ``NewsPage/page`` is the page you requested.

Retries run only for ``NewsAPIError/retryable(_:)``: HTTP `408`, `500`, `502`, `503`, and `504`, plus timed-out or dropped connections. `401` and `429` are ``NewsAPIError/api(_:)`` and fail on the first attempt. ``RetryClock/maxRetryAttempts`` is how many retries follow that first attempt. ``DefaultRetryClock`` uses `2`.

## Topics

### Queries

- ``NewsQuery``
- ``EverythingQuery``
- ``TopHeadlinesQuery``
- ``NewsPath``
- ``NewsParam``
- ``NewsValidation``
- ``NewsValidationError``

### Limits and allowed values

- ``NewsLimit``
- ``NewsCategory``
- ``NewsCountry``
- ``NewsLanguage``
- ``NewsSearchIn``
- ``NewsSortBy``
- ``NewsSource``
- ``DateSupport``

### Fetching

- ``NewsAPIClient``
- ``DefaultNewsAPIClient``
- ``NewsAPIConfig``
- ``NewsPage``
- ``NewsArticle``

### Failures and transport

- ``NewsAPIError``
- ``NewsAPIProblem``
- ``DataTransport``
- ``URLSessionTransport``
- ``RetryClock``
- ``DefaultRetryClock``
