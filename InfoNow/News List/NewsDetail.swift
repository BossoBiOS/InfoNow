//
//  NewsDetail.swift
//  InfoNow
//
//  Created by Stefan kund on 12/10/2025.
//

import SwiftUI

struct NewsDetail: View {
    
    @Environment(\.openURL) private var openURL
    @Environment(NewsListViewModel.self) var viewModel

    @State private var showWebView: Bool = false

    var body: some View {
        VStack {
            Divider().foregroundStyle(Color.clear)
                .frame(height: UIDevice().isIpad ? 15 : 0)

            HStack {
                Button {
                    if showWebView {
                        withAnimation(.easeInOut) {
                            showWebView = false
                        }
                    } else {
                        viewModel.closeArticle()
                    }
                } label: {
                    Image(systemName: "arrow.backward.to.line.circle")
                        .resizable()
                        .frame(width: 35, height: 35)
                        .foregroundStyle(.black.opacity(0.8))
                }
                .accessibilityIdentifier("close_button")

                Spacer()
                
                if showWebView {
                    Button {
                        showWebView = false
                        if let url = URL(string: viewModel.selectedArticle!.url ?? "") {
                            self.openURL(url)
                        }
                    } label: {
                        Image(systemName: "safari")
                            .resizable()
                            .frame(width: 35, height: 35)
                            .foregroundStyle(.black.opacity(0.8))
                    }
                    .accessibilityIdentifier("openInSafari_button")
                }
            }
            .padding(.horizontal)

            Divider()
            
            if let selectedArticle = viewModel.selectedArticle {
                ZStack {
                    ScrollView {
                        self.detailView(article: selectedArticle)
                    }
                    if showWebView {
                        WebView(url: URL(string: selectedArticle.url!)!, showWebView: $showWebView)
                    }
                }
            }
        }
        .onDisappear {
            viewModel.selectedArticle = nil
        }
    }
}

extension NewsDetail {

    @ViewBuilder private func detailView(article: Article) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(article.source.name ?? "")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(Color.secondary)

            Text(article.title ??  "")
                .font(.largeTitle)
                .bold()
            
            Text("TX_0006")
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
            +
            Text((article.author ?? ""))
                .font(.subheadline)
               
            Divider()

            HStack {
                // Open link inside webview
                Button {
                    withAnimation(.easeInOut) {
                        showWebView = true
                    }
                } label: {
                    HStack {
                        Image(systemName: "link")
                            .foregroundStyle(Color.black.opacity(0.8))

                        Text("TX_0005")
                            .foregroundStyle(Color.black.opacity(0.8))
                            .fontWeight(.medium)
                            .padding(.horizontal, 5)
                    }
                    .padding(10)
                    .background(
                        Color.gray.opacity(0.2)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    )
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier("urlLink_button")

                Spacer()
                
                // Save / delete article
                Button {
                    withAnimation(.easeInOut) {
                        viewModel.saveOrDeleteArticleInStorage()
                    }
                } label: {
                    HStack {
                        Image(systemName: !viewModel.selectedArtcileIsSaved ? "bookmark" : "bookmark.fill")
                            .foregroundStyle(!viewModel.selectedArtcileIsSaved ? Color.black.opacity(0.8) : Color.orange.opacity(0.8))
                    }
                    .padding(10)
                    .background(
                        Color.gray.opacity(0.2)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    )
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier("bookmark_button")
            }
            .frame(maxWidth: .infinity)
            
            if let url = article.urlToImage {
                ImageView(url: url,
                          frameWidth: UIDevice().isIpad ? 380 : UIScreen.main.bounds.width-10,
                          frameHeight: 150
                )
                .contentShape(Rectangle())
                .padding(.bottom)
            }
            
            Divider()

            Group {
                Text(viewModel.selectedArticle?.description ?? "")

                Text(viewModel.selectedArticle?.content ?? "")
            }
            .multilineTextAlignment(.leading)
            .fontWeight(.medium)
        }
        .padding()
        .background(Color.gray.opacity(0.04))
    }
}

#Preview {
    var vm: NewsListViewModel = {
        let vm = NewsListViewModel()
        
        vm.selectedArticle = Article(
            source: .init(id: "the-verge", name: "The Verge"),
            author: "Emma Roth",
            title: "Latest iOS beta hints at notifications on non-Apple watches",
            description: "Apple could soon improve the interoperability between iPhones and third-party smartwatches. The latest iOS 26.1 beta hints at a new “notification forwarding” feature that could surface iPhone notifications on a non-Apple device or accessory, as spotted by Mac…",
            url: "https://www.theverge.com/news/784477/apple-ios-26-beta-third-party-smartwatch-notifications",
            urlToImage: "https://platform.theverge.com/wp-content/uploads/sites/2/2025/07/257844_Samsung_Unpacked_July_2025_AJohnson_0010.jpg?quality=90&strip=all&crop=0%2C10.723165084465%2C100%2C78.55366983107&w=1200",
            publishedAt: "2025-09-24T14:09:19Z",
            content: "The EU has ordered Apple to make its iPhones work better with third-party accessories.\r\nThe EU has ordered Apple to make its iPhones work better with third-party… [+2896 chars]"
        )
        return vm
    }()
    
    NewsDetail()
        .environment(vm)
}
