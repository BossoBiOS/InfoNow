//
//  PersistenceManager.swift
//  InfoNow
//
//  Created by Stefan kund on 29/01/2026.
//
import Foundation
import CoreData
internal import UIKit

struct SavedObjectIdentifier: Hashable {
    let id: String?
    let objectID: NSManagedObjectID
}

@Observable
class PersistenceManager {
    
    private let container = PersistenceController.shared.container
    
    // Used to quickly check whether the currently displayed article is saved in Core Data
    public var savedArticlesId: Set<SavedObjectIdentifier> = []
    
    init() {
        #if DEBUG
        // Tests helper argument alow delete core data on lounchinch app performed
        if ProcessInfo.processInfo.arguments.contains("UI_TEST_RESET_CORE_DATA") {
            let viewContext = container.viewContext
            self.deleteAllEntities(context: viewContext)
            return
        }
        #endif
        Task {
            let cdArticles = await self.loadCDArticle()
            
            let ids = cdArticles.compactMap { article -> SavedObjectIdentifier? in
                return .init(id: article.id, objectID: article.objectID)
            }
            await MainActor.run {
                self.savedArticlesId = Set(ids)
            }
        }
    }
    
    public func loadArticles() async -> Articles {
        let savedArticles =  await self.loadCDArticle().map( {$0.toArticle} )
        
        let articles = Articles(
            status: "Core Data Retrieved",
            totalResults: savedArticles.count,
            articles: savedArticles,
            message: nil
        )
        
        return articles
    }
    

    private func loadCDArticle() async -> [CD_Article] {
        
        await withCheckedContinuation { continuation in
            let viewContext = container.viewContext
                let fetchRequest = CD_Article.fetchRequest()
            
                let sort = NSSortDescriptor(keyPath: \CD_Article.dateOfSave, ascending: false)
                fetchRequest.sortDescriptors = [sort]
                
                do {
                    let articles = try viewContext.fetch(fetchRequest)

                    continuation.resume(returning: articles)
                } catch {
                    print("error")
                    continuation.resume(returning: [])
                }
        }
    }
    
    public func saveArticle(article: Article) {
        Task {
            // perform save and wait Core Data Object id
            if let cd_id = await self.saveArticle(article: article) {
                
                self.savedArticlesId.insert(.init(id: article.id, objectID: cd_id))
            }
        }
    }
    
    private func saveArticle(article: Article) async -> NSManagedObjectID? {
        await withCheckedContinuation { continuation in
            
            container.performBackgroundTask { context in
                do {
                    let cdArticle = CD_Article(context: context)
                    cdArticle.dateOfSave = Date()
                    
                    cdArticle.author = article.author
                    cdArticle.title = article.title
                    cdArticle.description_s = article.description
                    cdArticle.source_id = article.source.id
                    cdArticle.source_name = article.source.name
                    cdArticle.url = article.url
                    cdArticle.urlToImage = article.urlToImage
                    cdArticle.publishedAt = article.publishedAt
                    cdArticle.content = article.content
                    cdArticle.id = article.id
                    
                    try context.save()
                    
                    continuation.resume(returning: cdArticle.objectID)
                } catch {
                    print("❌ Core Data save error:", error)
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    
    public func deleteObject(with id: SavedObjectIdentifier) {
        self.container.performBackgroundTask { bgContext in
            
            let objectToDalete = bgContext.object(with: id.objectID)
            
            bgContext.delete(objectToDalete)
            
            do {
                try bgContext.save()
                Task {
                    await MainActor.run {
                        self.savedArticlesId.remove(id)
                    }
                }
            } catch {
                print("Fail to delete ")
            }
        }
    }
}

//MARK: - Tests helper

extension PersistenceManager {
    
    #if DEBUG
    private func deleteAllEntities(context: NSManagedObjectContext) {
        let entities = context.persistentStoreCoordinator?.managedObjectModel.entities ?? []

        for entity in entities {
            guard let name = entity.name else { continue }
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: name)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            
            try? context.execute(deleteRequest)
        }

        try? context.save()
    }
    #endif

}
