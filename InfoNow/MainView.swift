//
//  ContentView.swift
//  InfoNow
//
//  Created by Stefan kund on 12/10/2025.
//

import SwiftUI
import CoreData

struct MainView: View {

    @State private var viewModel = NewsListViewModel()

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    @State private var openSearchView: Bool = false
    
    var body: some View {
        VStack {
            self.toolBar
                .padding(.top, UIDevice().isIpad ? 15 : 0)

            switch viewModel.newsListViewState {
            case .loading:
                loadingView
            case .loaded:

                if UIDevice().isIpad {
                    // IPAD SCREEN
                    if horizontalSizeClass == .regular {
                        NewsListIpadView()
                    } else {
                        NewsListIphoneView()
                    }
                } else {
                    // IPHONE SCREEN
                    NewsListIphoneView()
                }

            case .empty:
                self.emptyOrErroView(localizedTitre: "TX_0010")
            case .error:
                self.emptyOrErroView(localizedTitre: "TX_0011")
            }
        }
        .contentShape(Rectangle())
        .environment(viewModel)
        .refreshable {
            // Pull to refrech
            viewModel.loadNews(type: viewModel.currentLoadNewsType, forceReload: true)
        }
        .fullScreenCover(item: $viewModel.selectedArticle) { _ in
            NewsDetail()
                .environment(viewModel)
        }
        .onAppear(perform: {
            viewModel.loadNews(forceReload: true)
        })
        .mocMenu(mocEscapeAction: {
            viewModel.loadNews(forceReload: true)
        })
    }
}

extension MainView {
    
    func emptyOrErroView(localizedTitre: LocalizedStringKey) -> some View {
        ZStack {
            VStack {
                Text(localizedTitre)
                    .font(.title)
                    .multilineTextAlignment(.center)
                Button {
                    viewModel.loadNews(type: viewModel.currentLoadNewsType, forceReload: true)
                } label: {
                    Text("TX_0012")
                        .padding()
                        .font(.headline)
                        .foregroundStyle(Color.black)
                        .background(
                            Color.green.opacity(0.4)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 15)
                                )
                        )
                }
            }.padding()
            
        }
        .ignoresSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    var loadingView: some View {
        ZStack {
            VStack {
                Text("TX_0009")
                Image(systemName: "newspaper")
                    .resizable()
                    .frame(width: 50, height: 50)
                    .customRotationEffect()
            }
        }
        .ignoresSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    var toolBar: some View {
        HStack {
            Menu {
                VStack {
                    Button {
                        openSearchView = false
                        viewModel.loadNews()
                    } label: {
                        Text("TX_0008")
                        Image("fr_flag")
                    }
                    .accessibilityIdentifier("menu_item_00")
                    
                    Button {
                        openSearchView = false
                        viewModel.loadNews(type: .top)
                    } label: {
                        Text("TX_0013").bold()
                        Image(systemName: "globe.badge.clock")
                    }
                    .accessibilityIdentifier("menu_item_01")
                    
                    Button {
                        openSearchView = true
                    } label: {
                        Text("TX_0015").bold()
                        Image(systemName: "magnifyingglass")
                    }
                    .accessibilityIdentifier("menu_item_02")
                    
                    Button {
                        openSearchView = false
                        viewModel.loadNews(type: .offLineSaved)
                    } label: {
                        Text("TX_0017").bold()
                        Image(systemName: "bookmark")
                    }
                    .accessibilityIdentifier("menu_item_03")
                }
            } label: {
                Image(systemName: "filemenu.and.selection").padding(10).background(Circle().foregroundStyle(Color.blue.opacity(0.1)))
            }
            .accessibilityIdentifier("button_menu")

            if openSearchView {
                HStack {
                    Image(systemName: "text.magnifyingglass")
                        .foregroundColor(.gray)
                        .accessibilityIdentifier("image_search")
                    
                    TextField("TX_0014", text: $viewModel.searchSope)
                        .onSubmit {
                            viewModel.loadNews(type: .search)
                        }
                        .textFieldStyle(PlainTextFieldStyle())
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.never)
                        .submitLabel(.search)
                        .accessibilityIdentifier("textField_search")
                    
                    
                    if !viewModel.searchSope.isEmpty {
                        Button(action: {
                            viewModel.searchSope = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                        .accessibilityIdentifier("clear_search_text")
                    }
                }
                .padding(10)
                .background(
                    Color.blue.opacity(0.07)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 15)
                        )
                )
            } else {
                Text(viewModel.currentLoadNewsType == .all ? "TX_0008" : (viewModel.currentLoadNewsType == .top ? "TX_0016" : ""))
                    .font(.headline)
                    .fontWeight(.bold)
                    .accessibilityIdentifier("text_titre")
                Spacer()
                Text(String.localizedStringWithFormat(NSLocalizedString("TX_0007", comment: "... articles"), "\(viewModel.totalArticles)"))
                    .font(.caption)
                    .accessibilityIdentifier("text_nbOfNews")
            }
            }
        .foregroundStyle(Color.secondary)
        .padding()
    }
    
}



#Preview {
    MainView()
}
