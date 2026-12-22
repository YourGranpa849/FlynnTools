import Foundation
@main enum InspectionTests {
    static func main() throws {
        for model in FTModel.allCases {
            var x = FTInspection(model:model)
            let steps = x.steps
            precondition(Set(steps.map(\.id)).count == steps.count)
            let titles = Set(steps.map(\.title)), spec = model.spec
            for part in ["Ring/Silent switch","Action button","Camera Control","Home button"] { precondition(titles.contains(part) == spec.buttons.contains(part),"\(spec.name): \(part)") }
            precondition(titles.contains("Touch ID") == spec.touchID && titles.contains("Face ID") == !spec.touchID)
            precondition(titles.contains("0.5× Ultra Wide photo") == spec.rear.contains{$0.contains("Ultra Wide")})
            precondition(titles.contains("Rear telephoto photo") == spec.rear.contains{$0.contains("Telephoto")})
            precondition(titles.contains("Wireless charging") == (spec.wireless != nil) && titles.contains("Headphone jack") == spec.jack && titles.contains("Hinge") == spec.folds)
            precondition(titles.contains(spec.port+" power"))
            precondition(x.verdict.hasPrefix("NOT YET"))
            for s in steps { x.mark(s,.pass,"") }
            precondition(x.verdict.hasPrefix("KEEP"))
            var later = FTInspection(model:model)
            later.created = x.created.addingTimeInterval(60)
            var prior = x
            prior.created = x.created.addingTimeInterval(-60)
            later.mark(steps[3],.problem,"")
            precondition(later.compare(to:prior)?.contains("New issue") == true)
            precondition(prior.compare(to:later) == nil)
            precondition(x.compare(to:x) == nil)
            precondition(later.compare(to:FTInspection(model:FTModel.allCases.first{$0 != model}!)) == nil)
            var optional = x
            optional.mark(steps.first{$0.title=="Bluetooth"}!,.skipped,"")
            precondition(optional.verdict.hasPrefix("KEEP") && optional.verdict.contains("Bluetooth"))
            var urgent = x
            urgent.mark(steps[0],.problem,"")
            precondition(urgent.verdict.hasPrefix("RETURN"))
            urgent.mark(steps[1],.problem,"")
            urgent.mark(steps[1],.pass,"")
            precondition(urgent.verdict.contains("Stop using"))
            let old = try JSONDecoder().decode(FTRecord.self,from:Data(#"{"outcome":"Worked","note":"","time":0}"#.utf8))
            precondition(old.evidence == nil)
            for (observation,expected) in [(FTObservation.skipped,"NOT YET"),(.uncertain,"NOT YET"),(.problem,"NOT YET"),(.problem,"RETURN"),(.pass,"NOT YET")] {
                x.mark(steps[2],observation,"test")
                precondition(x.verdict.hasPrefix(expected))
            }
            let y = try JSONDecoder().decode(FTInspection.self,from:JSONEncoder().encode(x))
            precondition(y.report == x.report)
        }
        // Checklists saved by 0.5.2 and earlier: the same models, with the same number of steps.
        for (name,count) in [("iPhone 15",43),("iPhone 17",44),("iPhone 18 Pro",47)] {
            let saved = try JSONDecoder().decode(FTInspection.self,from:Data(#"{"id":"00000000-0000-0000-0000-000000000001","model":"\#(name)","created":0,"log":{"Power/USB-C power":[{"outcome":"Worked","note":"","time":0}]}}"#.utf8))
            precondition(saved.model.rawValue == name && saved.steps.count == count && saved.passed == 1)
            let written = String(decoding:try JSONEncoder().encode([saved.model]),as:UTF8.self)
            precondition(written == "[\"\(name)\"]")
        }
        precondition(FTModel(rawValue:"iPhone 99") == nil)
        print("Checklist tests passed for",FTModel.allCases.count,"models")
    }
}
