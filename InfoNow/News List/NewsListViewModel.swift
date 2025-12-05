//
//  NewsListViewModel.swift
//  InfoNow
//
//  Created by Stefan kund on 12/10/2025.
//

import Foundation
import SwiftUI

protocol ViewModelProtocol {
    func loadNews(type: LoadNewsTipe)
    func selectArticle(article: Article)
}

@Observable
class NewsListViewModel: ViewModelProtocol {

    private var networking = NetworkService()
    
    var newsListViewState: NewsListViewState = .loaded
    var newsList: [Article] = []
    var selectedArticle: Article? = nil
    
    var searchSope: String = ""
    var currentLoadNewsType: LoadNewsTipe = .all
    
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
    public func loadNews(type: LoadNewsTipe = .all) {
        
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
                }
                
                self.newsList = data?.articles ?? []
                // Handle the view state according to the result
                guard self.totalArticles > 0 else {self.newsListViewState = .empty; return}
                self.newsListViewState = .loaded
                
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
        self.selectedArticle = nil
    }
    
    // MARK: - Private Helpers

    /// Prepares the state before starting a network load.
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
    
}

enum NewsListViewState {
    case loading, loaded, empty, error
}

enum LoadNewsTipe {
    case top, all, search
}
