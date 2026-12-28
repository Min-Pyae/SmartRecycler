//
//  ScanKnowledgeBase.swift
//  SmartRecycler
//

import Foundation

/// On-device guidance inspired by Recycle Now, WRAP material facts, and general reuse practice.
enum ScanKnowledgeBase {

    struct Profile {
        let materials: [String]
        let recyclingBody: String
        let recyclingBullets: [String]
        let recycleNowQuery: String?
        let reuse: [String]
        let environmentalBody: String
        let environmentalBullets: [String]
    }

    private static let profiles: [String: Profile] = [
        "coffee_mug": Profile(
            materials: ["Ceramic or stoneware", "Sometimes porcelain or tempered glass"],
            recyclingBody: "Most mugs are not accepted in household recycling bins. Broken ceramics contaminate glass streams.",
            recyclingBullets: [
                "Intact mugs: donate to charity shops or community kitchens.",
                "Chipped or broken mugs: general waste unless your council runs a ceramics or hard-plastics drop-off.",
                "Metal travel mugs: remove batteries if electric; recycle metal parts at scrap or e-waste points when possible.",
            ],
            recycleNowQuery: "mugs",
            reuse: [
                "Desk pen holder or plant pot with drainage added.",
                "Measure scoops for rice, beans, or pet food.",
                "Gift as a DIY candle or succulent planter.",
            ],
            environmentalBody: "WRAP highlights that durable ceramics have high production energy but long lifetimes when reused.",
            environmentalBullets: [
                "Reusing a mug many times usually beats single-use cups on impacts.",
                "Mining and firing clay has a carbon footprint; extending product life reduces the need for new goods.",
            ]
        ),
        "water_bottle": Profile(
            materials: ["PET plastic (#1) or HDPE (#2)", "Metal flasks: stainless steel or aluminium"],
            recyclingBody: "Empty plastic drink bottles are widely collected in UK kerbside recycling when loose and squashed.",
            recyclingBullets: [
                "Remove cap and liner if your council asks; rinse and squash the bottle.",
                "Metal bottles go to metal recycling or reuse; check for mixed materials.",
            ],
            recycleNowQuery: "plastic-bottles",
            reuse: ["Refill for water or sports drinks.", "Bird feeder or watering can with holes drilled."],
            environmentalBody: "WRAP data shows recycling plastic bottles saves material versus virgin plastic when collected clean.",
            environmentalBullets: [
                "One reused bottle avoids repeated single-use packaging.",
                "Contamination reduces recycling quality; rinse before binning.",
            ]
        ),
    ]

    private static let materialEnvironmental: [String: (body: String, bullets: [String])] = [
        "plastic": (
            "WRAP emphasises reducing, reusing, then recycling plastics to cut litter and resource use.",
            ["Recycling plastic often uses less energy than virgin polymer when streams stay clean.", "Flexible films are harder to recycle; check local film collections."]
        ),
        "glass": (
            "Glass is endlessly recyclable in theory; WRAP promotes closed-loop bottle recycling.",
            ["Recycled cullet lowers furnace energy.", "Broken drinkware is not the same stream as bottle glass."]
        ),
        "metal": (
            "Metal packaging has high recycling value and WRAP supports separate capture at home.",
            ["Aluminium remelting saves significant energy vs. raw bauxite.", "Rinse cans to avoid food contamination."]
        ),
        "paper": (
            "Paper fibres shorten each cycle; WRAP recommends keeping paper clean and dry.",
            ["Recycled paper reduces tree pulp demand.", "Greasy or waxed paper often belongs in general waste."]
        ),
    ]

    static func profile(for objectLabel: String) -> Profile? {
        let key = objectLabel.lowercased().replacingOccurrences(of: " ", with: "_")
        if let exact = profiles[key] { return exact }

        for (name, profile) in profiles {
            if key.contains(name) || name.contains(key) { return profile }
        }

        if let material = RecycleMaterialHints.material(for: objectLabel) {
            return genericProfile(materialKey: material, objectLabel: objectLabel)
        }
        return nil
    }

    static func materialSection(
        for objectLabel: String,
        matchedMaterial: Material?,
        supplementalBullets: [String] = []
    ) -> TextSection? {
        var bullets: [String] = []
        var bodyParts: [String] = []

        if let profile = profile(for: objectLabel) {
            bodyParts.append(profile.materials.joined(separator: ". "))
            bullets.append(contentsOf: profile.materials)
        }

        if let matchedMaterial {
            bodyParts.append("This item is commonly linked to \(matchedMaterial.name.lowercased()) recycling streams.")
            bullets.append(contentsOf: matchedMaterial.foundIn)
        }

        for label in supplementalBullets where !bullets.contains(label) {
            bullets.append(label)
        }

        let body = bodyParts.joined(separator: " ")
        if body.isEmpty, bullets.isEmpty { return nil }

        return TextSection(body: body, bullets: bullets)
    }

    static func recyclingSection(for objectLabel: String, matchedMaterial: Material?) -> TextSection? {
        if let profile = profile(for: objectLabel) {
            let query = profile.recycleNowQuery ?? objectLabel.scanDisplayName
            let url = RecycleNowLinks.searchURL(for: query)
            return TextSection(
                body: profile.recyclingBody,
                bullets: profile.recyclingBullets,
                externalLink: url,
                externalLinkTitle: "Recycle Now"
            )
        }

        if let matchedMaterial {
            return TextSection(
                body: "Typical \(matchedMaterial.name.lowercased()) recycling advice. Confirm with your local council.",
                bullets: matchedMaterial.disposal,
                externalLink: RecycleNowLinks.itemDirectory,
                externalLinkTitle: "Recycle Now"
            )
        }
        return nil
    }

    static func reuseSuggestions(for objectLabel: String, matchedMaterial: Material?) -> [String] {
        if let profile = profile(for: objectLabel), !profile.reuse.isEmpty {
            return profile.reuse
        }
        if let matchedMaterial, !matchedMaterial.tips.isEmpty {
            return matchedMaterial.tips
        }
        return []
    }

    static func environmentalSection(for objectLabel: String) -> TextSection? {
        if let profile = profile(for: objectLabel) {
            return TextSection(
                body: profile.environmentalBody,
                bullets: profile.environmentalBullets,
                externalLink: URL(string: "https://wrap.org.uk"),
                externalLinkTitle: "WRAP"
            )
        }

        if let material = RecycleMaterialHints.material(for: objectLabel),
           let env = materialEnvironmental[material] {
            return TextSection(
                body: env.body,
                bullets: env.bullets,
                externalLink: URL(string: "https://wrap.org.uk"),
                externalLinkTitle: "WRAP"
            )
        }
        return nil
    }

    private static func genericProfile(materialKey: String, objectLabel: String) -> Profile {
        let name = objectLabel.scanDisplayName
        return Profile(
            materials: ["Usually \(materialKey)"],
            recyclingBody: "Follow local rules for \(materialKey) recycling.",
            recyclingBullets: ["Rinse containers when needed.", "Check Recycle Now or your council website for \(name)."],
            recycleNowQuery: materialKey,
            reuse: [],
            environmentalBody: materialEnvironmental[materialKey]?.body ?? "Reducing waste and reusing items cuts environmental pressure.",
            environmentalBullets: materialEnvironmental[materialKey]?.bullets ?? []
        )
    }
}