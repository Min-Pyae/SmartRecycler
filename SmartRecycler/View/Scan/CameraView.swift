//
//  CameraView.swift
//  SeeFood
//
//  Created by Chris Min on 26/02/2024.
//

import PhotosUI
import SwiftUI

struct CameraView: View {

    @State private var showCameraPicker = false
    @State private var showCameraUnavailableAlert = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State var uiImage: UIImage?
    @ObservedObject var classifier: ImageClassifier

    @StateObject private var viewModel = CameraViewModel()
    @StateObject private var homeViewModel = HomeViewModel()
    @EnvironmentObject private var settingsViewModel: SettingsViewModel

    @State private var showHelpSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                scanPreview

                if let identifiedObject = classifier.object {
                    resultChip(identifiedObject: identifiedObject)
                        .frame(maxWidth: .infinity, alignment: .center)
                }

                scanAccuracyReminder

                if uiImage == nil {
                    captureControls
                }
            }
            .padding()
            .background(AppTheme.screenBackground)
            .navigationTitle("Scan")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showHelpSheet = true
                    } label: {
                        Label("How it works", systemImage: "questionmark.circle")
                            .font(.caption)
                            .labelStyle(.titleAndIcon)
                    }
                }
            }
            .sheet(isPresented: $showHelpSheet) {
                HelpSheetView(show: $showHelpSheet)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
            .fullScreenCover(isPresented: $showCameraPicker) {
                CameraImagePicker(uiImage: $uiImage, isPresenting: $showCameraPicker)
                    .ignoresSafeArea()
            }
            .onChange(of: uiImage) { _, newImage in
                if let newImage {
                    classifier.detect(uiImage: newImage)
                }
            }
            .onChange(of: selectedPhoto) { _, newItem in
                Task {
                    await loadSelectedPhoto(newItem)
                }
            }
            .alert("Camera Unavailable", isPresented: $showCameraUnavailableAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("This device does not have a camera. Choose a photo from your library instead.")
            }
            .sheet(isPresented: $viewModel.showDetailSheet) {
                ScanDetailSheetView(cameraViewModel: viewModel)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
            .onChange(of: classifier.object) { _, newValue in
                if newValue != nil {
                    settingsViewModel.triggerSuccessHaptic()
                }
            }
        }
    }

    private var scanPreview: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .fill(AppTheme.cardBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                            .foregroundStyle(AppTheme.primary.opacity(0.6))
                    }

                Group {
                    if let uiImage = uiImage {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .padding(16)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    } else {
                    VStack(spacing: 12) {
                        Image(systemName: "viewfinder")
                            .font(.system(size: 44))
                            .foregroundStyle(AppTheme.primary)
                        Text("Add a photo of one item")
                            .font(.headline)
                        Text("We’ll suggest guides, articles, and videos for that item.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                    }
                }
            }

            if uiImage != nil {
                Button(action: clearScan) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.black.opacity(0.45))
                }
                .buttonStyle(.plain)
                .padding(12)
                .accessibilityLabel("Remove photo")
            }
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 320)
        .appCard()
    }

    private func clearScan() {
        uiImage = nil
        classifier.reset()
        homeViewModel.filteredMaterial = nil
    }

    private func resultChip(identifiedObject: String) -> some View {
        let displayName = identifiedObject.scanDisplayName

        return Button {
            openRecycleContent(for: identifiedObject)
        } label: {
            VStack(spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkle.magnifyingglass")
                        .font(.caption)
                    Text(displayName)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.caption)
                }
                Text("Details, guides & news")
                    .font(.caption2)
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .center)
            .background(AppTheme.primary.gradient)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func openRecycleContent(for object: String) {
        var matched: Material?
        if let materialKey = RecycleContentSearch.homeMaterialName(for: object),
           !SpecialDisposalTips.isLikelyElectronics(object) {
            homeViewModel.filterMaterials(category: materialKey)
            matched = homeViewModel.filteredMaterial
        } else {
            homeViewModel.filteredMaterial = nil
        }
        viewModel.fetchScanContent(object: object, matchedMaterial: matched)
    }

    private var scanAccuracyReminder: some View {
        Label {
            Text(ScanGuidanceCopy.householdReminder)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        }
        .labelStyle(.titleAndIcon)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var captureControls: some View {
        HStack(spacing: 32) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                captureControlLabel(title: "Library", icon: "photo.on.rectangle.angled", prominent: false)
            }
            .buttonStyle(.plain)

            captureButton(title: "Camera", icon: "camera.fill", prominent: true) {
                guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
                    showCameraUnavailableAlert = true
                    return
                }
                showCameraPicker = true
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    @MainActor
    private func loadSelectedPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            uiImage = image.downsampledForClassification()
        } catch {
            return
        }
    }

    private func captureButton(title: String, icon: String, prominent: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            captureControlLabel(title: title, icon: icon, prominent: prominent)
        }
        .buttonStyle(.plain)
    }

    private func captureControlLabel(title: String, icon: String, prominent: Bool) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: prominent ? 64 : 52, height: prominent ? 52 : 52)
                .background(prominent ? AppTheme.primary : AppTheme.accent)
                .foregroundStyle(prominent ? Color.white : AppTheme.primaryDark)
                .clipShape(Circle())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    CameraView(classifier: ImageClassifier())
        .environmentObject(SettingsViewModel())
}