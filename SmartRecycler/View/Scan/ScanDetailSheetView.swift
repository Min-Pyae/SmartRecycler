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
                    if let category {
                        ScanDetailMaterialView(material: category)
                    }

                    SectionHeader("Recycling tutorials", systemImage: "play.rectangle.fill")

                    if let lastFetchError = cameraViewModel.lastFetchError, videos.isEmpty {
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
            .navigationTitle(category?.name ?? "Results")
            .navigationBarTitleDisplayMode(.inline)
        }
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