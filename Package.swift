// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CoreKit", // 해당 패키지를 임포트할때 사용하는 이름
    platforms: [.iOS(.v16)], // 패키지가 지원하는 플랫폼과 최소 OS버전.
    products: [
        // 패키지가 외부에 제공하는 라이브러리(.library)혹은 실행 가능한 파일 정의
        .library(
            name: "CoreKit",
            targets: ["CoreKit"]),
    ],
        //    ,dependencies: <#T##[Package.Dependency]#>, -> 패키지에서 사용하는 외부 라이브러리 정의
    targets: [
        // 소스 코드와 테스트 타겟을 포함하는 패키지의 빌드 단위를 의미
        // 라이브러리를 기준으로 Source 폴더 하위에 폴더를 하나의 타겟으로 생각하면 편함.
        .target(
            name: "CoreKit"),
        .testTarget(
            name: "CoreKitTests",
            dependencies: ["CoreKit"]
        ),
    ]
)
