//
//  VideoListSheet.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct ScanDetailSheetView: View {
    @Binding var videos: [Video]
    var category: Material?

    @ObservedObject var cameraViewModel: CameraViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if !cameraViewModel.scannedItemName.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(cameraViewModel.scannedItemName.scanDisplayName)
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("Detected label. Check local rules before you recycle.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    if let guide = SpecialDisposalTips.guide(for: cameraViewModel.scannedItemName) {
                        specialDisposalCard(guide)
                    } else if let category {
                        ScanDetailMaterialView(material: category)
                    }

                    relatedArticlesSection

                    SectionHeader("Recycling tutorials", systemImage: "play.rectangle.fill")

                    if cameraViewModel.isLoadingVideos {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        .padding()
                        .appCard()
                    } else if let lastFetchError = cameraViewModel.lastFetchError, videos.isEmpty {
                        Text(lastFetchError)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .appCard()
                    } else if videos.isEmpty {
                        Text("No videos found. Try scanning again with a clearer photo.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .appCard()
                    } else {
                        ForEach(videos) { video in
                            NavigationLink {
                                VideoPlayerView(videoID: video.id)
                            } label: {
                                videoRow(video)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Article.self) { article in
                ArticlesDetailView(article: article)
            }
        }
    }

    private var navigationTitle: String {
        let name = cameraViewModel.scannedItemName.scanDisplayName
        return name.isEmpty ? "Recycling guides" : name
    }

    @ViewBuilder
    private var relatedArticlesSection: some View {
        SectionHeader("From The Guardian", systemImage: "newspaper.fill")

        if cameraViewModel.isLoadingRelatedArticles {
            HStack {
                Spacer()
                ProgressView()
                Spacer()
            }
            .padding()
            .appCard()
        } else if cameraViewModel.relatedArticles.isEmpty {
            Text("No Guardian articles found for this item.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .appCard()
        } else {
            ForEach(cameraViewModel.relatedArticles) { article in
                NavigationLink(value: article) {
                    articleRow(article)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func specialDisposalCard(_ guide: SpecialDisposalGuide) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(guide.title, systemImage: "exclamationmark.triangle.fill")
            Text(guide.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ForEach(guide.tips, id: \.self) { tip in
                Label(tip, systemImage: "checkmark.circle.fill")
                    .font(.subheadline)
                    .tint(AppTheme.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let url = guide.learnMoreURL {
                Link(destination: url) {
                    Label("EPA recycling guidance", systemImage: "arrow.up.right.square")
                        .font(.subheadline.weight(.medium))
                }
            }
        }
        .padding()
        .appCard()
    }

    private func articleRow(_ article: Article) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(article.webTitle)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                if let trail = article.trailText, !trail.isEmpty {
                    Text(trail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Text(article.formattedDate)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding()
        .appCard()
    }

    private func videoRow(_ video: Video) -> some View {
        HStack(alignment: .center, spacing: 14) {
            if let url = URL(string: video.thumbnailURL) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 100, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            Text(video.title)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding()
        .appCard()
    }
}