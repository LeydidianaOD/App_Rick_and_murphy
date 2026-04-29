//
//  AppFlowUITests.swift
//  ExamenTecnico_GCarso
//
//  Created by Leydidiana Osorio Domínguez on 29/04/26.
//

import XCTest

final class AppFlowUITests: XCTestCase {
    let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launch()
    }

    func testCharacterDetailFlow() throws {
        let navBar = app.navigationBars["Personajes"]
        XCTAssertTrue(navBar.exists)
        

        let firstCell = app.collectionViews.cells.element(boundBy: 0)
        XCTAssertTrue(firstCell.waitForExistence(timeout: 5))
        firstCell.tap()
        

        XCTAssertTrue(app.scrollViews.element.exists)
        XCTAssertTrue(app.staticTexts["Estado"].exists)
        

        let favButton = app.navigationBars.buttons.element(boundBy: 1)
        XCTAssertTrue(favButton.exists)
        favButton.tap()
        

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(navBar.exists)
    }
    
    func testNavigationTabs() throws {
        let tabBar = app.tabBars
        

        tabBar.buttons["Favoritos"].tap()
        XCTAssertTrue(app.navigationBars["Favoritos"].exists)
        

        tabBar.buttons["Ubicaciones"].tap()
        XCTAssertTrue(app.navigationBars["Ubicaciones"].exists)
    }
}
