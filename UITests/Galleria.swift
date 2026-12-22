import XCTest
final class Galleria: XCTestCase {
  let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
  func foto(_ n: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = n; a.lifetime = .keepAlways; add(a) }
  func primo(_ q: [XCUIElement], _ s: TimeInterval) -> XCUIElement? {
    let fine = Date().addingTimeInterval(s)
    while Date() < fine { for e in q where e.exists && e.isHittable { return e }; usleep(200_000) }
    return nil
  }
  func prova(_ nome: String, _ accept: String, multiple: Bool = false) {
    continueAfterFailure = true
    var c = URLComponents(string: "http://localhost:8123/galleria.html")!
    c.queryItems = [.init(name: "nome", value: nome), .init(name: "accept", value: accept)] + (multiple ? [.init(name: "multiple", value: "1")] : [])
    apri(c.url!)
    guard safari.staticTexts["PRONTO"].waitForExistence(timeout: 60) else { foto("pagina"); print(safari.debugDescription); return XCTFail("pagina non aperta") }
    let w = safari.webViews
    guard let b = primo([w.buttons["Choose File"], w.buttons["Choose Files"], w.buttons.firstMatch, w.otherElements["Choose File"]], 10) else { foto("tasto"); print(safari.debugDescription); return XCTFail("tasto non trovato") }
    b.tap()
    if let l = primo([safari.buttons["Photo Library"], safari.menuItems["Photo Library"], safari.staticTexts["Photo Library"]], 10) { l.tap() }
    sleep(3); foto("galleria-" + nome)
    let celle = safari.images.matching(NSPredicate(format: "label CONTAINS[c] 'video' OR identifier CONTAINS 'PXGGridLayout'"))
    guard let v = primo([celle.firstMatch, safari.cells.firstMatch], 20) else { print(safari.debugDescription); return XCTFail("nessun video in galleria") }
    v.tap(); sleep(1)
    if let a = primo([safari.buttons["Add"], safari.buttons["Done"], safari.buttons["Choose"]], 3) { a.tap() }
    sleep(1); foto("scelto-" + nome)
    let ok = safari.staticTexts["RICEVUTO"].waitForExistence(timeout: 240)
    foto("fine-" + nome)
    if !ok { print(safari.debugDescription) }
    XCTAssertTrue(ok, "\(nome): il video non arriva alla pagina")
  }
  func apri(_ u: URL) {
    for _ in 1...4 { XCUIDevice.shared.system.open(u); _ = safari.wait(for: .runningForeground, timeout: 20)
      if safari.staticTexts["PRONTO"].waitForExistence(timeout: 30) { return } }
  }
  func test6File() {
    var c = URLComponents(string: "http://localhost:8123/galleria.html")!
    c.queryItems = [.init(name: "nome", value: "menu"), .init(name: "accept", value: "video/*")]
    apri(c.url!)
    guard safari.staticTexts["PRONTO"].waitForExistence(timeout: 60) else { return XCTFail("pagina non aperta") }
    primo([safari.webViews.buttons.firstMatch], 10)?.tap(); sleep(2); foto("menu")
    primo([safari.buttons["Photo Library"], safari.menuItems["Photo Library"], safari.staticTexts["Photo Library"]], 10)?.tap(); _ = primo([safari.images.matching(NSPredicate(format: "identifier CONTAINS 'PXGGridLayout'")).firstMatch], 60); sleep(2)
    if let p = primo([safari.buttons["More"], safari.buttons["Options"], safari.buttons["Ellipsis"]], 5) { p.tap() } else { safari.coordinate(withNormalizedOffset: CGVector(dx: 0.127, dy: 0.94)).tap() }
    sleep(2); foto("opzioni"); print(safari.debugDescription)
  }
  func test1Oggi() { prova("oggi", "video/*") }
  func test2FotoVideo() { prova("foto-e-video", "image/*,video/*") }
  func test3Formati() { prova("formati", "video/mp4,video/quicktime") }
  func test4Tutto() { prova("senza-filtro", "") }
  func test5Multipla() { prova("piu-video", "video/*", multiple: true) }
  // --- Strade per evitare la conversione (22/12 sera) ---
  func cella() -> XCUIElement? {
    let c = safari.images.matching(NSPredicate(format: "identifier CONTAINS 'PXGGridLayout' OR label BEGINSWITH[c] 'video,'"))
    return primo([c.firstMatch], 90)
  }
  func apriGalleria(_ nome: String) -> Bool {
    var c = URLComponents(string: "http://localhost:8123/galleria.html")!
    c.queryItems = [.init(name: "nome", value: nome), .init(name: "accept", value: "video/*")]
    apri(c.url!)
    guard safari.staticTexts["PRONTO"].waitForExistence(timeout: 60) else { XCTFail("pagina non aperta"); return false }
    primo([safari.webViews.buttons.firstMatch], 10)?.tap()
    primo([safari.buttons["Photo Library"], safari.menuItems["Photo Library"], safari.staticTexts["Photo Library"]], 10)?.tap()
    guard cella() != nil else { foto("vuota-" + nome); XCTFail("galleria vuota"); return false }
    sleep(3); return true
  }
  func scegliECronometra(_ nome: String) {
    guard let v = cella() else { return XCTFail("nessun video") }
    let t = Date(); v.tap(); usleep(700_000)
    if let a = primo([safari.buttons["Add"], safari.buttons["Done"], safari.buttons["Choose"]], 1) { a.tap() }
    let ok = safari.staticTexts["RICEVUTO"].waitForExistence(timeout: 240)
    print("TEMPO \(nome): \(ok ? "ricevuto" : "NON ARRIVATO") dopo \(String(format: "%.1f", Date().timeIntervalSince(t))) s")
    foto("fine-" + nome); XCTAssertTrue(ok, nome)
  }
  func tocca(_ nomi: [String], _ s: TimeInterval = 8) -> Bool {
    let q = nomi.flatMap { n in [safari.buttons[n].firstMatch, safari.menuItems[n].firstMatch, safari.cells[n].firstMatch, safari.staticTexts[n].firstMatch] }
    guard let e = primo(q, s) else { return false }
    e.tap(); sleep(2); return true
  }
  func formatoAttuale(_ nome: String) {
    if !tocca(["More", "Options", "Ellipsis", "ellipsis"], 5) { safari.coordinate(withNormalizedOffset: CGVector(dx: 0.127, dy: 0.94)).tap(); sleep(2) }
    foto("1-menu-" + nome); print("ALBERO1 " + safari.debugDescription)
    _ = tocca(["Options", "Options…"], 4)
    foto("2-opzioni-" + nome); print("ALBERO2 " + safari.debugDescription)
    if !tocca(["Current"], 4) { _ = tocca(["Format"], 4); foto("2b-formato-" + nome); XCTAssertTrue(tocca(["Current"], 5), "voce Current non trovata") }
    foto("3-attuale-" + nome); print("ALBERO3 " + safari.debugDescription)
    _ = tocca(["Done", "Close", "xmark"], 4)
    foto("4-chiuso-" + nome)
  }
  func test7Attuale() {
    guard apriGalleria("attuale") else { return }
    formatoAttuale("attuale"); scegliECronometra("attuale")
    // La seconda volta senza toccare le opzioni: la scelta resta?
    guard apriGalleria("attuale-dopo") else { return }
    scegliECronometra("attuale-dopo")
  }
  func test8H264() { if apriGalleria("h264") { scegliECronometra("h264") } }
  func test9Oggi() { if apriGalleria("come-oggi") { scegliECronometra("come-oggi") } }
}
