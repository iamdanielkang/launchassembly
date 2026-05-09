import HotwireNative
import Foundation

extension Hotwire {
    /// The base URL for the Rails application.
    /// In debug builds, points to localhost for simulator testing.
    /// In release builds, points to the production server.
    static var appBaseURL: URL {
        #if DEBUG
        // Use localhost for iOS Simulator testing
        // Change this to your local network IP if testing on a physical device
        return URL(string: "http://localhost:3000")!
        #else
        // TODO: Replace with your production URL
        return URL(string: "https://www.launchassembly.com.au")!
        #endif
    }
}
