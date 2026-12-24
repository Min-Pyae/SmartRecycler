//
//  DetailView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct ScanDetailMaterialView: View {

    var material: Material?

    var body: some View {
        if let material {
            VStack(spacing: 16) {
                MaterialHeroView(material: material)
                MaterialDetailSections(material: material, showFoundIn: false)
            }
        }
    }
}