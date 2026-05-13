import SwiftUI
import CoreText

@main
struct EmotionsInActionApp: App {
    init() {
        Self.registerCustomFonts()
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ContinentsView()
            }
            .preferredColorScheme(.light)
        }
    }

    private static func registerCustomFonts() {
        let names = ["Raleway-VariableFont_wght", "Raleway-Italic-VariableFont_wght"]
        for name in names {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
