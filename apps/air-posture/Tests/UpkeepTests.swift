import AVFoundation
import XCTest
@testable import AirPosture

@MainActor
final class UpkeepTests: XCTestCase {
    func testOnlyTheReminderSurvivesANewTracker() async {
        let defaults = UserDefaults.standard
        let key = "stillReminderMinutes"
        let saved = defaults.object(forKey: key)
        defer { defaults.set(saved, forKey: key) }
        defaults.removeObject(forKey: key)

        let tracker = PostureTracker()
        XCTAssertEqual(tracker.stillReminderMinutes, 30)
        tracker.stillReminderMinutes = 47
        tracker.baselinePitch = -10

        let next = PostureTracker()
        XCTAssertEqual(next.stillReminderMinutes, 47)
        XCTAssertNil(next.baselinePitch)
    }

}
