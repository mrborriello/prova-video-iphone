import XCTest
final class Doppio: XCTestCase {
  let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
  func foto(_ n: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a) }
  func primo(_ q: [XCUIElement], _ s: TimeInterval) -> XCUIElement? {
    let fine = Date().addingTimeInterval(s)
    while Date() < fine { for e in q where e.exists && e.isHittable { return e }; usleep(200_000) }
    return nil
  }
  func scegli(_ v: String, _ n: Int) -> Bool {
    primo([safari.webViews.buttons.firstMatch], 20)?.tap()
    primo([safari.buttons["Photo Library"], safari.menuItems["Photo Library"], safari.staticTexts["Photo Library"]], 15)?.tap()
    let celle = safari.images.matching(NSPredicate(format: "identifier CONTAINS 'PXGGridLayout' OR label BEGINSWITH[c] 'video,'"))
    let c = primo([celle.firstMatch, safari.cells.matching(NSPredicate(format: "label CONTAINS[c] 'video'")).firstMatch], 90)
    if c == nil { foto("nontrovata-\(v)-\(n)"); print("ALBERO " + safari.debugDescription) }
    sleep(2)
    if let c { c.tap() } else { safari.coordinate(withNormalizedOffset: CGVector(dx: 0.165, dy: 0.43)).tap() }
    // La spunta blu di conferma, se questa galleria la chiede.
    let scelto = safari.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Selected'")).firstMatch
    let conferma = primo([safari.buttons["Add"], safari.buttons["Done"], safari.buttons["Choose"]], 6)
    let t = Date()
    if let conferma { conferma.tap() } else if scelto.exists { safari.coordinate(withNormalizedOffset: CGVector(dx: 0.905, dy: 0.126)).tap() }
    sleep(1); foto("scelto-\(v)-\(n)")
    let ok = safari.staticTexts["RICEVUTO \(n)"].waitForExistence(timeout: 420)
    print("TEMPO \(v) video \(n): \(ok ? "ricevuto" : "NON ARRIVATO") dopo \(String(format: "%.1f", Date().timeIntervalSince(t))) s")
    foto("fine-\(v)-\(n)"); return ok
  }
  func prova(_ v: String) {
    let u = URL(string: "http://localhost:8123/doppio.html?v=\(v)")!
    var pronta = false
    for _ in 1...4 where !pronta { XCUIDevice.shared.system.open(u); _ = safari.wait(for: .runningForeground, timeout: 20); pronta = safari.staticTexts["PRONTO"].waitForExistence(timeout: 30) }
    guard pronta else { foto("pagina"); return XCTFail("pagina non aperta") }
    guard scegli(v, 1) else { return XCTFail("video 1") }
    sleep(4)
    XCTAssertTrue(scegli(v, 2), "video 2")
  }
  func testNulla() { prova("nulla") }
  func testProd() { prova("prod") }
  func testTest() { prova("test") }
}
