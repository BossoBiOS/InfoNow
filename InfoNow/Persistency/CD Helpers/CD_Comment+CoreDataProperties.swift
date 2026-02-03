//
//  CD_Comment+CoreDataProperties.swift
//  InfoNow
//
//  Created by Stefan kund on 29/01/2026.
//
//

public import Foundation
public import CoreData


public typealias CD_CommentCoreDataPropertiesSet = NSSet

extension CD_Comment {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CD_Comment> {
        return NSFetchRequest<CD_Comment>(entityName: "CD_Comment")
    }

    @NSManaged public var date: Date?
    @NSManaged public var comment: String?
    @NSManaged public var forArticle: CD_Article?

}

extension CD_Comment : Identifiable {

}
