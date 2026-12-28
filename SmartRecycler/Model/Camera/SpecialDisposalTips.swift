//
//  SpecialDisposalTips.swift
//  SmartRecycler
//

import Foundation

struct SpecialDisposalGuide {
    let title: String
    let summary: String
    let tips: [String]
    let learnMoreURL: URL?
}

enum SpecialDisposalTips {

    static func guide(for objectName: String) -> SpecialDisposalGuide? {
        let name = objectName.lowercased()

        if name.contains("laptop") || name.contains("notebook computer") {
            return SpecialDisposalGuide(
                title: "Laptops & computers",
                summary: "Electronics are not curbside recycling. Use certified e-waste programs instead.",
                tips: [
                    "Back up files, then sign out of accounts and wipe storage if you recycle or donate.",
                    "Remove batteries only if your local program asks you to; many take the whole device.",
                    "Find a municipal e-waste drop-off, retailer take-back, or licensed recycler near you.",
                ],
                learnMoreURL: URL(string: "https://www.epa.gov/recycle/electronics-donation-and-recycling")
            )
        }

        if name.contains("phone") || name.contains("cellular") || name.contains("iphone") || name.contains("tablet") {
            return SpecialDisposalGuide(
                title: "Phones & tablets",
                summary: "Treat as e-waste. Never put phones or tablets in household recycling bins.",
                tips: [
                    "Erase personal data and remove SIM or memory cards if applicable.",
                    "Many phone stores and councils offer free small-electronics recycling.",
                    "Damaged batteries should go to a hazardous-waste or battery collection point.",
                ],
                learnMoreURL: URL(string: "https://www.epa.gov/recycle/electronics-donation-and-recycling")
            )
        }

        if name.contains("battery") {
            return SpecialDisposalGuide(
                title: "Batteries",
                summary: "Batteries are hazardous waste and must not go in regular bins.",
                tips: [
                    "Tape battery terminals on loose cells to prevent fires.",
                    "Use designated battery bins at supermarkets, libraries, or council sites.",
                    "Large rechargeable packs (e-bikes, laptops) need approved e-waste handlers.",
                ],
                learnMoreURL: URL(string: "https://www.epa.gov/recycle/used-household-batteries")
            )
        }

        if name.contains("monitor") || name.contains("keyboard") || name.contains("printer") {
            return SpecialDisposalGuide(
                title: "Office electronics",
                summary: "Monitors, printers, and peripherals belong in e-waste streams.",
                tips: [
                    "Check manufacturer mail-back or trade-in programs.",
                    "Donate working gear to refurbishment charities when possible.",
                    "Do not break CRT or LCD screens. Bring them whole to e-waste collection.",
                ],
                learnMoreURL: URL(string: "https://www.epa.gov/recycle/electronics-donation-and-recycling")
            )
        }

        return nil
    }

    static func isLikelyElectronics(_ objectName: String) -> Bool {
        guide(for: objectName) != nil
    }
}