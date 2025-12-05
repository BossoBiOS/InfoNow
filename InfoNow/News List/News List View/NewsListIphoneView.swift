//
//  NewsList.swift
//  InfoNow
//
//  Created by Stefan kund on 12/10/2025.
//

import SwiftUI

struct NewsListIphoneView: View {

    @Environment(NewsListViewModel.self) var viewModel
    
    @State var currentOrientation: UIDeviceOrientation = .portrait

    var body: some View {
        List(viewModel.newsList) {article in
            NewsListUniversalCell(
                article: article,
                isIpadView: false,
                imageFrameSize: UIDevice().isIpad ? 380 : UIScreen.main.bounds.width-10
            )
        }
        .id(currentOrientation)
        .frame(width: UIDevice().isIpad ? 400 : nil)
        .listStyle(.plain)
        .padding(.top)
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in

            currentOrientation = UIDevice.current.orientation
        }
    }
}

#Preview {
    NewsListIphoneView().environment(NewsListViewModel())
}
