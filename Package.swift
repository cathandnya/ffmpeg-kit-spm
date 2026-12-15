// swift-tools-version: 5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let release = "min.v5.1.2.14"

let frameworks = ["ffmpegkit": "2a786433c59eb360afded9fa6a24d9f3a41ad20701eaadd14eb419bdc5248b28", "libavcodec": "b26eca25fb183cf346a3c7f79d375fb4d441dc0ab6edc34566e9bfdee63a0574", "libavdevice": "baaee51e4ebf93b4a352c46fb6e35caccd36e5c88e0496003911442cf56cc537", "libavfilter": "f3a6da3664a8b1202fefa4c91b3615acd91fad1cd7c46736674d184954941ced", "libavformat": "dd2d7ff3af6220afbd362b6b97f9061b522f9df3f164fe95d6c03116be1abc1f", "libavutil": "b0773ff2aa62343444c86a3163f98ae1135c821e1ae456fe78ba3ba85e3d2447", "libswresample": "b9f9adbe29f1eff33e1faf6d79c5fa3dfbb67b1125d38fdcc7ab81e320c2cc82", "libswscale": "a993f294d2d49ba22c1147a7d22eaa6c5f2d62ef6601b94e6afc5a7bef539680"]

func xcframework(_ package: Dictionary<String, String>.Element) -> Target {
    let url = "https://github.com/cathandnya/ffmpeg-kit-spm/releases/download/\(release)/\(package.key).xcframework.zip"
    return .binaryTarget(name: package.key, url: url, checksum: package.value)
}

let linkerSettings: [LinkerSetting] = [
    .linkedFramework("AudioToolbox", .when(platforms: [.macOS, .iOS, .macCatalyst, .tvOS])),
    .linkedFramework("AVFoundation", .when(platforms: [.macOS, .iOS, .macCatalyst])),
    .linkedFramework("CoreMedia", .when(platforms: [.macOS])),
    .linkedFramework("OpenGL", .when(platforms: [.macOS])),
    .linkedFramework("VideoToolbox", .when(platforms: [.macOS, .iOS, .macCatalyst, .tvOS])),
    .linkedLibrary("z"),
    .linkedLibrary("lzma"),
    .linkedLibrary("bz2"),
    .linkedLibrary("iconv")
]

let libAVFrameworks = frameworks.filter({ $0.key != "ffmpegkit" })

let package = Package(
    name: "ffmpeg-kit-spm",
    platforms: [.iOS(.v12), .macOS(.v10_15), .tvOS(.v11), .watchOS(.v7)],
    products: [
        .library(
            name: "FFmpeg-Kit",
            type: .dynamic,
            targets: ["FFmpeg-Kit", "ffmpegkit"]),
        .library(
            name: "FFmpeg",
            type: .dynamic,
            targets: ["FFmpeg"] + libAVFrameworks.map { $0.key }),
    ] + libAVFrameworks.map { .library(name: $0.key, targets: [$0.key]) },
    dependencies: [],
    targets: [
        .target(
            name: "FFmpeg-Kit",
            dependencies: frameworks.map { .byName(name: $0.key) },
            linkerSettings: linkerSettings),
        .target(
            name: "FFmpeg",
            dependencies: libAVFrameworks.map { .byName(name: $0.key) },
            linkerSettings: linkerSettings),
    ] + frameworks.map { xcframework($0) }
)
