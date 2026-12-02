//
//  IconSnapshots.swift
//  TemplateUI_Tests
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI
import TemplateTesting
import TemplateUI
import XCTest

@MainActor
final class IconSnapshots: XCTestCase {
	func testIcons() {
		let view = HStack(spacing: 24) {
			Icon.checkmarkCircleFill.size(24)
			Icon.circle.size(24)
			Icon.xmarkCircleFill.size(24)
		}
		AssertSnapshot(view, layout: .fixed(width: 160, height: 64))
	}
}
