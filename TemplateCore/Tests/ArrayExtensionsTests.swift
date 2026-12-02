//
//  ArrayExtensionsTests.swift
//  TemplateCore_Tests
//
//  Created by Martin Svoboda on 02.12.2026.
//  Copyright © 2026 Freedom Martin, s.r.o. All rights reserved.
//

import TemplateCore
import XCTest

final class ArrayExtensionsTests: XCTestCase {
	private struct Item: Equatable {
		let name: String
		let rank: Int?
	}

	private let items = [
		Item(name: "b", rank: 2),
		Item(name: "none", rank: nil),
		Item(name: "a", rank: 1)
	]

	func testSortedByOptionalPutsNilsLastByDefault() {
		XCTAssertEqual(items.sortedByOptional(\.rank).map(\.name), ["a", "b", "none"])
	}

	func testSortedByOptionalPutsNilsFirstWhenAsked() {
		XCTAssertEqual(items.sortedByOptional(\.rank, nilsFirst: true).map(\.name), ["none", "a", "b"])
	}

	func testSortedByDescending() {
		XCTAssertEqual(items.sortedBy(\.name, descending: true).map(\.name), ["none", "b", "a"])
	}

	func testMinAndMaxBy() {
		XCTAssertEqual(items.minBy(\.name)?.name, "a")
		XCTAssertEqual(items.maxBy(\.name)?.name, "none")
	}
}
