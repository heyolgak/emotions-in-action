import SwiftUI

enum EmotionData {
    static let all: [Emotion] = [anger, fear, disgust, sadness, enjoyment]

    // Ranges + per-state peak offsets are mirrored from the live atlas-of-emotions
    // source (static/emotionsData.json + src/states.js). The states.js
    // `isosceles()` does `min = state.range.min - 1`, so the values stored
    // here are already the post-transform draw coordinates:
    //   rangeMin == JSON range.min - 1
    //   rangeMax == JSON range.max
    // Gradient stops mirror states.js #<emotion>-gradient definitions exactly.

    // MARK: - Anger

    static let anger = Emotion(
        id: "anger", name: "Anger", color: .anger,
        colorPalette: [
            [204, 28, 23], [208, 46, 53], [212, 65, 63],
            [216, 83, 73], [220, 102, 83], [224, 120, 92], [228, 135, 102]
        ],
        gradientStops: [
            GradientStop(color: Color(red: 228/255, green: 135/255, blue: 102/255).opacity(0.2), location: 0.0),
            GradientStop(color: Color(red: 204/255, green: 28/255,  blue: 43/255 ),              location: 1.0),
        ],
        states: makeStates([
            ("annoyance",         "Annoyance",         "Very mild anger caused by a nuisance or inconvenience",         1, 0,  2, -0.5,  0.0),
            ("frustration",       "Frustration",       "A response to repeated failures to overcome an obstacle",       2, 0, 10, -1.5, -0.5),
            ("argumentativeness", "Argumentativeness", "A tendency to engage in disagreements",                         3, 1, 10,  0.0,  0.0),
            ("bitterness",        "Bitterness",        "Anger after unfair treatment",                                  4, 2, 10,  0.5,  0.0),
            ("exasperation",      "Exasperation",      "Anger caused by a repeated or strong nuisance",                 5, 3,  7, -0.5,  0.0),
            ("vengefulness",      "Vengefulness",      "Desire to retaliate after one is hurt",                         6, 4, 10,  0.5,  0.0),
            ("fury",              "Fury",              "Uncontrolled and often violent anger",                          7, 9, 10,  0.0,  0.0),
        ])
    )

    // MARK: - Fear

    static let fear = Emotion(
        id: "fear", name: "Fear", color: .fear,
        colorPalette: [
            [143, 39, 139], [156, 41, 153], [196, 49, 194],
            [209, 51, 207], [223, 53, 221], [235, 56, 234], [248, 58, 248]
        ],
        gradientStops: [
            GradientStop(color: Color(red: 248/255, green: 58/255, blue: 248/255).opacity(0.1), location: 0.0),
            GradientStop(color: Color(red: 143/255, green: 39/255, blue: 139/255),              location: 1.0),
        ],
        states: makeStates([
            ("trepidation", "Trepidation", "Anticipation of the possibility of danger",                                          1, 0,  3,  0.00,  0.0),
            ("anxiety",     "Anxiety",     "Fear of an anticipated or actual threat and uncertainty about one's ability to cope", 2, 0, 10,  0.00,  0.0),
            ("nervousness", "Nervousness", "Uncertainty as to whether there is a danger",                                        3, 1,  7, -0.50,  0.0),
            ("dread",       "Dread",       "Anticipation of severe danger",                                                      4, 5, 10, -0.50, -0.5),
            ("desperation", "Desperation", "A response to the inability to reduce danger",                                       5, 8, 10, -1.00, -1.0),
            ("panic",       "Panic",       "Sudden uncontrollable fear",                                                         6, 9, 10, -0.70, -0.8),
            ("horror",      "Horror",      "A mixture of fear, disgust, and shock",                                              7, 9, 10, -0.35, -0.4),
            ("terror",      "Terror",      "Intense, overpowering fear",                                                         8, 9, 10,  0.00,  0.0),
        ])
    )

    // MARK: - Disgust

    static let disgust = Emotion(
        id: "disgust", name: "Disgust", color: .disgust,
        colorPalette: [
            [0, 104, 55], [0, 110, 57], [0, 116, 59], [0, 122, 61],
            [0, 128, 63], [0, 130, 65], [0, 136, 67], [0, 142, 69]
        ],
        gradientStops: [
            GradientStop(color: Color(red: 0/255,   green: 142/255, blue: 69/255).opacity(0.3), location: 0.00),
            GradientStop(color: Color(red: 0/255,   green: 122/255, blue: 61/255).opacity(0.8), location: 0.56),
            GradientStop(color: Color(red: 0/255,   green: 104/255, blue: 55/255),              location: 1.00),
        ],
        states: makeStates([
            ("dislike",    "Dislike",    "A preference against something",                          1, 0,  5,  0.00,  0.00),
            ("aversion",   "Aversion",   "An impulse to avoid something disgusting",                2, 1,  7, -0.25, -0.15),
            ("distaste",   "Distaste",   "Reaction to a bad taste, smell, thing or idea",           3, 1,  7,  0.25,  0.15),
            ("repugnance", "Repugnance", "Strong distaste for something, often a concept or idea",  4, 1,  9,  0.00,  0.00),
            ("revulsion",  "Revulsion",  "A mixture of disgust and loathing",                       5, 7, 10, -0.25, -0.30),
            ("abhorrence", "Abhorrence", "A mixture of intense disgust and hatred",                 6, 7, 10,  0.00,  0.00),
            ("loathing",   "Loathing",   "Intense disgust focused on a person",                     7, 8, 10,  0.00,  0.00),
        ])
    )

    // MARK: - Sadness

    static let sadness = Emotion(
        id: "sadness", name: "Sadness", color: .sadness,
        colorPalette: [
            [65, 74, 161], [54, 104, 178], [49, 124, 189], [44, 139, 200],
            [51, 158, 211], [85, 172, 217], [146, 198, 229], [174, 209, 234], [195, 218, 238]
        ],
        gradientStops: [
            GradientStop(color: Color(red: 200/255, green: 220/255, blue: 240/255), location: 0.00),
            GradientStop(color: Color(red: 30/255,  green: 152/255, blue: 211/255), location: 0.56),
            GradientStop(color: Color(red: 64/255,  green: 70/255,  blue: 164/255), location: 1.00),
        ],
        states: makeStates([
            ("disappointment", "Disappointment", "A feeling that expectations are not being met",                          1,  0,  5, -0.95,  0.00),
            ("resignation",    "Resignation",    "The belief that nothing can be done",                                    2,  0, 10,  1.20,  0.50),
            ("distraughtness", "Distraughtness", "Sadness that makes it hard to think clearly",                            3,  1,  8,  0.25,  0.25),
            ("discouragement", "Discouragement", "A response to repeated failures to accomplish something",                4,  1,  8, -1.20, -0.25),
            ("helplessness",   "Helplessness",   "The realization that one cannot make a situation better or easier",      5,  4, 10, -0.50, -0.50),
            ("misery",         "Misery",         "Strong suffering or unhappiness",                                        6,  5, 10,  0.00,  0.00),
            ("hopelessness",   "Hopelessness",   "The belief that nothing good will happen",                               7,  5, 10, -0.50, -0.50),
            ("grief",          "Grief",          "Sadness over a deep loss",                                               8,  6, 10,  0.30,  0.50),
            ("despair",        "Despair",        "The loss of hope that a bad situation will improve or change",           9,  6, 10, -0.10,  0.00),
            ("sorrow",         "Sorrow",         "A feeling of distress and sadness, often caused by a loss",            10,  6, 10,  0.70,  1.00),
            ("anguish",        "Anguish",        "Intense sadness or suffering",                                          11,  9, 10,  0.00,  0.50),
        ])
    )

    // MARK: - Enjoyment

    static let enjoyment = Emotion(
        id: "enjoyment", name: "Enjoyment", color: .enjoyment,
        colorPalette: [
            [248, 136, 29], [243, 143, 30], [243, 136, 33], [244, 149, 36],
            [244, 153, 40], [245, 156, 43], [245, 159, 46], [246, 162, 49],
            [247, 169, 56], [246, 166, 53], [247, 172, 59]
        ],
        // states.js picks different stops by browser; Safari (and iOS
        // WebKit) gets these. See the `if Safari` branch in setUpDefs.
        // The Chrome branch (rgba(255,221,98,0.7) + alpha 0.7) accumulates
        // far too darkly through SwiftUI's per-shape multiply with 13
        // overlapping enjoyment states, producing a near-crimson base.
        gradientStops: [
            GradientStop(color: Color(red: 241/255, green: 196/255, blue: 83/255).opacity(0.4), location: 0.0),
            GradientStop(color: Color(red: 248/255, green: 136/255, blue: 29/255),              location: 1.0),
        ],
        states: makeStates([
            ("sensoryPleasure", "Sensory Pleasure",  "Enjoyment derived through one of the five physical senses",                    1,  0,  5, -1.50,  0.00),
            ("rejoicing",       "Rejoicing",         "A warm, uplifting feeling from witnessing human goodness and compassion",      2,  1,  8, -2.30, -0.50),
            ("amusement",       "Amusement",         "Light, playful feelings of enjoyment and good humor",                          3,  1,  8, -1.00, -0.10),
            ("relief",          "Relief",            "When something unpleasant is avoided or comes to an end",                      4,  1, 10, -0.75, -0.50),
            ("compassionJoy",   "Compassion / Joy",  "Enjoyment of helping to relieve another person's suffering",                   5,  2,  6, -1.30,  0.20),
            ("schadenfreude",   "Schadenfreude",     "Enjoyment of the misfortunes of another person",                               6,  2,  8, -1.00, -0.50),
            ("fiero",           "Fiero",             "Enjoyment of meeting a difficult challenge",                                   7,  2, 10,  0.00, -0.50),
            ("naches",          "Naches",            "Joyful pride in the accomplishments of one's children or mentees",             8,  2, 10,  0.45, -0.40),
            ("pride",           "Pride",             "Deep pleasure from one's own or an associate's achievements",                  9,  3,  9, -0.45, -0.50),
            ("wonder",          "Wonder",            "An experience of something surprising, beautiful, amazing or hard to believe", 10, 4, 10,  0.40, -0.60),
            ("peace",           "Peace",             "An experience of ease and contentment",                                       11,  1, 10, -0.25, -0.25),
            ("excitement",      "Excitement",        "A powerful enthusiasm",                                                       12,  5, 10,  0.80, -0.50),
            ("ecstasy",         "Ecstasy",           "Rapturous delight; very great happiness, nearly overwhelming",                13,  8, 10,  0.00,  0.00),
        ])
    )

    // MARK: - Helper

    private static func makeStates(_ tuples: [(String, String, String, Int, Double, Double, Double, Double)]) -> [EmotionState] {
        tuples.map { t in
            EmotionState(id: t.0, name: t.1, description: t.2,
                         intensityRank: t.3, rangeMin: t.4, rangeMax: t.5,
                         peakOffsetX: t.6, peakOffsetY: t.7)
        }
    }
}
