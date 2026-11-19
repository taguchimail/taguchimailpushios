// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

// This is the manifest template published to the public distribution repository.
// The release workflow fills in the release URL and checksum before publishing.
//
// PrivacyInfo.xcprivacy is not declared here: binaryTarget does not accept a
// resources: argument. The release workflow instead embeds the privacy manifest
// at the root of each .framework slice before assembling the XCFramework, so it
// ships inside the binary that this manifest points at.

import PackageDescription

let package = Package(
    name: "TaguchimailPush",
    platforms: [
        .iOS(.v15),
    ],
    products: [
        .library(
            name: "TaguchimailPush",
            targets: ["TaguchimailPush"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "TaguchimailPush",
            url: "https://github.com/taguchimail/taguchimailpushios/releases/download/0.0.2/taguchimailpushios-0.0.2.xcframework.zip",
            checksum: "b885e222e9fdd5538e19cf09ef4a2cae6a670fef886524053bb6cafcf858abcf"
        ),
    ]
)
