import Foundation
import TelegramUIPreferences
import TelegramPresentationData
import TelegramCore

// Keep separate arrays because the picker chooses the list according to the
// active base theme. The catalogue is intentionally identical in every mode,
// so a user can keep the same Zovgram identity when switching day/night.
var dayClassicColorPresets: [PresentationThemeAccentColor] = ZovgramThemePalette.accents
var dayColorPresets: [PresentationThemeAccentColor] = ZovgramThemePalette.accents
var nightColorPresets: [PresentationThemeAccentColor] = ZovgramThemePalette.accents
var nightAccentColorPresets: [PresentationThemeAccentColor] = ZovgramThemePalette.accents
