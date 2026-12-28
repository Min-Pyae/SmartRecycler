//
//  ArticlesDetailView.swift
//  SmartRecycler
//
//  Created by Chris Min on 01/04/2024.
//

import SwiftUI

struct ArticlesDetailView: View {

    let article: Article

    var body: some View {
        if let url = URL(string: article.webUrl) {
            InAppWebScreen(url: url, title: article.webTitle)
        } else {
            ContentUnavailableView("Could not open article", systemImage: "exclamationmark.triangle")
        }
    }
}