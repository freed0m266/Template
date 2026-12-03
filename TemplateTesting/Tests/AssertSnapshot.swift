import SnapshotTesting
import SwiftUI
import TemplateUI
import XCTest

/// The simulators every reference is recorded and verified on, keyed by model identifier, with the name their
/// references carry. A reference holds the device's screen, safe area and iOS runtime, so a run anywhere else
/// fails instead of comparing against references it can never match. `scripts/snapshots.sh` holds the same
/// pair, and `CLAUDE.md` states the rule — change all three together.
private let canonicalDevices = [
	"iPhone19,3": "iPhone-18-Pro-Max",
	"iPhone14,4": "iPhone-13-mini"
]
private let canonicalRuntime = "27.2"
/// The one device a view of a fixed size, or a finished picture, is taken on: its size is its own, so a second
/// device would only repeat the same image.
private let fixedSizeDevice = "iPhone-18-Pro-Max"
/// Every view is recorded in both: the app follows the system's appearance.
private let appearances: [UIUserInterfaceStyle] = [.light, .dark]
/// The tallest window `drawHierarchy` draws, in pixels of the device's scale. A taller one comes out as a single
/// black image.
private let maxWindowPixels: CGFloat = 8192

/// What a snapshot is the size of.
public enum SnapshotLayout {
	/// The full screen of the simulator the test runs on, with its own safe area — one reference per device and
	/// appearance.
	case screen
	/// A view that is the same size on every phone — a component, a toast. It is taken on the iPhone 18 Pro Max
	/// alone; on the mini the assertion is skipped and no reference is written.
	case fixed(width: CGFloat, height: CGFloat)
}

/// Checks a SwiftUI view against its image references, one per appearance — light and dark, since the app follows
/// the system's appearance — named after the device and the appearance (`testEmpty.iPhone-13-mini-dark.png`).
///
/// The view is drawn into the host app's key window (`drawHierarchyInKeyWindow: true`), which only exists
/// because the test bundle is hosted in the app (see `SettingsDictionary.snapshotTestHost`). Liquid Glass
/// controls are `UIVisualEffectView`s that sample the backdrop behind them: rendered offscreen there is no
/// backdrop and they come out blank. A `.screen` snapshot fills the whole screen of the simulator the test runs
/// on, so every reference shows exactly what that device shows.
///
/// The appearance comes from this helper alone. A `.preferredColorScheme` in the view would reach the app's window
/// and leak into the next test, so a snapshot passes none (`inPreview()` sets none by default).
///
/// Animations go off for the whole tree: a snapshot is one frame with no run loop, so a component that animates
/// itself into place would record its starting frame — an empty ring, a `0 %` label — however the test is named.
/// Dates and numbers render in the locale the test scheme sets (`en_US`), never one pinned here.
///
/// - Parameters:
///    - layout: The full screen of the device (the default), or a fixed size taken on the iPhone 18 Pro Max only.
///    - longContentSnapshotHeight: Adds a `-long` reference this tall, at the device's width, for a screen whose
///                                 content runs past it. At most 2730 pt on a 3x device. Only for `.screen`.
///    - drawsPresentations: Draws the whole key window, so an alert or a sheet the view presents is in the
///                          reference — the view's own hierarchy, which is all a snapshot draws otherwise, leaves it
///                          out. Only for `.screen`, without a long reference.
///    - record: Left `nil`, the run's `SNAPSHOT_TESTING_RECORD` decides (`scripts/snapshots.sh --record` sets
///              it), and without it only missing references are recorded. Any value here overrides the run's.
///    - precision: Share of pixels that have to match. Leave at `1` unless the view contains something with
///                 no settled frame at all — an indeterminate `ProgressView` keeps spinning through
///                 `animationsEnabled(false)`, because it is a `UIActivityIndicatorView` animating itself
///                 rather than a SwiftUI animation. Lower it at such a call site, and say there why.
///    - perceptualPrecision: How close each pixel has to be. Lower it only at a call site, and say there why.
@MainActor
public func AssertSnapshot<Content: SwiftUI.View>(
	_ content: Content,
	layout: SnapshotLayout = .screen,
	longContentSnapshotHeight: CGFloat? = nil,
	drawsPresentations: Bool = false,
	record: SnapshotTestingConfiguration.Record? = nil,
	precision: Float = 1,
	perceptualPrecision: Float = 0.93,
	file: StaticString = #filePath,
	function: String = #function,
	line: UInt = #line
) {
	guard let device = canonicalDevice(file: file, line: line) else { return }

	assertView(
		content.animationsEnabled(false),
		device: device,
		layout: layout,
		longContentSnapshotHeight: longContentSnapshotHeight,
		drawsPresentations: drawsPresentations,
		record: record,
		precision: precision,
		perceptualPrecision: perceptualPrecision,
		file: file,
		function: function,
		line: line
	)
}

/// Checks a finished picture against its reference — one the app renders offscreen and hands out as a bitmap,
/// such as a shared image — at the picture's own pixel size rather than on a device. Like a fixed-size view, it
/// is taken on the iPhone 18 Pro Max alone, and in one reference: its appearance was decided when it was drawn.
///
/// Whatever has to be pinned for the render to repeat is the caller's to set on the view before rendering it:
/// by the time it is an image there is no environment left to set.
@MainActor
public func AssertSnapshot(
	_ image: UIImage,
	record: SnapshotTestingConfiguration.Record? = nil,
	precision: Float = 1,
	perceptualPrecision: Float = 0.93,
	file: StaticString = #filePath,
	function: String = #function,
	line: UInt = #line
) {
	guard let device = canonicalDevice(file: file, line: line), device == fixedSizeDevice else { return }

	assertSnapshots(
		of: image,
		as: [device: .image(precision: precision, perceptualPrecision: perceptualPrecision)],
		record: record,
		file: file,
		testName: function,
		line: line
	)
}

// MARK: - Helpers

@MainActor
private func assertView<View: SwiftUI.View>(
	_ view: View,
	device: String,
	layout: SnapshotLayout,
	longContentSnapshotHeight: CGFloat?,
	drawsPresentations: Bool,
	record: SnapshotTestingConfiguration.Record?,
	precision: Float,
	perceptualPrecision: Float,
	file: StaticString,
	function: String,
	line: UInt
) {
	if drawsPresentations {
		guard case .screen = layout, longContentSnapshotHeight == nil else {
			XCTFail(
				"A snapshot with its presentations draws the whole screen: .screen, no long reference",
				file: file,
				line: line
			)
			return
		}
		assertWithPresentations(
			view,
			device: device,
			record: record,
			precision: precision,
			perceptualPrecision: perceptualPrecision,
			file: file,
			function: function,
			line: line
		)
		return
	}

	var strategies: [String: Snapshotting<View, UIImage>] = [:]

	switch layout {
	case .screen:
		guard let screen = currentScreen(file: file, line: line) else { return }

		if let longContentSnapshotHeight {
			let maxHeight = (maxWindowPixels / screen.scale).rounded(.down)
			guard longContentSnapshotHeight <= maxHeight else {
				XCTFail("A long snapshot can be at most \(maxHeight) pt tall on this device", file: file, line: line)
				return
			}
		}

		for appearance in appearances {
			let name = "\(device)-\(appearance.referenceName)"
			strategies[name] = screenStrategy(
				size: screen.bounds.size,
				scale: screen.scale,
				appearance: appearance,
				precision: precision,
				perceptualPrecision: perceptualPrecision
			)

			if let longContentSnapshotHeight {
				strategies["\(name)-long"] = screenStrategy(
					size: CGSize(width: screen.bounds.width, height: longContentSnapshotHeight),
					scale: screen.scale,
					appearance: appearance,
					precision: precision,
					perceptualPrecision: perceptualPrecision
				)
			}
		}
	case let .fixed(width, height):
		guard longContentSnapshotHeight == nil else {
			XCTFail("A long snapshot extends a screen; a fixed size is already as tall as it is", file: file, line: line)
			return
		}
		guard device == fixedSizeDevice else { return }

		for appearance in appearances {
			strategies["\(device)-\(appearance.referenceName)"] = .image(
				drawHierarchyInKeyWindow: true,
				precision: precision,
				perceptualPrecision: perceptualPrecision,
				layout: .fixed(width: width, height: height),
				traits: imageTraits(appearance)
			)
		}
	}

	assertSnapshots(
		of: view,
		as: strategies,
		record: record,
		file: file,
		testName: function,
		line: line
	)
}

/// The view drawn with whatever it presents, in one reference per appearance — see `drawWithPresentations`.
@MainActor
private func assertWithPresentations<View: SwiftUI.View>(
	_ view: View,
	device: String,
	record: SnapshotTestingConfiguration.Record?,
	precision: Float,
	perceptualPrecision: Float,
	file: StaticString,
	function: String,
	line: UInt
) {
	guard let screen = currentScreen(file: file, line: line),
		let images = drawWithPresentations(view, screen: screen, file: file, line: line)
	else { return }

	var strategies: [String: Snapshotting<View, UIImage>] = [:]
	for appearance in appearances {
		strategies["\(device)-\(appearance.referenceName)"] = drawnImageStrategy(
			images[appearance],
			precision: precision,
			perceptualPrecision: perceptualPrecision
		)
	}

	assertSnapshots(
		of: view,
		as: strategies,
		record: record,
		file: file,
		testName: function,
		line: line
	)
}

/// The name the references of this run carry, or `nil` after failing the test on any other simulator.
@MainActor
private func canonicalDevice(file: StaticString, line: UInt) -> String? {
	let model = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? "a real device"
	let runtime = UIDevice.current.systemVersion
	guard let device = canonicalDevices[model], runtime == canonicalRuntime else {
		XCTFail(
			"Snapshots run only on the iPhone 18 Pro Max and iPhone 13 mini simulators with iOS \(canonicalRuntime), " +
			"not on \(model) with iOS \(runtime) — run scripts/snapshots.sh",
			file: file,
			line: line
		)
		return nil
	}

	return device
}

/// The screen of the simulator the test runs on, reached through the host app's scene: `UIScreen.main` is
/// deprecated.
@MainActor
private func currentScreen(file: StaticString, line: UInt) -> UIScreen? {
	let screen = UIApplication.shared.connectedScenes
		.compactMap { $0 as? UIWindowScene }
		.first?
		.screen
	if screen == nil {
		XCTFail("A screen snapshot needs the host app's window scene, and there is none", file: file, line: line)
	}
	return screen
}

/// How long a presentation gets to come up before the snapshot fails without it.
private let presentationTimeout: TimeInterval = 3
/// How long the window gets to settle after a presentation came up or its appearance changed.
private let presentationSettleTime: TimeInterval = 0.5

/// The whole key window with the view as its root, and with whatever the view presents over it once that is up —
/// once per appearance: a system alert lives in the window, not in the view, so a strategy that draws the view never
/// draws it.
///
/// One presentation for every appearance, which the window's own style switches under it: the alert takes its
/// appearance from the window, not from the controller that presents it, and dismissing it writes back to the
/// binding that showed it — a second presentation of the same view would find it already closed. Whatever the
/// presentation focused is unfocused first, so no caret blinks into the image and no keyboard moves the alert.
///
/// The window is set to the screen's size first: SnapshotTesting resizes the key window to every view it draws there
/// and never puts it back, so after a `.fixed` snapshot it is still that small.
@MainActor
private func drawWithPresentations<View: SwiftUI.View>(
	_ view: View,
	screen: UIScreen,
	file: StaticString,
	line: UInt
) -> [UIUserInterfaceStyle: UIImage]? {
	guard let window = UIApplication.shared.connectedScenes
		.compactMap({ ($0 as? UIWindowScene)?.keyWindow })
		.first
	else {
		XCTFail("A snapshot with its presentations needs the host app's key window", file: file, line: line)
		return nil
	}

	let controller = UIHostingController(rootView: view)
	let previous = window.rootViewController
	let previousStyle = window.overrideUserInterfaceStyle
	let previousFrame = window.frame
	window.frame = screen.bounds
	window.overrideUserInterfaceStyle = appearances[0]
	window.rootViewController = controller
	defer {
		controller.dismiss(animated: false)
		window.rootViewController = previous
		window.overrideUserInterfaceStyle = previousStyle
		window.frame = previousFrame
	}

	let deadline = Date(timeIntervalSinceNow: presentationTimeout)
	while controller.presentedViewController == nil, Date() < deadline {
		RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
	}
	guard controller.presentedViewController != nil else {
		XCTFail("The view presented nothing within \(presentationTimeout) s", file: file, line: line)
		return nil
	}
	window.endEditing(true)

	var images: [UIUserInterfaceStyle: UIImage] = [:]
	for appearance in appearances {
		window.overrideUserInterfaceStyle = appearance
		RunLoop.main.run(until: Date(timeIntervalSinceNow: presentationSettleTime))
		let traits = imageTraits(appearance).modifyingTraits { $0.displayScale = screen.scale }
		let format = UIGraphicsImageRendererFormat(for: traits)
		images[appearance] = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
			window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
		}
	}
	return images
}

/// A reference for an image `drawWithPresentations` has already drawn; the view it is handed is not drawn again.
private func drawnImageStrategy<View: SwiftUI.View>(
	_ image: UIImage?,
	precision: Float,
	perceptualPrecision: Float
) -> Snapshotting<View, UIImage> {
	Snapshotting<UIImage, UIImage>.image(precision: precision, perceptualPrecision: perceptualPrecision)
		.pullback { _ in image ?? UIImage() }
}

/// The appearance and colour space an image is drawn with. An sRGB gamut keeps the image at 8 bits per channel:
/// a P3 one gives 16-bit images, twice the size on disk, whose noise fails the comparison between two runs of an
/// unchanged view.
private func imageTraits(_ appearance: UIUserInterfaceStyle) -> UITraitCollection {
	UITraitCollection(traitsFrom: [.init(userInterfaceStyle: appearance), .init(displayGamut: .SRGB)])
}

private func screenStrategy<View: SwiftUI.View>(
	size: CGSize,
	scale: CGFloat,
	appearance: UIUserInterfaceStyle,
	precision: Float,
	perceptualPrecision: Float
) -> Snapshotting<View, UIImage> {
	// The key window brings the device's own safe area; the config's one only has to be non-zero, or
	// snapshot-testing moves the view off screen to keep the safe area away from it.
	let config = ViewImageConfig(
		safeArea: .init(top: 1, left: 0, bottom: 0, right: 0),
		size: size,
		traits: .init(displayScale: scale)
	)

	return .image(
		drawHierarchyInKeyWindow: true,
		precision: precision,
		perceptualPrecision: perceptualPrecision,
		layout: .device(config: config),
		traits: imageTraits(appearance)
	)
}

private extension UIUserInterfaceStyle {
	/// The appearance's part of a reference's name: `-light` or `-dark`.
	var referenceName: String {
		self == .dark ? "dark" : "light"
	}
}
