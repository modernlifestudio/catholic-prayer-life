import Foundation
var fails = 0
func check(_ y: Int, _ m: Int, _ d: Int, _ season: String, _ week: Int?, _ feast: String?, _ colour: LiturgicalColour) {
  let r = LiturgicalCalc.day(year: y, month: m, day: d)
  let ok = r.seasonKey == season && r.week == week && r.feastKey == feast && r.colour == colour
  if !ok { fails += 1; print("FAIL \(y)-\(m)-\(d): got \(r)") }
}
check(2026,12,13,"advent",3,"gaudete",.rose)
check(2026,12,8,"advent",2,"immaculate",.white)
check(2024,12,8,"advent",2,nil,.violet)
check(2024,12,9,"advent",2,"immaculate",.white)
check(2026,11,29,"advent",1,nil,.violet)
check(2026,11,22,"ordinary",34,"christKing",.white)
check(2026,12,25,"christmas",nil,"christmasDay",.white)
check(2026,12,27,"christmas",nil,"holyFamily",.white)
check(2027,12,26,"christmas",nil,"holyFamily",.white)
check(2022,12,30,"christmas",nil,"holyFamily",.white)
check(2027,1,1,"christmas",nil,"maryMother",.white)
check(2027,1,6,"christmas",nil,"epiphany",.white)
check(2027,1,10,"christmas",nil,"baptism",.white)
check(2027,1,11,"ordinary",1,nil,.green)
check(2027,1,17,"ordinary",2,nil,.green)
check(2026,2,17,"ordinary",6,nil,.green)
check(2026,2,18,"lent",nil,"ashWednesday",.violet)
check(2026,2,22,"lent",1,nil,.violet)
check(2026,3,15,"lent",4,"laetare",.rose)
check(2026,3,19,"lent",4,"joseph",.white)
check(2024,3,25,"lent",6,nil,.violet)
check(2026,3,29,"lent",6,"palmSunday",.red)
check(2026,4,2,"triduum",nil,"holyThursday",.white)
check(2026,4,3,"triduum",nil,"goodFriday",.red)
check(2026,4,4,"triduum",nil,"holySaturday",.violet)
check(2026,4,5,"easter",1,"easterSunday",.white)
check(2026,4,12,"easter",2,"divineMercy",.white)
check(2026,5,14,"easter",6,"ascension",.white)
check(2026,5,24,"easter",nil,"pentecost",.red)
check(2026,5,25,"ordinary",8,nil,.green)
check(2026,5,31,"ordinary",9,"trinity",.white)
check(2026,6,29,"ordinary",13,"peterPaul",.red)
check(2026,11,2,"ordinary",31,"allSouls",.violet)
check(2027,3,28,"easter",1,"easterSunday",.white)
check(2027,2,10,"lent",nil,"ashWednesday",.violet)
check(2027,5,16,"easter",nil,"pentecost",.red)
check(2026,12,12,"advent",2,"guadalupe",.white)
check(2027,12,12,"advent",3,"gaudete",.rose)
// Every day 1900-2100 resolves, weeks in range
for y in 1900...2100 { for m in 1...12 { for d in 1...28 {
  let r = LiturgicalCalc.day(year: y, month: m, day: d)
  if let w = r.week, !(1...34).contains(w) { fails += 1; print("week out of range \(y)-\(m)-\(d) \(r)") }
  for l in ComplicationTexts.supported {
    let h = ComplicationTexts.headline(r, l)
    if h.isEmpty || ComplicationTexts.table[l]?[r.seasonKey] == nil { fails += 1; print("missing text \(l) \(r)") }
    if let f = r.feastKey, ComplicationTexts.table[l]?[f] == nil { fails += 1; print("missing feast \(l) \(f)") }
  }
}}}
let enKeys = Set(ComplicationTexts.table["en"]!.keys)
for l in ComplicationTexts.supported where Set(ComplicationTexts.table[l]!.keys) != enKeys { fails += 1; print("key mismatch \(l): \(enKeys.symmetricDifference(Set(ComplicationTexts.table[l]!.keys)))") }
for h in 0..<24 { _ = LiturgicalCalc.promptKey(hour: h, seasonKey: "easter") }
print(LiturgicalCalc.mysteriesKey(year: 2026, month: 12, day: 13), LiturgicalCalc.promptKey(hour: 13, seasonKey: "easter"))
for l in ComplicationTexts.supported { print(l, "|", ComplicationTexts.headline(LiturgicalCalc.day(year: 2026, month: 12, day: 14), l), "|", ComplicationTexts.headline(LiturgicalCalc.day(year: 2026, month: 12, day: 13), l)) }
print(fails == 0 ? "ALL PASS" : "FAILS \(fails)")
