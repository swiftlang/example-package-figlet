//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift open source project
//
// Copyright (c) 2023 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
//===--------------------------------------------------------------------

import Testing

@testable import Figlet

@Test func rendersText() {
    let expected = [
        "  _   _   _ ",
        " | | | | (_)",
        " | |_| | | |",
        " |  _  | | |",
        " |_| |_| |_|",
        "            ",
    ]
    #expect(Figlet.render("Hi") == expected.joined(separator: "\n"))
}

@Test func rendersGermanCharacters() {
    // Raw strings, #"..."#, keep the backslashes as they appear in the output.
    let expected = [
        #"  _   _ "#,
        #" (_)_(_)"#,
        #"   /_\  "#,
        #"  / _ \ "#,
        #" /_/ \_\"#,
        #"        "#,
    ]
    #expect(Figlet.render("Ä") == expected.joined(separator: "\n"))
}

@Test func parsesUnixAndWindowsLineEndings() throws {
    // Rebuild the standard font with each kind of line ending, no matter what it was checked out with.
    let lines = String(decoding: PackageResources.standard_flf, as: UTF8.self)
        .split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
    let unixFont = try Font(lines.joined(separator: "\n"))
    let windowsFont = try Font(lines.joined(separator: "\r\n"))
    #expect(windowsFont.glyphs == unixFont.glyphs)
}

// A header starts with the signature `flf2a` and the hard blank, `$`, followed by the glyph
// height, baseline, maximum width, layout, and number of comment lines.
@Test(arguments: [
    "",  // An empty file.
    "not a font",  // No `flf2a` signature.
    "flf2a$ two 1 2 0 0",  // The height isn't a number.
    "flf2a$ 2 1 2 0 -1",  // The number of comment lines is negative.
])
func rejectsInvalidHeaders(content: String) {
    #expect(throws: Font.ParseError.invalidHeader) {
        try Font(content)
    }
}

@Test(arguments: [
    "flf2a$ 2 1 2 0 1",  // The header promises a comment line, but the file ends.
    "flf2a$ 2 1 2 0 0\na@",  // Glyphs are two lines high, but the file ends after one.
])
func rejectsTruncatedFiles(content: String) {
    #expect(throws: Font.ParseError.unexpectedEndOfFile) {
        try Font(content)
    }
}
