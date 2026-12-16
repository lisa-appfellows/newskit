//
//  URL+Ext.swift
//
//
//  Created by Lisa Fellows on 2026-12-16.
//

import Foundation

extension URL {
    init(validString urlString: String) throws {
        guard let components = URLComponents(string: urlString),
              let scheme = components.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              let host = components.host,
              !host.isEmpty, host.contains("."),
              let url = URL(string: urlString)
        else {
            throw NewsAPIError.invalidRequest("Unable to build URL from \(urlString).")
        }
        self = url
    }
}
