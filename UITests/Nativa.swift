import XCTest
final class Nativa: XCTestCase {
  let app = XCUIApplication()
  func foto(_ n: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a) }
  func testNativa() {
    continueAfterFailure = false
    app.launch()
    app.buttons["Galleria"].tap()
    let v = app.images.matching(NSPredicate(format: "identifier CONTAINS 'PXGGridLayout' OR label BEGINSWITH[c] 'video,'")).firstMatch
    if !v.waitForExistence(timeout: 120) { foto("vuota"); print(app.debugDescription); return XCTFail("galleria vuota") }
    sleep(3); foto("1-galleria")
    let t = Date(); v.tap()
    func dopo() -> String { String(format: "%.1f", Date().timeIntervalSince(t)) }
    let stato = app.staticTexts["stato"], serie = app.buttons["Serie fatta"]
    let fine = Date().addingTimeInterval(120)
    while !(serie.exists && serie.isHittable) && Date() < fine { usleep(100_000) }
    XCTAssertTrue(serie.isHittable, "app ancora coperta")
    serie.tap()
    XCTAssertTrue(app.staticTexts["SERIE 1"].waitForExistence(timeout: 10))
    print("TEMPO nativa: di nuovo usabile dopo \(dopo()) s, intanto stato=\(stato.label)")
    foto("2-continuo")
    let pronto = NSPredicate(format: "label BEGINSWITH 'PRONTO' OR label BEGINSWITH 'ERRORE'")
    let attesa = XCTWaiter.wait(for: [expectation(for: pronto, evaluatedWith: stato)], timeout: 300)
    print("TEMPO nativa: dopo \(dopo()) s \(stato.label)")
    foto("3-fine")
    XCTAssertEqual(attesa, .completed); XCTAssertTrue(stato.label.hasPrefix("PRONTO"), stato.label)
  }
}
