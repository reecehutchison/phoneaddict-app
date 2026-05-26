//
//  Font+Brand.swift
//  Elmsprout
//

import SwiftUI

extension Font {
    // MARK: - Serif (New York) — emotional / display moments

    /// Hero numerals (Day counter). Fixed size because it's a one-off display treatment.
    static let elmHero = Font.system(size: 84, weight: .semibold, design: .serif)

    /// Big emotional headers ("This is a craving.", "You resisted.")
    static let elmTitle = Font.system(.largeTitle, design: .serif, weight: .semibold)

    /// Screen titles ("Breathe with us", "Pick one")
    static let elmSubtitle = Font.system(.title2, design: .serif, weight: .regular)

    /// Italic Marlatt-style quotes
    static let elmQuote = Font.system(.callout, design: .serif, weight: .regular)

    /// In-flow timer numerals (Urge Surf 5:00, Cold Water 30s)
    static let elmTimer = Font.system(size: 64, weight: .semibold, design: .serif).monospacedDigit()

    // MARK: - Sans (SF Pro) — body + interactive

    /// Card-prominent labels ("Feeling an urge?", tool titles)
    static let elmCardTitle = Font.system(.title3, weight: .semibold)

    /// Default body copy
    static let elmBody = Font.system(.body, weight: .regular)

    /// Emphasized body ("Who do you trust right now?")
    static let elmBodyEmphasis = Font.system(.body, weight: .medium)

    /// Primary button labels ("Continue", "Done", "Back to home")
    static let elmButton = Font.system(.body, weight: .semibold)

    /// Secondary/footer labels, captions, supporting metadata
    static let elmCaption = Font.system(.caption, weight: .regular)

    /// Mid-size hint copy ("Tap to ride it out")
    static let elmFootnote = Font.system(.footnote, weight: .regular)
}
