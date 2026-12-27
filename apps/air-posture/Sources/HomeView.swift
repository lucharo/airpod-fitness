import SwiftUI

/// Main screen: a gauge, one status, one button, settings behind a gear.
struct HomeView: View {
    @ObservedObject var tracker: PostureTracker
    @State private var showSettings = false
    @State private var showRecorder = ProcessInfo.processInfo.arguments.contains("-recorder")

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer(minLength: 0)
                if tracker.baselinePitch == nil {
                    VStack(spacing: 12) {
                        Text("Calibrate to turn on posture nudges")
                            .font(.title2.weight(.semibold))
                        Text("Put your AirPods in. Tap Calibrate, then look straight ahead and hold still until the chime.")
                            .foregroundStyle(.secondary)
                        CalibrateButton(tracker: tracker, title: "Calibrate")
                            .buttonStyle(.borderedProminent)
                            .tint(.primary)
                            .foregroundStyle(Color(uiColor: .systemBackground))
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                } else {
                    AngleGauge(tracker: tracker)
                    if !tracker.triedDemo {
                        CalibrateButton(tracker: tracker)
                            .buttonStyle(.bordered)
                            .tint(.primary)
                    }
                }
                Spacer(minLength: 0)
                if tracker.suggestRecalibrate {
                    VStack(spacing: 8) {
                        Label("AirPod back in. Its angle may have changed.", systemImage: "airpods")
                            .font(.subheadline.weight(.semibold))
                        HStack {
                            CalibrateButton(tracker: tracker, title: "Recalibrate")
                                .buttonStyle(.borderedProminent).tint(.primary)
                                .foregroundStyle(Color(uiColor: .systemBackground))
                            Button("Not now") { tracker.suggestRecalibrate = false }.buttonStyle(.bordered).tint(.primary)
                        }
                    }
                }
                if tracker.running && !tracker.soundOK && !PostureTracker.isDemo {
                    VStack(spacing: 8) {
                        Label("Sound is off: another app took the audio", systemImage: "speaker.slash")
                            .font(.subheadline.weight(.semibold))
                        Button("Turn sound back on") { tracker.restoreSound() }
                            .buttonStyle(.borderedProminent).tint(.primary)
                            .foregroundStyle(Color(uiColor: .systemBackground))
                    }
                }
                if tracker.triedDemo {
                    VStack(spacing: 8) {
                        Label("Demo: simulated head movement, no sound", systemImage: "play.circle")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Button("Exit demo") { tracker.exitDemo() }
                            .buttonStyle(.bordered).tint(.primary)
                    }
                }
                if !tracker.connected && tracker.running {
                    Label("AirPods not connected", systemImage: "airpods")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                Button {
                    tracker.running ? tracker.stop() : tracker.start()
                } label: {
                    Label(tracker.running ? "Pause" : "Resume",
                          systemImage: tracker.running ? "pause.fill" : "play.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
                .tint(.primary)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
            .navigationTitle("Heads Up!")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !tracker.triedDemo {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { showRecorder = true } label: { Label("Record", systemImage: "record.circle") }
                            .labelStyle(.titleAndIcon)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape") }
                        .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(tracker: tracker)
            }
            .fullScreenCover(isPresented: $showRecorder) {
                RecordView(tracker: tracker)
            }
        }
    }
}

/// Shared wording; colour never carries the meaning on its own (icon + words).
struct StatusLine: View {
    @ObservedObject var tracker: PostureTracker
    var body: some View {
        if !tracker.running {
            Label("Paused", systemImage: "pause.circle")
        } else if !tracker.connected && !PostureTracker.isDemo {
            Label("Paused: AirPods disconnected", systemImage: "airpods")
        } else if tracker.pausedForAirPod {
            Label("Paused: an AirPod is out", systemImage: "airpods")
        } else if tracker.isUpright {
            Label("Head level", systemImage: "checkmark.circle.fill")
        } else {
            Label("Head dropping", systemImage: "arrow.down.circle.fill")
        }
    }
}
