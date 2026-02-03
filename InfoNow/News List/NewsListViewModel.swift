//
//  NewsListViewModel.swift
//  InfoNow
//
//  Created by Stefan kund on 12/10/2025.
//

import Foundation
import SwiftUI
import OSLog

fileprivate var loger = Logger(subsystem: "NewsList", category: "NewsListViewModel")

protocol ViewModelProtocol {
    func loadNews(type: LoadNewsTipe, forceReload: Bool)
    func selectArticle(article: Article)
}

@Observable
class NewsListViewModel: ViewModelProtocol {

    private var networking = NetworkService()
    private var storage = PersistenceManager()
    
    var newsListViewState: NewsListViewState = .loaded
    var newsList: [Article] = []
    
    var selectedArticle: Article? = nil
    
    var selectedArtcileIsSaved: Bool {
        guard let selectedArticle = self.selectedArticle else {return false}
        return storage.savedArticlesId.compactMap({$0.id}).contains(selectedArticle.id)
    }
    
    var searchSope: String = ""
    var currentLoadNewsType: LoadNewsTipe = .all
    
    /// Keeps track of JSON-cached requests to avoid offline data and unnecessary re-fetch when navigating back.
    /// This should only be set when saving data to the JSON cache.
    private var previousSavedJsonCached_onLoadNewsType: LoadNewsTipe? = nil
    
    var totalArticles: Int {
        self.newsList.count
    }
    
    // MARK: - Load Data from networking
    
    /// Loads a remote image using the networking service.
    public func loadImage(url: String) async throws -> (UIImage?, Error?) {
        do {
            let (image, error) = try await networking.fetchImage(imageURL: url)
            return (image, error)
        } catch {
            return (nil, nil)
        }
    }

    /// Loads news based on the selected category.
    /// - Parameters:
    ///   - type: News fetch type.
    ///   - forceReload: Ignores the cached JSON response when set to true.
    public func loadNews(
        type: LoadNewsTipe = .all,
        forceReload: Bool = false
    ) {
        
        // Check if this is the user's first launch or a forced reload,
        // and ignore any saved JSON cache in that case.
        if !forceReload {
            // get cached data if needed
            if self.loadDataIfPresentedFromJsonCache(type: type) {
                
                self.newsListViewState = .loaded
                return
            }
        }
        
        self.prepareBeforLoading(type: type)
        
        Task {
            do {
                // Perform network request based on the selected type
                let data: Articles? = switch type {
                case .top:
                    try await self.networking.fetchTopNews()
                case .all:
                    try await self.networking.fetchAllNews()
                case .search:
                    try await self.networking.fetchNewsWithSearch(scope: self.searchSope)
                case .offLineSaved:
                    await self.storage.loadArticles()
                }
                
                self.newsList = data?.articles ?? []
                
                // Handle the view state according to the result
                guard self.totalArticles > 0 else {self.newsListViewState = .empty; return}
                
                self.newsListViewState = .loaded
                
                // Caches data in a JSON file to prevent multiple fetch requests.
                self.saveDataIfNeededInJsonChache()
                
            } catch {
                self.newsList.removeAll()
                self.newsListViewState = .error
            }
        }
    }
    
    // MARK: - User interaction
    
    /// Sets the selected article to show detail.
    public func selectArticle(article: Article) {
        self.selectedArticle = article
    }
    
    /// Clears the selected article, allowing the detail view to close.
    public func closeArticle() {
        if currentLoadNewsType == .offLineSaved && !selectedArtcileIsSaved {
            // Remove article from the list when deleted from offline favorites.
            self.newsList.removeAll(where: {$0 == self.selectedArticle})
        }
        
        self.selectedArticle = nil
    }
    
    /// Save article to Core Data  allowing offline access or remove it if already saved
    public func saveOrDeleteArticleInStorage() {
        guard let selectedArticle = selectedArticle else { return }
        
        // Check if the article is already present in the database
        if self.selectedArtcileIsSaved {
            // Delete article from DB
            if let id = self.storage.savedArticlesId.filter({$0.id == selectedArticle.id}).first {
                self.storage.deleteObject(with: id)
            }
            
        } else {
            // Save Article to DB
            self.storage.saveArticle(article: selectedArticle)
        }
    }
    
    // MARK: - Private Helpers

    /// Prepares the view state before initiating a network request.
    private func prepareBeforLoading(type: LoadNewsTipe = .all) {
        // Save current network type to allow future pull-to-refresh
        self.currentLoadNewsType = type
        
        // Reset the search scope
        if type != .search && self.searchSope.count > 0 {
            self.searchSope = ""
        } else {
            // When the type is 'searching', clear the news list to allow displaying the loading view state
            self.newsList.removeAll()
        }
        
        // Only display the loading view state if the newsList is empty
        if self.totalArticles > 0 {
            self.newsListViewState = .loading
        }
    }
    
    
    private func loadDataIfPresentedFromJsonCache(type: LoadNewsTipe) -> Bool {
        // Only perform load if previous type is same as current and it isn't a search request or offline saved request
        guard type == self.previousSavedJsonCached_onLoadNewsType,
              type != .offLineSaved,
              type != .search else {
            loger.error("loadDataIfPresentedFromJsonCache: conditions not fulfilled")
            return false
        }
        
        loger.info("loadDataIfPresentedFromJsonCache: Loading data from JSON cache")
        
        self.currentLoadNewsType = type
        
        let data = ArticleCacheJsonLoader.load()
        if !data.isEmpty {
            self.newsList = data
            return true
        } else {
            return false
        }
    }
    
    private func saveDataIfNeededInJsonChache() {
        guard self.totalArticles > 0 && currentLoadNewsType != .offLineSaved else { return }
        
        // Stores the last successful fetch time for the JSON [Article] cache.
        self.previousSavedJsonCached_onLoadNewsType = self.currentLoadNewsType
        
        ArticleCacheJsonLoader.save(self.newsList)
    }
    
    
}

enum NewsListViewState {
    case loading, loaded, empty, error
}

enum LoadNewsTipe {
    case top, all, search, offLineSaved
}
