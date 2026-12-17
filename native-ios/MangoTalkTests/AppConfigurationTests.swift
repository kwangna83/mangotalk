import XCTest
@testable import MangoTalk

final class AppConfigurationTests: XCTestCase {
    func testLoadsValidConfiguration() throws {
        let configuration = try AppConfiguration.load(
            infoDictionary: [
                "SupabaseURL": "https://example.supabase.co",
                "SupabasePublishableKey": "publishable-key"
            ]
        )

        XCTAssertEqual(
            configuration,
            AppConfiguration(
                supabaseURL: URL(string: "https://example.supabase.co")!,
                supabasePublishableKey: "publishable-key"
            )
        )
    }

    func testRejectsMissingURL() {
        XCTAssertThrowsError(
            try AppConfiguration.load(
                infoDictionary: ["SupabasePublishableKey": "publishable-key"]
            )
        ) { error in
            XCTAssertEqual(error as? AppConfigurationError, .invalidSupabaseURL)
        }
    }

    func testRejectsNonHTTPSURL() {
        XCTAssertThrowsError(
            try AppConfiguration.load(
                infoDictionary: [
                    "SupabaseURL": "http://example.supabase.co",
                    "SupabasePublishableKey": "publishable-key"
                ]
            )
        ) { error in
            XCTAssertEqual(error as? AppConfigurationError, .invalidSupabaseURL)
        }
    }

    func testRejectsMissingPublishableKey() {
        XCTAssertThrowsError(
            try AppConfiguration.load(
                infoDictionary: ["SupabaseURL": "https://example.supabase.co"]
            )
        ) { error in
            XCTAssertEqual(
                error as? AppConfigurationError,
                .missingSupabasePublishableKey
            )
        }
    }
}
