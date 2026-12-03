//
//  SettingsLinks.swift
//  SettingsHub
//
//  Created by Martin Svoboda on 03.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import Foundation

/// Every address the Settings screen sends the user to, in one place.
///
/// **The privacy policy and the support address are placeholders at example.com** until the app has its own: the
/// privacy policy is the same page App Store Connect gets from `fastlane/metadata/en-US/privacy_url.txt`. A forgotten
/// one opens the reserved example domain, so it shows itself rather than sending a user to some other product.
enum SettingsLinks {
	static let privacyPolicy = URL(string: "https://example.com/privacy")
	/// Apple's standard EULA, the terms every App Store app is licensed under unless it ships its own.
	static let termsOfUse = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")
	static let supportAddress = "support@example.com"

	/// A new mail to support. `details` go below room for the user's own text, so a reply does not have to ask for
	/// them.
	static func supportEmail(subject: String, details: [String]) -> URL? {
		let body = "\n\n\n—\n" + details.joined(separator: "\n")
		var components = URLComponents()
		components.scheme = "mailto"
		components.path = supportAddress
		components.percentEncodedQuery = [("subject", subject), ("body", body)]
			.map { "\($0)=\(encoded($1))" }
			.joined(separator: "&")
		return components.url
	}

	// MARK: - Private API

	/// The unreserved characters of RFC 3986, ASCII only. A query item would leave `&`, `=` and `+` as they are: the
	/// first two split the body, and a mail app reads the third as a plus, not a space.
	private static let unreserved = CharacterSet(
		charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
	)

	private static func encoded(_ value: String) -> String {
		value.addingPercentEncoding(withAllowedCharacters: unreserved) ?? value
	}
}
