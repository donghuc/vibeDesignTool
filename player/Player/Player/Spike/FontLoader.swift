// Registers every .ttf shipped in the app bundle, so no Info.plist entry is needed.
// Works the same on iOS and macOS.

import Foundation
import CoreText

enum FontLoader {
    private(set) static var registered = 0

    static func registerBundledFonts() {
        guard let enumerator = FileManager.default.enumerator(
            at: Bundle.main.bundleURL, includingPropertiesForKeys: nil
        ) else { return }
        for case let url as URL in enumerator where url.pathExtension.lowercased() == "ttf" {
            var error: Unmanaged<CFError>?
            if CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
                registered += 1
            }
        }
    }
}
