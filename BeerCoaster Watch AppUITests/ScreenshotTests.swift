import XCTest

/// Walks through the app on a fresh simulator and attaches a picture of every screen.
/// Run by the Screenshots workflow, once per language and watch size.
final class ScreenshotTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testScreens() {
        // `-testLanguage` does not reach the Watch app, so the language is passed on explicitly.
        if let language = ProcessInfo.processInfo.environment["SCREENSHOT_LANGUAGE"] {
            app.launchArguments += ["-AppleLanguages", "(\(language))", "-AppleLocale", language]
        }
        app.launch()

        let accept = app.buttons["onboarding.accept"]
        capture("1-onboarding-top", after: 2)
        scroll(to: accept)
        capture("2-onboarding-bottom")
        accept.tap()

        let beer = app.buttons["drink.Beer"]
        XCTAssertTrue(beer.waitForExistence(timeout: 15))
        capture("3-picker", after: 1)
        beer.tap()

        XCTAssertTrue(app.buttons["home.undo"].waitForExistence(timeout: 5))
        capture("4-logged")

        let other = app.buttons["home.other"]
        XCTAssertTrue(other.waitForExistence(timeout: 15))
        capture("5-home", after: 1)
        other.tap()
        XCTAssertTrue(beer.waitForExistence(timeout: 10))
        app.buttons["drink.Soft drink"].tap()
        XCTAssertTrue(other.waitForExistence(timeout: 20))
        capture("6-home-longest-name", after: 1)

        app.buttons["home.estimate"].tap()
        let info = app.buttons["drinks.info"]
        capture("7-drinks-top", after: 2)
        scroll(to: info)
        info.tap()
        capture("8-estimate-info", after: 2)
        app.navigationBars.buttons.firstMatch.tap()

        let end = app.buttons["drinks.end"]
        scroll(to: end)
        capture("9-drinks-bottom")
        end.tap()
        capture("10-end-night", after: 2)
    }

    @MainActor
    private func scroll(to element: XCUIElement) {
        for _ in 0..<8 where !(element.exists && element.isHittable) {
            app.swipeUp(velocity: .slow)
        }
        XCTAssertTrue(element.exists)
    }

    @MainActor
    private func capture(_ name: String, after seconds: TimeInterval = 0.5) {
        Thread.sleep(forTimeInterval: seconds)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
