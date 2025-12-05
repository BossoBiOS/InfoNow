//
//  NewsListUniversalCell.swift
//  InfoNow
//
//  Created by Stefan kund on 05/12/2025.
//

import SwiftUI

struct NewsListUniversalCell: View {

    @Environment(NewsListViewModel.self) var viewModel

    var article: Article
    var isIpadView: Bool

    var imageFrameSize: CGFloat

    var body: some View {
        VStack(alignment: isIpadView ? .center : .leading) {
            if let url = article.urlToImage {
                ImageView(url: url,
                          frameWidth: isIpadView ? imageFrameSize : imageFrameSize * 0.9,
                          frameHeight: imageFrameSize / 2,
                          isIpadView: isIpadView
                )
                .padding(.bottom)
            } else {
                emptyView
            }
            
            Text(article.source.name ?? "")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(Color.secondary)

            Text(article.title ?? "")
                .font(.title2)

            Spacer()

            HStack {
                Text(article.publishedAt?.timeFormater ?? "")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)

                Circle()
                    .frame(width: 5)
                
                Text(String.localizedStringWithFormat(NSLocalizedString("TX_0001", comment: "author of article"), article.author  ?? ""))
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }
            .padding(.top)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.selectArticle(article: article)
        }
    }
}

extension NewsListUniversalCell {
    
    var emptyView: some View {
        ZStack {
            Rectangle()
                .foregroundStyle(Color.clear)
                .frame(width:isIpadView ? imageFrameSize : imageFrameSize*0.9 , height: isIpadView ? imageFrameSize/2 : imageFrameSize/3)

            Image(systemName: "newspaper")
                .resizable()
                .frame(width:35, height: 35)
        }
    }
    
}
