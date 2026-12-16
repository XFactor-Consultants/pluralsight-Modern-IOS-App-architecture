import Foundation

final class Analytics {
    static let shared = Analytics()

    private(set) var events: [String] = []

    func track(_ name: String) {
        events.append(name)
        print("analytics:", name)
    }
}
