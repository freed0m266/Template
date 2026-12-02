//
//  AnimationsEnabled.swift
//  TemplateUI
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import SwiftUI

public extension EnvironmentValues {
	/// Whether a component that animates itself into place should do so.
	///
	/// A snapshot renders one frame with no run loop: a ring filling in a `UIView` animation never advances
	/// and a label counting up in a `.task` never starts, so both record their starting frame instead of
	/// their value. The switch lives in the environment because that is the only thing that reaches such a
	/// component — a screen view's `init` takes the view model and nothing else, so it cannot thread a flag
	/// down to a ring three levels below it. `AssertSnapshot` turns it off for the whole tree.
	@Entry var animationsEnabled: Bool = true
}

public extension View {
	/// `nonisolated` to match SwiftUI's own `environment(_:_:)`: `AssertSnapshot` is a plain global function
	/// and has to be able to wrap a view before handing it to the snapshot strategies.
	nonisolated func animationsEnabled(_ enabled: Bool) -> some View {
		environment(\.animationsEnabled, enabled)
	}
}
