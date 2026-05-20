import SwiftUI
import SwiftData
import CoreText

@main
struct EmotionsInActionApp: App {
    init() {
        Self.registerCustomFonts()
    }

    var body: some Scene {
        WindowGroup {
            NavBar()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: LoggedEmotion.self)
    }

    private static func registerCustomFonts() {
        let names = ["Raleway-VariableFont_wght", "Raleway-Italic-VariableFont_wght"]
        for name in names {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
