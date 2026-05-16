import Foundation

enum HomelandSymbol: String, CaseIterable, Identifiable, Hashable, Sendable {
    case nationalFlag
    case nationalEmblem
    case partyFlag
    case partyEmblem
    case youngPioneersFlag
    case youngPioneersEmblem
    case redScarf

    var id: String { rawValue }

    var title: String {
        switch self {
        case .nationalFlag: "国旗"
        case .nationalEmblem: "国徽"
        case .partyFlag: "党旗"
        case .partyEmblem: "党徽"
        case .youngPioneersFlag: "少先队队旗"
        case .youngPioneersEmblem: "少先队队徽"
        case .redScarf: "红领巾"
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
        case .redScarf: "红领巾"
        }
    }

    var systemImage: String {
        switch self {
        case .nationalFlag, .partyFlag, .youngPioneersFlag: "flag.fill"
        case .nationalEmblem, .partyEmblem, .youngPioneersEmblem: "seal.fill"
        case .redScarf: "triangle.fill"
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
        case .redScarf: "official_red_scarf"
        }
    }

    var requiresUnmodifiedOfficialRendering: Bool {
        officialImageName != nil
    }

    var assetKey: String {
        switch self {
        case .redScarf:
            HomelandSymbol.youngPioneersFlag.rawValue
        default:
            rawValue
        }
    }
}
