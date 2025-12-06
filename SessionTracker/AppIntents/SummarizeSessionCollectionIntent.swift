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

/// Provides a conversational summary of a curated group of sessions, including highlights and totals.
struct SummarizeSessionCollectionIntent: AppIntent {
  static var title: LocalizedStringResource = "Summarize Session Collection"
  static var description = IntentDescription(
    "Provides a conversational summary of a curated group of sessions, including highlights and totals.",
    categoryName: "Discover",
    searchKeywords: ["sessions", "summary", "collection"]
  )

  static var parameterSummary: some ParameterSummary {
    Summary("Summarize \(\.$collection)")
  }

  @Parameter(
    title: "Collection",
    description: "The curated collection to summarize."
  )
  var collection: SessionCollectionEntity

  @Parameter(
    title: "Focus Topic",
    description: "Speak a topic to hear highlights that mention it."
  )
  var focusKeyword: String?

  @Dependency private var sessionManager: SessionDataManager

  func perform() async throws -> some IntentResult & ReturnsValue<SessionCollectionEntity> & ProvidesDialog & ShowsSnippetView {
    guard let resolvedCollection = sessionManager.collection(with: collection.id) else {
      throw SessionIntentError.collectionNotFound
    }

    let resolvedSessions = sessionManager.sessions(in: resolvedCollection)
    let resolvedEntity = SessionCollectionEntity(collection: resolvedCollection, sessions: resolvedSessions)

    let sanitizedKeyword = focusKeyword?.trimmingCharacters(in: .whitespacesAndNewlines)
    let keywordMatches = keywordMatches(in: resolvedSessions, keyword: sanitizedKeyword)

    let detailSummary = resolvedEntity.spokenSummary(focusKeyword: sanitizedKeyword)
    let supportingMessage: LocalizedStringResource

    if let keyword = sanitizedKeyword, !keyword.isEmpty {
      supportingMessage = keywordMatches.isEmpty
        ? LocalizedStringResource("I could not find sessions mentioning \(keyword), so here is the standard overview for \(resolvedEntity.name).")
        : LocalizedStringResource("Here are highlights from \(resolvedEntity.name) that mention \(keyword).")
    } else if resolvedSessions.isEmpty {
      supportingMessage = "There are no individual sessions to highlight right now."
    } else {
      supportingMessage = "Here are the key sessions featured in \(resolvedEntity.name)."
    }

    let highlightView = SessionCollectionSiriSummaryView(
      collection: resolvedEntity,
      sessions: resolvedSessions,
      focusKeyword: sanitizedKeyword
    )

    let dialog = IntentDialog(full: detailSummary, supporting: supportingMessage)

    return .result(value: resolvedEntity, dialog: dialog, view: highlightView)
  }

  private func keywordMatches(in sessions: [Session], keyword: String?) -> [Session] {
    guard
      let keyword,
      !keyword.isEmpty
    else {
      return []
    }

    return sessions.filter { session in
      session.name.localizedCaseInsensitiveContains(keyword) ||
      session.sessionDescription.localizedCaseInsensitiveContains(keyword)
    }
  }
}

