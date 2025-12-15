//
//  Copyright © 2023 Embrace Mobile, Inc. All rights reserved.
//

import EmbraceCommonInternal
import EmbraceStorageInternal
import OpenTelemetryApi
import TestSupport
import XCTest

@testable import EmbraceCore

final class MetadataHandler_UserTests: XCTestCase {

    var storage: EmbraceStorage!
    var sessionController: MockSessionController!

    override func setUpWithError() throws {
        storage = try EmbraceStorage.createInMemoryDb()
        sessionController = MockSessionController()
        sessionController.storage = storage
        sessionController.startSession(state: .foreground)
    }

    override func tearDownWithError() throws {
        storage.coreData.destroy()
        sessionController = nil
    }

    func test_setProperties_initially() throws {
        let handler = MetadataHandler(
            storage: storage,
            sessionController: sessionController,
            syncronizationQueue: MockQueue()
        )

        handler.userName = "example"
        handler.userIdentifier = "my-example-identifier"
        handler.userEmail = "example@example.com"

        XCTAssertEqual(handler.userName, "example")
        XCTAssertEqual(handler.userIdentifier, "my-example-identifier")
        XCTAssertEqual(handler.userEmail, "example@example.com")
    }

    func test_setProperties_canByUpdated() throws {
        let handler = MetadataHandler(
            storage: storage,
            sessionController: sessionController,
            syncronizationQueue: MockQueue()
        )

        handler.userName = "example"
        handler.userIdentifier = "my-example-identifier"
        handler.userEmail = "example@example.com"

        handler.userName = "updated_example"
        handler.userIdentifier = "my-updated-identifier"
        handler.userEmail = "updated@example.com"

        XCTAssertEqual(handler.userName, "updated_example")
        XCTAssertEqual(handler.userIdentifier, "my-updated-identifier")
        XCTAssertEqual(handler.userEmail, "updated@example.com")
    }

    func test_setProperties_canBeCleared_Individually() throws {
        let handler = MetadataHandler(
            storage: storage,
            sessionController: sessionController,
            syncronizationQueue: MockQueue()
        )

        handler.userName = "example"
        handler.userIdentifier = "my-example-identifier"
        handler.userEmail = "example@example.com"

        handler.userName = nil
        XCTAssertNil(handler.userName)

        handler.userIdentifier = nil
        XCTAssertNil(handler.userIdentifier)

        handler.userEmail = nil
        XCTAssertNil(handler.userEmail)
    }

    func test_setProperties_canBeCleared_AllTogether() throws {
        let handler = MetadataHandler(
            storage: storage,
            sessionController: sessionController,
            syncronizationQueue: MockQueue()
        )

        handler.userName = "example"
        handler.userIdentifier = "my-example-identifier"
        handler.userEmail = "example@example.com"

        handler.clearUserProperties()

        XCTAssertNil(handler.userName)
        XCTAssertNil(handler.userIdentifier)
        XCTAssertNil(handler.userEmail)
    }

    func test_setProperties_mapToOpenTelemetry() {
        let handler = MetadataHandler(
            storage: storage,
            sessionController: sessionController,
            syncronizationQueue: MockQueue()
        )

        handler.userName = "example"
        handler.userIdentifier = "my-example-identifier"
        handler.userEmail = "example@example.com"

        let userName = storage.fetchMetadata(
            key: SemanticConventions.User.name.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNotNil(userName)
        XCTAssertEqual(userName!.value, "example")

        let userId = storage.fetchMetadata(
            key: SemanticConventions.User.id.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNotNil(userId)
        XCTAssertEqual(userId!.value, "my-example-identifier")

        let userEmail = storage.fetchMetadata(
            key: SemanticConventions.User.email.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNotNil(userEmail)
        XCTAssertEqual(userEmail!.value, "example@example.com")
    }

    func test_setProperties_otelMappingCanBeCleared_Individually() throws {
        let handler = MetadataHandler(
            storage: storage,
            sessionController: sessionController,
            syncronizationQueue: MockQueue()
        )

        handler.userName = "example"
        handler.userIdentifier = "my-example-identifier"
        handler.userEmail = "example@example.com"

        handler.userName = nil
        let userName = storage.fetchMetadata(
            key: SemanticConventions.User.name.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNil(userName)

        handler.userIdentifier = nil
        let userId = storage.fetchMetadata(
            key: SemanticConventions.User.id.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNil(userId)

        handler.userEmail = nil
        let userEmail = storage.fetchMetadata(
            key: SemanticConventions.User.email.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNil(userEmail)
    }

    func test_setProperties_otelMappingCanBeCleared_AllTogether() throws {
        let handler = MetadataHandler(
            storage: storage,
            sessionController: sessionController,
            syncronizationQueue: MockQueue()
        )

        handler.userName = "example"
        handler.userIdentifier = "my-example-identifier"
        handler.userEmail = "example@example.com"

        handler.clearUserProperties()

        let userName = storage.fetchMetadata(
            key: SemanticConventions.User.name.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNil(userName)

        let userId = storage.fetchMetadata(
            key: SemanticConventions.User.id.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNil(userId)

        let userEmail = storage.fetchMetadata(
            key: SemanticConventions.User.email.rawValue,
            type: .resource,
            lifespan: .permanent
        )
        XCTAssertNil(userEmail)
    }

}
