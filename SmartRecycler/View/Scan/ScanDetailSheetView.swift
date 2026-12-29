//
//  ScanDetailSheetView.swift
//  SmartRecycler
//

import SwiftUI

struct ScanDetailSheetView: View {
    @ObservedObject var cameraViewModel: CameraViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    if cameraViewModel.isLoadingScanContent {
                        loadingCard
                    } else if let content = cameraViewModel.scanContent, content.hasAnySection {
                        contentSections(content)
                    } else {
                        emptyState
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
            .navigationDestination(for: InAppWebDestination.self) { destination in
                InAppWebScreen(url: destination.url, title: destination.title)
            }
        }
    }

    private func inAppWebButton(title: String, url: URL) -> some View {
        InAppWebLink(destination: InAppWebDestination(url: url, title: title)) {
            Label(title, systemImage: "safari")
                .font(.subheadline.weight(.medium))
        }
    }

    private var navigationTitle: String {
        let name = cameraViewModel.scannedItemName.scanDisplayName
        return name.isEmpty ? "Item details" : name
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !cameraViewModel.scannedItemName.isEmpty {
                Text(cameraViewModel.scannedItemName.scanDisplayName)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            Text(ScanGuidanceCopy.householdReminder)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var loadingCard: some View {
        HStack {
            Spacer()
            ProgressView("Gathering information…")
            Spacer()
        }
        .padding()
        .appCard()
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("We couldn't find information for this item", systemImage: "questionmark.circle")
                .font(.headline)
            Text("Try another photo, a clearer angle, or a different object. You can also browse material guides on the Home tab.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .appCard()
    }

    @ViewBuilder
    private func contentSections(_ content: ScanObjectContent) -> some View {
        if let description = content.objectDescription {
            textSectionCard(
                title: "About this object",
                systemImage: "book.fill",
                body: description.extract,
                bullets: [],
                externalLink: description.pageURL,
                externalLinkTitle: "Wikipedia"
            )
        }

        if let material = content.homeMaterial {
            VStack(alignment: .leading, spacing: 16) {
                MaterialHeroView(material: material, style: .scanCategory)
                MaterialDetailSections(material: material, showFoundIn: false, showRecyclingTips: false)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else if let material = content.materialSection {
            materialTextCard(section: material)
        }

        if content.hasRecyclingContent {
            recyclingSection(content)
        }

        if !content.reuseSuggestions.isEmpty {
            bulletSectionCard(
                title: "Recycling tips",
                systemImage: "leaf.fill",
                bullets: content.reuseSuggestions
            )
        }

        if let environmental = content.environmentalSection {
            textSectionCard(
                title: "Environmental impact",
                systemImage: "leaf.fill",
                body: environmental.body,
                bullets: environmental.bullets,
                externalLink: environmental.externalLink,
                externalLinkTitle: environmental.externalLinkTitle
            )
        }

        if !content.articles.isEmpty {
            guardianSection(content.articles)
        }

        if !content.videos.isEmpty {
            tutorialsSection(content.videos)
        }
    }

    private func materialTextCard(section: TextSection) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Material", systemImage: "cube.fill")
            if !section.body.isEmpty {
                Text(section.body)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(Array(section.bullets.enumerated()), id: \.offset) { _, bullet in
                ChecklistRow(text: bullet)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }

    @ViewBuilder
    private func recyclingSection(_ content: ScanObjectContent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Recycling", systemImage: "arrow.3.trianglepath")

            if let guide = content.specialDisposal {
                Text(guide.summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                ForEach(Array(guide.tips.enumerated()), id: \.offset) { _, tip in
                    Label(tip, systemImage: "checkmark.circle.fill")
                        .font(.subheadline)
                        .tint(AppTheme.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if let url = guide.learnMoreURL {
                    inAppWebButton(title: "EPA recycling guidance", url: url)
                }
            }

            if let recycling = content.recyclingSection {
                if !recycling.body.isEmpty {
                    Text(recycling.body)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                ForEach(Array(recycling.bullets.enumerated()), id: \.offset) { _, bullet in
                    ChecklistRow(text: bullet)
                }
                if let url = recycling.externalLink, let title = recycling.externalLinkTitle {
                    inAppWebButton(title: title, url: url)
                }
            }
        }
        .padding()
        .appCard()
    }

    private func textSectionCard(
        title: String,
        systemImage: String,
        body: String,
        bullets: [String],
        externalLink: URL? = nil,
        externalLinkTitle: String? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title, systemImage: systemImage)
            if !body.isEmpty {
                Text(body)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(bullets.enumerated()), id: \.offset) { _, bullet in
                ChecklistRow(text: bullet)
            }
            if let externalLink, let externalLinkTitle {
                inAppWebButton(title: externalLinkTitle, url: externalLink)
            }
        }
        .padding()
        .appCard()
    }

    private func bulletSectionCard(title: String, systemImage: String, bullets: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title, systemImage: systemImage)
            ForEach(Array(bullets.enumerated()), id: \.offset) { _, bullet in
                ChecklistRow(text: bullet)
            }
        }
        .padding()
        .appCard()
    }

    private func guardianSection(_ articles: [Article]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Related news", systemImage: "newspaper.fill")
            ForEach(articles.uniquedByURL()) { article in
                NavigationLink(value: article) {
                    articleRow(article)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func tutorialsSection(_ videos: [Video]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Related videos", systemImage: "play.rectangle.fill")
            ForEach(videos.uniquedByID()) { video in
                NavigationLink {
                    VideoPlayerView(videoID: video.id)
                } label: {
                    videoRow(video)
                }
                .buttonStyle(.plain)
            }
        }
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