import Foundation

enum HomelandSymbolBackgroundKind: String, CaseIterable, Hashable, Sendable {
    case flagScenery
    case emblemLandmark
}

enum HomelandSymbol: String, CaseIterable, Identifiable, Hashable, Sendable {
    case nationalEmblem
    case nationalFlag
    case partyEmblem
    case partyFlag
    case youngPioneersEmblem
    case youngPioneersFlag

    var id: String { rawValue }

    static let displayOrder: [HomelandSymbol] = [
        .nationalEmblem,
        .nationalFlag,
        .partyEmblem,
        .partyFlag,
        .youngPioneersEmblem,
        .youngPioneersFlag
    ]

    var title: String {
        switch self {
        case .nationalFlag: "国旗"
        case .nationalEmblem: "国徽"
        case .partyFlag: "党旗"
        case .partyEmblem: "党徽"
        case .youngPioneersFlag: "少先队队旗"
        case .youngPioneersEmblem: "少先队队徽"
        }
    }

    var shortTitle: String {
        switch self {
        case .youngPioneersFlag: "队旗"
        case .youngPioneersEmblem: "队徽"
        case .nationalFlag: "国旗"
        case .nationalEmblem: "国徽"
        case .partyFlag: "党旗"
        case .partyEmblem: "党徽"
        }
    }

    var systemImage: String {
        switch self {
        case .nationalFlag, .partyFlag, .youngPioneersFlag: "flag.fill"
        case .nationalEmblem, .partyEmblem, .youngPioneersEmblem: "seal.fill"
        }
    }

    var officialImageName: String? {
        switch self {
        case .nationalFlag: "official_national_flag"
        case .nationalEmblem: "official_national_emblem"
        case .partyFlag: "official_party_flag"
        case .partyEmblem: "official_party_emblem"
        case .youngPioneersFlag: "official_young_pioneers_flag"
        case .youngPioneersEmblem: "official_young_pioneers_emblem"
        }
    }

    var requiresUnmodifiedOfficialRendering: Bool {
        officialImageName != nil
    }

    var backgroundKind: HomelandSymbolBackgroundKind {
        switch self {
        case .nationalFlag, .partyFlag, .youngPioneersFlag:
            .flagScenery
        case .nationalEmblem, .partyEmblem, .youngPioneersEmblem:
            .emblemLandmark
        }
    }

    var assetKey: String {
        rawValue
    }
}
