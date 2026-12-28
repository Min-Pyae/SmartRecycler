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
            Group {
                if viewModel.showsLoadingPlaceholder {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Loading articles…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.articles.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "newspaper")
                            .font(.largeTitle)
                            .foregroundStyle(AppTheme.primary)
                        Text("No articles yet")
                            .font(.headline)
                        Text("Pull to refresh or check your connection.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.articles) { article in
                                NavigationLink(value: article) {
                                    ArticleCard(article: article)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("Articles")
            .navigationDestination(for: Article.self) { article in
                ArticlesDetailView(article: article)
            }
            .refreshable {
                viewModel.fetchArticles()
            }
            .task {
                if !viewModel.hasCompletedInitialFetch {
                    viewModel.fetchArticles()
                }
            }
        }
    }
}

private struct ArticleCard: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(article.webTitle)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.caption)
                        Text(article.formattedDate)
                        Text(article.formattedTime)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                articleThumbnail
            }

            HStack {
                if let url = URL(string: article.webUrl) {
                    ShareLink(item: url) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(.caption.weight(.medium))
                    }
                    .buttonStyle(.borderless)

                    Button {
                        UIPasteboard.general.url = url
                    } label: {
                        Label("Copy link", systemImage: "link")
                            .font(.caption.weight(.medium))
                    }
                    .buttonStyle(.borderless)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
        .appCard()
    }

    @ViewBuilder
    private var articleThumbnail: some View {
        if let imageUrl = article.imageUrl,
           let url = URL(string: imageUrl) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    placeholderThumb
                default:
                    ProgressView()
                }
            }
            .frame(width: 88, height: 88)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        } else {
            placeholderThumb
        }
    }

    private var placeholderThumb: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(AppTheme.accent)
            .frame(width: 88, height: 88)
            .overlay {
                Image(systemName: "photo")
                    .foregroundStyle(AppTheme.primary)
            }
    }
}

#Preview {
    ArticlesView()
}