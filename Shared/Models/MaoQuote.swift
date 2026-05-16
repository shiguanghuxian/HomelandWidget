import Foundation

struct MaoQuote: Identifiable, Equatable, Sendable {
    let id: String
    let text: String
    let source: String
    let festivalIDs: [String]

    var displaySource: String {
        "《\(source)》"
    }

    var authorAttribution: String {
        "--- 毛泽东"
    }
}

enum MaoQuoteCatalog {
    static let defaultShowsQuote = true

    static let allQuotes: [MaoQuote] = [
        MaoQuote(id: "serve-people", text: "为人民服务。", source: "为人民服务", festivalIDs: ["party-day", "national-day"]),
        MaoQuote(id: "investigation", text: "没有调查，没有发言权。", source: "反对本本主义", festivalIDs: []),
        MaoQuote(id: "spark", text: "星星之火，可以燎原。", source: "星星之火，可以燎原", festivalIDs: ["party-day"]),
        MaoQuote(id: "people-history", text: "人民，只有人民，才是创造世界历史的动力。", source: "论联合政府", festivalIDs: ["national-day"]),
        MaoQuote(id: "true-hero", text: "群众是真正的英雄。", source: "农村调查的序言和跋", festivalIDs: ["labor-day"]),
        MaoQuote(id: "practice-truth", text: "人的正确思想，只能从社会实践中来。", source: "人的正确思想是从哪里来的？", festivalIDs: []),
        MaoQuote(id: "contradiction", text: "矛盾着的对立面又统一，又斗争。", source: "矛盾论", festivalIDs: []),
        MaoQuote(id: "study", text: "学习的敌人是自己的满足。", source: "中国革命战争的战略问题", festivalIDs: ["youth-day"]),
        MaoQuote(id: "modesty", text: "虚心使人进步，骄傲使人落后。", source: "中国共产党第八次全国代表大会开幕词", festivalIDs: ["children-day", "young-pioneers-day"]),
        MaoQuote(id: "unity", text: "团结起来，争取更大的胜利。", source: "论联合政府", festivalIDs: ["national-day", "party-day"]),
        MaoQuote(id: "self-reliance", text: "自己动手，丰衣足食。", source: "必须学会做经济工作", festivalIDs: ["labor-day"]),
        MaoQuote(id: "hard-work", text: "下定决心，不怕牺牲，排除万难，去争取胜利。", source: "愚公移山", festivalIDs: ["army-day", "national-day"]),
        MaoQuote(id: "paper-tiger", text: "一切反动派都是纸老虎。", source: "和美国记者安娜·路易斯·斯特朗的谈话", festivalIDs: ["army-day"]),
        MaoQuote(id: "serve-wholehearted", text: "全心全意地为人民服务。", source: "论联合政府", festivalIDs: ["party-day"]),
        MaoQuote(id: "seek-truth", text: "实事求是。", source: "改造我们的学习", festivalIDs: []),
        MaoQuote(id: "unite-criticism", text: "团结，批评，团结。", source: "关于正确处理人民内部矛盾的问题", festivalIDs: []),
        MaoQuote(id: "from-masses", text: "从群众中来，到群众中去。", source: "关于领导方法的若干问题", festivalIDs: ["labor-day"]),
        MaoQuote(id: "policy-life", text: "政策和策略是党的生命。", source: "目前形势和我们的任务", festivalIDs: ["party-day"]),
        MaoQuote(id: "people-war", text: "兵民是胜利之本。", source: "论持久战", festivalIDs: ["army-day"]),
        MaoQuote(id: "patience", text: "最后胜利，往往在于再坚持一下的努力之中。", source: "论持久战", festivalIDs: ["army-day"]),
        MaoQuote(id: "new-year", text: "夺取新的胜利。", source: "将革命进行到底", festivalIDs: ["new-year", "spring-festival"]),
        MaoQuote(id: "youth", text: "世界是你们的，也是我们的。", source: "在莫斯科大学接见中国留学生和实习生时的谈话", festivalIDs: ["youth-day"]),
        MaoQuote(id: "young-energy", text: "青年人朝气蓬勃，正在兴旺时期。", source: "在莫斯科大学接见中国留学生和实习生时的谈话", festivalIDs: ["youth-day"]),
        MaoQuote(id: "children", text: "好好学习，天天向上。", source: "题词", festivalIDs: ["children-day", "young-pioneers-day"]),
        MaoQuote(id: "literature-people", text: "为什么人的问题，是一个根本的问题。", source: "在延安文艺座谈会上的讲话", festivalIDs: []),
        MaoQuote(id: "fear-no-hardship", text: "我们的同志在困难的时候，要看到成绩。", source: "为人民服务", festivalIDs: []),
        MaoQuote(id: "bright-future", text: "光明在前。", source: "愚公移山", festivalIDs: ["new-year", "spring-festival"]),
        MaoQuote(id: "discipline", text: "加强纪律性，革命无不胜。", source: "加强纪律性，革命无不胜", festivalIDs: ["army-day", "party-day"]),
        MaoQuote(id: "work-method", text: "抓而不紧，等于不抓。", source: "党委会的工作方法", festivalIDs: []),
        MaoQuote(id: "main-task", text: "对于主要的矛盾，必须集中力量解决。", source: "矛盾论", festivalIDs: []),
        MaoQuote(id: "independence", text: "独立自主，自力更生。", source: "抗日战争胜利后的时局和我们的方针", festivalIDs: ["national-day"]),
        MaoQuote(id: "people-stand", text: "站在最大多数劳动人民的一面。", source: "论联合政府", festivalIDs: ["labor-day"]),
        MaoQuote(id: "serve-comrades", text: "对同志对人民要满腔热忱。", source: "纪念白求恩", festivalIDs: ["party-day"]),
        MaoQuote(id: "road", text: "道路是曲折的，前途是光明的。", source: "关于重庆谈判", festivalIDs: ["new-year"]),
        MaoQuote(id: "nation", text: "中国人民从此站起来了。", source: "中国人民政治协商会议第一届全体会议开幕词", festivalIDs: ["national-day"]),
        MaoQuote(id: "build", text: "我们应当努力工作。", source: "中国共产党在民族战争中的地位", festivalIDs: []),
        MaoQuote(id: "cadres", text: "政治路线确定之后，干部就是决定的因素。", source: "中国共产党在民族战争中的地位", festivalIDs: ["party-day"]),
        MaoQuote(id: "army", text: "没有一个人民的军队，便没有人民的一切。", source: "论联合政府", festivalIDs: ["army-day"]),
        MaoQuote(id: "young-pioneer", text: "准备着，为共产主义事业而奋斗。", source: "题词", festivalIDs: ["young-pioneers-day"]),
        MaoQuote(id: "spring", text: "一年之计在于春。", source: "题词", festivalIDs: ["spring-festival"])
    ]

    static func quote(
        on date: Date,
        event: FestivalEvent? = nil,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> MaoQuote {
        if let event {
            let festivalQuotes = allQuotes.filter { $0.festivalIDs.contains(event.id) }
            if !festivalQuotes.isEmpty {
                return festivalQuotes[stableIndex(for: date, salt: event.id, count: festivalQuotes.count, calendar: calendar)]
            }
        }

        return allQuotes[stableIndex(for: date, salt: "daily", count: allQuotes.count, calendar: calendar)]
    }

    private static func stableIndex(for date: Date, salt: String, count: Int, calendar: Calendar) -> Int {
        guard count > 0 else { return 0 }

        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let daySeed = (components.year ?? 0) * 10_000 + (components.month ?? 0) * 100 + (components.day ?? 0)
        let saltSeed = salt.unicodeScalars.reduce(0) { partial, scalar in
            partial &+ Int(scalar.value)
        }
        return abs(daySeed &+ saltSeed) % count
    }
}
