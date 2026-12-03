// swift-tools-version: 6.0
@preconcurrency import PackageDescription

let package = Package(
	name: "PackageName",
	dependencies: [
		.package(
			url: "https://github.com/SwiftyBeaver/SwiftyBeaver",
			from: "2.1.0"
		),
		.package(
			url: "https://github.com/pointfreeco/swift-snapshot-testing",
			from: "1.18.4"
		),
		.package(
			url: "https://github.com/TelemetryDeck/SwiftSDK",
			from: "2.14.0"
		)
	]
)
