/// Copyright (c) 2024 Kodeco Inc.
///
/// Permission is hereby granted, free of charge, to any person obtaining a copy
/// of this software and associated documentation files (the "Software"), to deal
/// in the Software without restriction, including without limitation the rights
/// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
/// copies of the Software, and to permit persons to whom the Software is
/// furnished to do so, subject to the following conditions:
///
/// The above copyright notice and this permission notice shall be included in
/// all copies or substantial portions of the Software.
///
/// Notwithstanding the foregoing, you may not use, copy, modify, merge, publish,
/// distribute, sublicense, create a derivative work, and/or sell copies of the
/// Software in any work that is designed, intended, or marketed for pedagogical or
/// instructional purposes related to programming, coding, application development,
/// or information technology.  Permission for such use, copying, modification,
/// merger, publication, distribution, sublicensing, creation of derivative works,
/// or sale is expressly withheld.
///
/// This project and source code may use libraries or frameworks that are
/// released under various Open-Source licenses. Use of those libraries and
/// frameworks are governed by their own individual licenses.
///
/// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
/// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
/// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
/// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
/// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
/// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
/// THE SOFTWARE.

import AppIntents
import Foundation

/// Represents a curated collection of related conference sessions that App Intents can act upon.
struct SessionCollectionEntity: AppEntity, IndexedEntity, Sendable {
  static var typeDisplayRepresentation: TypeDisplayRepresentation {
    TypeDisplayRepresentation(
      name: LocalizedStringResource("Session Collection", table: "AppIntents"),
      numericFormat: LocalizedStringResource("\(placeholder: .int) collections", table: "AppIntents")
    )
  }

  static var defaultQuery = SessionCollectionEntityQuery()

  var id: SessionCollection.ID

  @Property(title: "Collection Name")
  var name: String

  @Property(title: "Session Count")
  var sessionCount: Int

  @Property(title: "Highlighted Sessions")
  var highlightedSessionTitles: [String]

  @Property(title: "Symbol Name")
  var symbolName: String

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(
      title: "\(name)",
      subtitle: sessionCount == 1 ? "1 session" : "\(sessionCount) sessions",
      image: DisplayRepresentation.Image(systemName: symbolName)
    )
  }

  init(collection: SessionCollection, sessions: [Session]) {
    self.id = collection.id
    self.name = collection.displayName
    self.sessionCount = sessions.count
    self.symbolName = collection.symbolName
    self.highlightedSessionTitles = Array(sessions.prefix(3).map(\.name))
  }

  /// - Returns: A human friendly summary highlighting the collection contents, optionally filtered by a voice supplied topic.
  func spokenSummary(focusKeyword: String? = nil) -> LocalizedStringResource {
    guard
      let keyword = focusKeyword?.trimmingCharacters(in: .whitespacesAndNewlines),
      !keyword.isEmpty
    else {
      return defaultSummary()
    }

    let matches = highlightedSessionTitles.filter { $0.localizedCaseInsensitiveContains(keyword) }
    guard !matches.isEmpty else {
      return LocalizedStringResource(
        "I could not find highlighted sessions referencing \(keyword) inside \(name). There are still \(sessionCount) sessions available."
      )
    }

    let highlightText = formattedList(from: matches)
    let remainingCount = max(0, sessionCount - matches.count)
    if remainingCount == 0 {
      return LocalizedStringResource("The \(name) collection features \(highlightText) covering \(keyword).")
    }

    let remainingPhrase = remainingCount == 1 ? "1 additional session" : "\(remainingCount) additional sessions"
    return LocalizedStringResource(
      "The \(name) collection highlights \(highlightText) covering \(keyword), plus \(remainingPhrase)."
    )
  }

  private func defaultSummary() -> LocalizedStringResource {
    guard !highlightedSessionTitles.isEmpty else {
      return LocalizedStringResource("The \(name) collection currently has \(sessionCount) sessions ready to watch.")
    }

    let highlightText = formattedList(from: highlightedSessionTitles)
    let remainingCount = max(0, sessionCount - highlightedSessionTitles.count)

    if remainingCount == 0 {
      return LocalizedStringResource("The \(name) collection features \(highlightText).")
    }

    let remainingPhrase = remainingCount == 1 ? "1 more session" : "\(remainingCount) more sessions"
    return LocalizedStringResource("The \(name) collection highlights \(highlightText) plus \(remainingPhrase).")
  }

  private func formattedList(from values: [String]) -> String {
    let formatter = ListFormatter()
    formatter.locale = Locale.current
    return formatter.string(from: values) ?? values.joined(separator: ", ")
  }
}

