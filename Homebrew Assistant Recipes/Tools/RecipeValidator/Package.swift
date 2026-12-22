// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "RecipeValidator",
    platforms: [.macOS("27.3")],
    targets: [
        .target(name: "RecipeValidator"),
        .executableTarget(name: "validate-recipes", dependencies: ["RecipeValidator"]),
        .testTarget(name: "RecipeValidatorTests", dependencies: ["RecipeValidator", "validate-recipes"]),
    ],
    swiftLanguageModes: [.v6]
)
