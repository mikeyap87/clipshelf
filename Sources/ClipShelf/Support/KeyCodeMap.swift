import Carbon
import Foundation

enum KeyCodeMap {
    static func character(for keyCode: CGKeyCode, shifted: Bool) -> String? {
        let normal: [CGKeyCode: String] = [
            CGKeyCode(kVK_ANSI_A): "a", CGKeyCode(kVK_ANSI_B): "b",
            CGKeyCode(kVK_ANSI_C): "c", CGKeyCode(kVK_ANSI_D): "d",
            CGKeyCode(kVK_ANSI_E): "e", CGKeyCode(kVK_ANSI_F): "f",
            CGKeyCode(kVK_ANSI_G): "g", CGKeyCode(kVK_ANSI_H): "h",
            CGKeyCode(kVK_ANSI_I): "i", CGKeyCode(kVK_ANSI_J): "j",
            CGKeyCode(kVK_ANSI_K): "k", CGKeyCode(kVK_ANSI_L): "l",
            CGKeyCode(kVK_ANSI_M): "m", CGKeyCode(kVK_ANSI_N): "n",
            CGKeyCode(kVK_ANSI_O): "o", CGKeyCode(kVK_ANSI_P): "p",
            CGKeyCode(kVK_ANSI_Q): "q", CGKeyCode(kVK_ANSI_R): "r",
            CGKeyCode(kVK_ANSI_S): "s", CGKeyCode(kVK_ANSI_T): "t",
            CGKeyCode(kVK_ANSI_U): "u", CGKeyCode(kVK_ANSI_V): "v",
            CGKeyCode(kVK_ANSI_W): "w", CGKeyCode(kVK_ANSI_X): "x",
            CGKeyCode(kVK_ANSI_Y): "y", CGKeyCode(kVK_ANSI_Z): "z",
            CGKeyCode(kVK_ANSI_0): "0", CGKeyCode(kVK_ANSI_1): "1",
            CGKeyCode(kVK_ANSI_2): "2", CGKeyCode(kVK_ANSI_3): "3",
            CGKeyCode(kVK_ANSI_4): "4", CGKeyCode(kVK_ANSI_5): "5",
            CGKeyCode(kVK_ANSI_6): "6", CGKeyCode(kVK_ANSI_7): "7",
            CGKeyCode(kVK_ANSI_8): "8", CGKeyCode(kVK_ANSI_9): "9",
            CGKeyCode(kVK_ANSI_Semicolon): ";",
            CGKeyCode(kVK_ANSI_Quote): "'",
            CGKeyCode(kVK_ANSI_Comma): ",",
            CGKeyCode(kVK_ANSI_Period): ".",
            CGKeyCode(kVK_ANSI_Slash): "/",
            CGKeyCode(kVK_ANSI_Backslash): "\\",
            CGKeyCode(kVK_ANSI_Minus): "-",
            CGKeyCode(kVK_ANSI_Equal): "=",
            CGKeyCode(kVK_ANSI_LeftBracket): "[",
            CGKeyCode(kVK_ANSI_RightBracket): "]",
            CGKeyCode(kVK_ANSI_Grave): "`"
        ]
        let shiftedMap: [String: String] = [
            "1": "!", "2": "@", "3": "#", "4": "$", "5": "%",
            "6": "^", "7": "&", "8": "*", "9": "(", "0": ")",
            ";": ":", "'": "\"", ",": "<", ".": ">", "/": "?",
            "\\": "|", "-": "_", "=": "+", "[": "{", "]": "}", "`": "~"
        ]

        guard let value = normal[keyCode] else {
            return nil
        }
        if shifted {
            return shiftedMap[value] ?? value.uppercased()
        }
        return value
    }
}
