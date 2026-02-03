//
//  ArticleCacheJsonLoader.swift
//  InfoNow
//
//  Created by Stefan kund on 02/02/2026.
//

import Foundation

struct ArticleCacheJsonLoader {

    private static var url: URL {
        let documents = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        return documents.appendingPathComponent("articles.json")
    }

    static func save(_ articles: [Article]) {
        let encoder = JSONEncoder()
        try? encoder.encode(articles).write(to: url)
    }

    static func load() -> [Article] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Article].self, from: data)) ?? []
    }

    static func clear() {
        try? FileManager.default.removeItem(at: url)
    }
}
