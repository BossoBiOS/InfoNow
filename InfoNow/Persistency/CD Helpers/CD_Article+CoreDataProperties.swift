//
//  CD_Article+CoreDataProperties.swift
//  InfoNow
//
//  Created by Stefan kund on 29/01/2026.
//
//

public import Foundation
public import CoreData
internal import UIKit


public typealias CD_ArticleCoreDataPropertiesSet = NSSet

extension CD_Article {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CD_Article> {
        return NSFetchRequest<CD_Article>(entityName: "CD_Article")
    }

    @NSManaged public var author: String?
    @NSManaged public var source_id: String?
    @NSManaged public var source_name: String?
    @NSManaged public var title: String?
    @NSManaged public var description_s: String?
    @NSManaged public var url: String?
    @NSManaged public var urlToImage: String?
    @NSManaged public var publishedAt: String?
    @NSManaged public var content: String?
    @NSManaged public var id: String?
    @NSManaged public var dateOfSave: Date?
    @NSManaged public var image: Data?
    @NSManaged public var comments: NSSet?

}

// MARK: Generated accessors for comments
extension CD_Article {

    @objc(addCommentsObject:)
    @NSManaged public func addToComments(_ value: CD_Comment)

    @objc(removeCommentsObject:)
    @NSManaged public func removeFromComments(_ value: CD_Comment)

    @objc(addComments:)
    @NSManaged public func addToComments(_ values: NSSet)

    @objc(removeComments:)
    @NSManaged public func removeFromComments(_ values: NSSet)

}

extension CD_Article: Identifiable {

    var toArticle: Article {
        Article(
            source: .init(id: self.source_id, name: self.source_name),
            author: self.author,
            title: self.title,
            description: self.description_s,
            url: self.url,
            urlToImage: self.urlToImage,
            publishedAt: self.publishedAt,
            content: self.content,
            comments: self.comments?.allObjects as! [CD_Comment] as! [Comment]
        )
    }
}
