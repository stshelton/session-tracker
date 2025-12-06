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

import SwiftUI

/// Rich Siri presentation for summarizing a curated session collection.
struct SessionCollectionSiriSummaryView: View {
  let collection: SessionCollectionEntity
  let sessions: [Session]
  let focusKeyword: String?

  private var sanitizedKeyword: String? {
    guard let keyword = focusKeyword?.trimmingCharacters(in: .whitespacesAndNewlines), !keyword.isEmpty else {
      return nil
    }
    return keyword
  }

  private var keywordMatches: [Session] {
    guard let keyword = sanitizedKeyword else { return [] }
    return sessions.filter { session in
      session.name.localizedCaseInsensitiveContains(keyword) ||
      session.sessionDescription.localizedCaseInsensitiveContains(keyword)
    }
  }

  private var prioritizedSessions: [Session] {
    let matches = keywordMatches
    if !matches.isEmpty {
      return Array(matches.prefix(3))
    }

    return Array(sessions.prefix(3))
  }

  private var highlightsTitle: String {
    guard let keyword = sanitizedKeyword else {
      return "Highlights"
    }

    return keywordMatches.isEmpty
      ? "Highlights"
      : "Highlights mentioning \"\(keyword)\""
  }

  private var subtitle: String {
    collection.sessionCount == 1 ? "1 session" : "\(collection.sessionCount) sessions"
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack(spacing: 12) {
        Image(systemName: collection.symbolName)
          .resizable()
          .scaledToFit()
          .frame(width: 36, height: 36)
          .foregroundStyle(.tint)

        VStack(alignment: .leading, spacing: 4) {
          Text(collection.name)
            .font(.title2)
            .bold()
          Text(subtitle)
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        Spacer()
      }

      if let keyword = sanitizedKeyword {
        Label {
          Text("Focus: \"\(keyword)\"")
        } icon: {
          Image(systemName: keywordMatches.isEmpty ? "text.magnifyingglass" : "waveform")
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
      }

      if prioritizedSessions.isEmpty {
        Text("No sessions are currently curated in this collection.")
          .font(.callout)
          .foregroundStyle(.secondary)
      } else {
        VStack(alignment: .leading, spacing: 12) {
          Text(highlightsTitle)
            .font(.headline)

          ForEach(prioritizedSessions) { session in
            VStack(alignment: .leading, spacing: 4) {
              Text(session.name)
                .font(.subheadline)
                .bold()
              Text(session.sessionDescription)
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
          }
        }
      }
    }
    .padding()
  }
}

