//
//  ArticlesView.swift
//  SmartRecycler
//
//  Created by Chris Min on 01/04/2024.
//

import SwiftUI

struct ArticlesView: View {
    
    @ObservedObject var viewModel = ArticlesViewModel()
    
    var body: some View {
        
        NavigationStack {
            
            List(viewModel.articles) { article in
                VStack(alignment: .leading) {
                    NavigationLink(value: article) {
                        
                        HStack(alignment: .top) {
                            
                            // ARTICLE TEXT
                            Text(article.webTitle)
                                .fontWeight(.semibold)
                                .multilineTextAlignment(.leading)
                            
                            // ARTICLE IMAGE
                            if let imageUrl = article.imageUrl,
                               let url = URL(string: imageUrl) {
                                
                                AsyncImage(url: url) { image in
                                    image.resizable()
                                } placeholder: {
                                    ProgressView()
                                }
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 8)
                                )
                                
                            }
                            
                        }
                        
                    }
                    
                    HStack {
                        HStack {
                            Text("\(article.formattedDate)")
                            
                            Text("\(article.formattedTime)")
                        }
                        .font(.footnote)
                        .foregroundStyle(.gray)
                        
                        Spacer()
                        
                        Menu {
                            // Share Article Button
                            Button {
                                
                            } label: {
                                Label("Share Article", systemImage: "square.and.arrow.up")
                            }
                            
                            // Copy Link Button
                            Button {
                                
                            } label: {
                                Label("Copy Link", systemImage: "link")
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .frame(width: 30, height: 30)
                                .foregroundStyle(.gray)
                        }
                    }
                }
                
            }
            .listStyle(PlainListStyle())
            .navigationTitle("Articles")
            .navigationDestination(for: Article.self) { article in
                ArticlesDetailView(article: article)
            }
            .onAppear {
                viewModel.fetchArticles()
            }
            
        }
        
    }
    
}


#Preview {
    ArticlesView()
}
