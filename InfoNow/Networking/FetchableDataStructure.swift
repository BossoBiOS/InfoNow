//
//  FetchableDataStructure.swift
//  InfoNow
//
//  Created by Stefan kund on 12/10/2025.
//

import Foundation
internal import UIKit
import CoreData

struct Articles: Codable {
    let status: String
    let totalResults: Int?
    let articles: [Article]
    let message: String?
}

struct Article: Codable, Identifiable, Equatable {
    static func == (lhs: Article, rhs: Article) -> Bool {
        lhs.id == rhs.id
    }
    
    var id: String {title ?? UUID().uuidString}
    
    let source: Source
    let author: String?
    let title: String?
    let description: String?
    let url: String?
    let urlToImage: String?
    let publishedAt: String?
    let content: String?
    
    // No codable
    var comments: [Comment] = []
    
    enum CodingKeys: String, CodingKey {
        case source, author, title, description, url, urlToImage, publishedAt, content
    }
}

struct Source: Codable {
    let id: String?
    let name: String?
}

struct Comment {
    var cd_id: NSManagedObjectID?
    
    let date: Date
    let comment: String
}

