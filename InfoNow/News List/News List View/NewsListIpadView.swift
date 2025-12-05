//
//  Untitled.swift
//  InfoNow
//
//  Created by Stefan kund on 05/12/2025.
//

import SwiftUI


struct NewsListIpadView: View {

    enum ViewOrientation {
        static let landscape = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        static let portrait = [GridItem(.flexible()), GridItem(.flexible())]
    }
    
    @Environment(NewsListViewModel.self) var viewModel

    @State private var gridCellSize: CGFloat = (UIScreen.main.bounds.width / 2) - 10
    @State private var gridConfiguration = ViewOrientation.portrait

    var body: some View {
        
        ScrollView {
            LazyVGrid(columns: gridConfiguration, spacing: 50) {
                ForEach(viewModel.newsList) { article in
                    NewsListUniversalCell(
                        article: article,
                        isIpadView: true,
                        imageFrameSize: gridCellSize)
                    .accessibilityIdentifier("\(article.title ?? "pas de titre")") // only work in moc enviroment
                }
            }
        }
        .id(gridConfiguration.count) // force view to updte
        .onAppear(perform: {
                self.updateUIOnOrientationChange()
        })
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
            self.updateUIOnOrientationChange()
        }
    }
    
    
    private func updateUIOnOrientationChange() {
        let orientation = UIDevice.current.orientation
        
        guard orientation != .unknown else {return}
        
        DispatchQueue.main.async {
            if orientation.isLandscape {
                self.gridCellSize = (UIScreen.main.bounds.width/3.3)-10
                self.gridConfiguration = ViewOrientation.landscape
            } else {
                self.gridCellSize = (UIScreen.main.bounds.width/2)-10
                self.gridConfiguration = ViewOrientation.portrait
            }
        }
    }
}

#Preview {
    NewsListIpadView()
        .environment(NewsListViewModel())
}
