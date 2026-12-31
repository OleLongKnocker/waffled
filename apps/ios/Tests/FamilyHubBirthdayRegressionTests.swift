import Foundation
import Testing
@testable import Waffled

// Family calendar date-only regression cases. All fixtures are synthetic.
@Suite struct FamilyHubBirthdayRegressionTests {
    private let zones = ["America/New_York", "America/Los_Angeles", "UTC", "Pacific/Auckland"]
        .map { TimeZone(identifier: $0)! }

    @Test func yearBoundariesLeapDaysAndDSTKeepTheirCalendarDate() throws {
        let dates = ["1999-12-31", "2000-01-01", "2000-02-29", "2026-03-08", "2026-11-01"]
        for tz in zones {
            for date in dates {
                for stored in [date, date + "T00:00:00.000Z"] {
                    let picked = try #require(PersonBirthday.parse(stored, tz: tz))
                    #expect(PersonBirthday.format(picked, tz: tz) == date, "\(tz.identifier): \(stored)")
                    let payload = try #require(PersonBirthday.saved(picked, had: true, tz: tz))
                    let data = try JSONEncoder().encode(["birthday": payload])
                    let decoded = try JSONDecoder().decode([String: String].self, from: data)
                    #expect(decoded["birthday"] == date, "Unchanged profile save in \(tz.identifier)")
                }
            }
        }
    }

    @Test func selectingANewDateInTheEveningKeepsThatLocalDate() throws {
        let tz = try #require(TimeZone(identifier: "America/New_York"))
        let calendar = Cal.gregorian(tz)
        let picked = try #require(calendar.date(from: DateComponents(year: 2000, month: 1, day: 1, hour: 23, minute: 30)))
        let payload = try #require(PersonBirthday.saved(picked, had: false, tz: tz))
        let data = try JSONEncoder().encode(["birthday": payload])
        let decoded = try JSONDecoder().decode([String: String].self, from: data)
        #expect(decoded["birthday"] == "2000-01-01")
    }
}
