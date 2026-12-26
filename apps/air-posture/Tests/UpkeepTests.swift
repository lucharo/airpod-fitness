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

    func testPauseEndsAudioRecovery() async throws {
        let tone = FeedbackTone()
        try tone.start()
        defer { tone.stop() }
        let center = NotificationCenter.default
        func interrupt(_ type: AVAudioSession.InterruptionType) {
            center.post(name: AVAudioSession.interruptionNotification, object: nil,
                        userInfo: [AVAudioSessionInterruptionTypeKey: type.rawValue])
        }

        interrupt(.began)
        XCTAssertTrue(tone.interrupted)
        interrupt(.ended)
        center.post(name: AVAudioSession.routeChangeNotification, object: nil)
        tone.stop()
        let count = tone.interruptions
        var recoveries = 0
        tone.onResumed = { recoveries += 1 }
        interrupt(.began)
        interrupt(.ended)
        center.post(name: AVAudioSession.routeChangeNotification, object: nil)
        center.post(name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        // Enqueue a fence after the half-second recovery callbacks on the same queue.
        await withCheckedContinuation { done in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { done.resume() }
        }
        XCTAssertEqual(tone.interruptions, count)
        XCTAssertEqual(recoveries, 0)
        XCTAssertFalse(tone.isRunning)

        try tone.start()
        let before = tone.interruptions
        interrupt(.began)
        XCTAssertEqual(tone.interruptions, before + 1)
        center.post(name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
        XCTAssertEqual(recoveries, 1)
        XCTAssertTrue(tone.isRunning)
    }

}
