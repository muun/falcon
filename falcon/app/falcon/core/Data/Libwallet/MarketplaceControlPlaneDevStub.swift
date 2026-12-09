//
//  MarketplaceControlPlaneDevStub.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//

/// The marketplace control plane the app saves into libwallet on every
/// RealTimeData sync.
///
/// TODO: swap this stub for the control plane in the RealTimeData response
/// once houston serves it. The content mirrors libwallet's mock houston
/// fixtures so the saved data lines up with what the mock serves, but it is
/// free development data: the contract is the proto, not this stub.
enum MarketplaceControlPlaneDevStub {

    static let controlPlane = MarketplaceControlPlane(
        countries: ["US", "DE", "ES", "GB", "BR", "FR", "CA", "MX", "IT", "NL"],
        listings: [
            MarketplaceControlPlane.Listing(
                providerUuid: "4b2f8a1d-7e3c-490b-a1f5-62d83e9c7b14",
                countries: ["US", "DE", "ES", "GB", "BR"]
            ),
            MarketplaceControlPlane.Listing(
                providerUuid: "9e2c6b4a-1f8d-473e-b9a5-c3d2e1f4a7b8",
                countries: ["US", "FR", "CA", "MX"]
            ),
            MarketplaceControlPlane.Listing(
                providerUuid: "b3f5c1d8-4a72-4e9b-8c61-d3a9e2f4b7c0",
                countries: ["DE", "IT", "NL"]
            )
        ],
        cards: [
            "a1b2c3d4-1111-4000-8000-000000000001",
            "a1b2c3d4-1111-4000-8000-000000000002",
            "a1b2c3d4-1111-4000-8000-000000000003",
            "a1b2c3d4-1111-4000-8000-000000000004",
            "b2c3d4e5-2222-4000-8000-000000000001",
            "b2c3d4e5-2222-4000-8000-000000000002",
            "b2c3d4e5-2222-4000-8000-000000000003",
            "b2c3d4e5-2222-4000-8000-000000000004",
            "b2c3d4e5-2222-4000-8000-000000000005",
            "b2c3d4e5-2222-4000-8000-000000000006",
            "b2c3d4e5-2222-4000-8000-000000000007",
            "b2c3d4e5-2222-4000-8000-000000000008",
            "b2c3d4e5-2222-4000-8000-000000000009",
            "c3d4e5f6-3333-4000-8000-000000000001",
            "c3d4e5f6-3333-4000-8000-000000000002"
        ]
    )
}
