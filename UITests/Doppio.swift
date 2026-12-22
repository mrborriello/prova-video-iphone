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
    guard let c = primo([celle.firstMatch], 120) else { foto("vuota-\(v)-\(n)"); print("TEMPO \(v) video \(n): galleria vuota"); return false }
    sleep(2)
    let t = Date(); c.tap()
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
