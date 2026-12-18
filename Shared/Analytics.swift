import Foundation

final class Analytics {

    private(set) var events: [String] = []

    func track(_ name: String) {
        events.append(name)
        print("analytics:", name)
    }
}
