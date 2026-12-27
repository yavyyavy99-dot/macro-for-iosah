import Foundation

enum SystemRunStore {
    // Replace this with the same App Group ID configured in both Xcode targets.
    static let appGroup = "group.com.example.SystemRun"
    static let notesKey = "systemrun.notes"
    static let triggerKey = "systemrun.triggers"
    static let loopDelayKey = "systemrun.loopDelay"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroup) ?? .standard
    }

    static func loadNotes() -> [String] {
        defaults.stringArray(forKey: notesKey) ?? ["Write your note here"]
    }

    static func saveNotes(_ notes: [String]) {
        defaults.set(notes, forKey: notesKey)
    }
}
