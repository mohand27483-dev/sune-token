// swift-tools-version:5.9
import PackageDescription
let package = Package(
  name: "Sune",
  platforms: [.iOS(.v16)],
  products: [.executable(name: "Sune", targets: ["Sune"])],
  targets: [.executableTarget(name: "Sune", path: "Sources/Sune", resources: [.process("../../Resources")])]
)
