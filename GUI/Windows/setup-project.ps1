# Swift Windows 앱 프로젝트 구조 생성 스크립트
# PowerShell에서 실행: .\setup-project.ps1

Write-Host "=== Swift Windows 앱 프로젝트 생성 ===" -ForegroundColor Green
Write-Host ""

# 1. 프로젝트 루트 디렉토리 생성
$projectName = "WindowsSwiftApp"
$projectPath = Join-Path $PWD $projectName

if (Test-Path $projectPath) {
    Write-Host "경고: '$projectName' 디렉토리가 이미 존재합니다." -ForegroundColor Yellow
    $response = Read-Host "삭제하고 다시 만들까요? (y/n)"
    if ($response -eq 'y') {
        Remove-Item -Recurse -Force $projectPath
        Write-Host "기존 디렉토리 삭제 완료" -ForegroundColor Yellow
    } else {
        Write-Host "작업 취소" -ForegroundColor Red
        exit
    }
}

Write-Host "1. 프로젝트 디렉토리 생성 중..." -ForegroundColor Cyan
New-Item -ItemType Directory -Path $projectPath | Out-Null

# 2. Sources 디렉토리 구조 생성
Write-Host "2. Sources 디렉토리 구조 생성 중..." -ForegroundColor Cyan
$sourcesPath = Join-Path $projectPath "Sources"
$appSourcePath = Join-Path $sourcesPath $projectName

New-Item -ItemType Directory -Path $sourcesPath | Out-Null
New-Item -ItemType Directory -Path $appSourcePath | Out-Null

# 3. Package.swift 파일 생성
Write-Host "3. Package.swift 파일 생성 중..." -ForegroundColor Cyan
$packageSwift = @"
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WindowsSwiftApp",
    platforms: [
        .macOS(.v10_15),
        .windows(.v10)
    ],
    products: [
        .executable(
            name: "WindowsSwiftApp",
            targets: ["WindowsSwiftApp"]
        )
    ],
    dependencies: [
        // Swift/WinRT 의존성 추가
        .package(url: "https://github.com/thebrowsercompany/swift-winrt", branch: "main")
    ],
    targets: [
        .executableTarget(
            name: "WindowsSwiftApp",
            dependencies: [
                .product(name: "WinRT", package: "swift-winrt")
            ],
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        )
    ]
)
"@

Set-Content -Path (Join-Path $projectPath "Package.swift") -Value $packageSwift -Encoding UTF8

# 4. main.swift 파일 생성
Write-Host "4. main.swift 파일 생성 중..." -ForegroundColor Cyan
$mainSwift = @"
import WinSDK
import Foundation

// Windows 메시지 루프를 위한 클래스
class WindowsApp {
    var hwnd: HWND?
    let className = "SwiftWindowClass"
    
    func createWindow() -> Bool {
        let hInstance = GetModuleHandleW(nil)
        
        // 윈도우 클래스 등록
        var wc = WNDCLASSEXW()
        wc.cbSize = DWORD(MemoryLayout<WNDCLASSEXW>.size)
        wc.style = UINT(CS_HREDRAW | CS_VREDRAW)
        wc.lpfnWndProc = { hwnd, msg, wParam, lParam -> LRESULT in
            return WindowProc(hwnd, msg, wParam, lParam)
        }
        wc.hInstance = hInstance
        wc.hCursor = LoadCursorW(nil, IDC_ARROW)
        wc.hbrBackground = HBRUSH(COLOR_WINDOW + 1)
        wc.lpszClassName = className.withCString(encodedAs: UTF16.self) { `$`0 }
        
        guard RegisterClassExW(&wc) != 0 else {
            print("윈도우 클래스 등록 실패")
            return false
        }
        
        // 윈도우 생성
        hwnd = CreateWindowExW(
            0,
            className.withCString(encodedAs: UTF16.self) { `$`0 },
            "Swift로 만든 Windows 앱".withCString(encodedAs: UTF16.self) { `$`0 },
            DWORD(WS_OVERLAPPEDWINDOW),
            CW_USEDEFAULT, CW_USEDEFAULT, 800, 600,
            nil, nil, hInstance, nil
        )
        
        guard let hwnd = hwnd else {
            print("윈도우 생성 실패")
            return false
        }
        
        // 윈도우 표시
        ShowWindow(hwnd, SW_SHOW)
        UpdateWindow(hwnd)
        
        return true
    }
    
    func runMessageLoop() {
        var msg = MSG()
        while GetMessageW(&msg, nil, 0, 0) != 0 {
            TranslateMessage(&msg)
            DispatchMessageW(&msg)
        }
    }
}

// 윈도우 프로시저
func WindowProc(_ hwnd: HWND?, _ msg: UINT, _ wParam: WPARAM, _ lParam: LPARAM) -> LRESULT {
    switch msg {
    case UINT(WM_PAINT):
        var ps = PAINTSTRUCT()
        let hdc = BeginPaint(hwnd, &ps)
        
        // 텍스트 그리기
        let text = "안녕하세요! Swift로 만든 Windows 앱입니다."
        var rect = RECT()
        GetClientRect(hwnd, &rect)
        
        text.withCString(encodedAs: UTF16.self) { ptr in
            DrawTextW(hdc, ptr, -1, &rect, UINT(DT_CENTER | DT_VCENTER | DT_SINGLELINE))
        }
        
        EndPaint(hwnd, &ps)
        return 0
        
    case UINT(WM_LBUTTONDOWN):
        // 마우스 클릭 처리
        MessageBoxW(
            hwnd,
            "마우스를 클릭했습니다!".withCString(encodedAs: UTF16.self) { `$`0 },
            "알림".withCString(encodedAs: UTF16.self) { `$`0 },
            UINT(MB_OK | MB_ICONINFORMATION)
        )
        return 0
        
    case UINT(WM_DESTROY):
        PostQuitMessage(0)
        return 0
        
    default:
        return DefWindowProcW(hwnd, msg, wParam, lParam)
    }
}

// 메인 진입점
@main
struct WindowsSwiftApp {
    static func main() {
        print("Swift Windows 앱 시작...")
        
        let app = WindowsApp()
        
        if app.createWindow() {
            print("윈도우 생성 완료. 메시지 루프 시작...")
            app.runMessageLoop()
        } else {
            print("윈도우 생성 실패")
        }
    }
}
"@

Set-Content -Path (Join-Path $appSourcePath "main.swift") -Value $mainSwift -Encoding UTF8

# 5. README.md 파일 생성
Write-Host "5. README.md 파일 생성 중..." -ForegroundColor Cyan
$readme = @"
# Windows Swift App

Swift로 만든 Windows 데스크탑 애플리케이션

## 요구사항

- Windows 11
- Swift for Windows (https://swift.org/download/)
- Visual Studio 2022 (C++ 개발 도구)

## 빌드 방법

``````powershell
# 의존성 해결
swift package resolve

# 디버그 빌드
swift build

# 릴리즈 빌드
swift build -c release
``````

## 실행 방법

``````powershell
# 직접 실행
swift run

# 또는 빌드된 실행 파일 실행
.\.build\debug\WindowsSwiftApp.exe
``````

## 프로젝트 구조

``````
WindowsSwiftApp/
├── Package.swift          # SPM 설정 파일
├── README.md             # 이 파일
└── Sources/
    └── WindowsSwiftApp/
        └── main.swift    # 메인 소스 코드
``````

## 기능

- Win32 API를 사용한 네이티브 Windows 윈도우 생성
- 마우스 클릭 이벤트 처리
- 텍스트 렌더링
- 메시지 박스 표시
"@

Set-Content -Path (Join-Path $projectPath "README.md") -Value $readme -Encoding UTF8

# 6. .gitignore 파일 생성
Write-Host "6. .gitignore 파일 생성 중..." -ForegroundColor Cyan
$gitignore = @"
# Swift Package Manager
.build/
Packages/
Package.resolved
*.xcodeproj

# Windows
Thumbs.db
Desktop.ini

# Swift
*.swiftmodule
*.swiftdoc
*.o
*.d
"@

Set-Content -Path (Join-Path $projectPath ".gitignore") -Value $gitignore -Encoding UTF8

# 7. 빌드 및 실행 헬퍼 스크립트 생성
Write-Host "7. 빌드 스크립트 생성 중..." -ForegroundColor Cyan
$buildScript = @"
# 빌드 및 실행 스크립트
# 사용법: .\build.ps1 [debug|release|run|clean]

param(
    [Parameter(Position=0)]
    [string]`$Action = "debug"
)

switch (`$Action) {
    "debug" {
        Write-Host "디버그 빌드 시작..." -ForegroundColor Green
        swift build
    }
    "release" {
        Write-Host "릴리즈 빌드 시작..." -ForegroundColor Green
        swift build -c release
    }
    "run" {
        Write-Host "앱 실행..." -ForegroundColor Green
        swift run
    }
    "clean" {
        Write-Host "빌드 파일 정리..." -ForegroundColor Yellow
        if (Test-Path ".build") {
            Remove-Item -Recurse -Force ".build"
        }
        Write-Host "정리 완료" -ForegroundColor Green
    }
    default {
        Write-Host "사용법: .\build.ps1 [debug|release|run|clean]" -ForegroundColor Yellow
    }
}
"@

Set-Content -Path (Join-Path $projectPath "build.ps1") -Value $buildScript -Encoding UTF8

# 완료 메시지 및 프로젝트 구조 표시
Write-Host ""
Write-Host "=== 프로젝트 생성 완료! ===" -ForegroundColor Green
Write-Host ""
Write-Host "프로젝트 구조:" -ForegroundColor Cyan
Write-Host ""

# 프로젝트 구조를 트리 형식으로 표시
function Show-Tree {
    param([string]$Path, [string]$Indent = "")
    
    Get-ChildItem $Path | ForEach-Object {
        if ($_.PSIsContainer) {
            Write-Host "$Indent├── $($_.Name)/" -ForegroundColor Yellow
            Show-Tree $_.FullName "$Indent│   "
        } else {
            Write-Host "$Indent├── $($_.Name)" -ForegroundColor White
        }
    }
}

Write-Host "$projectName/" -ForegroundColor Yellow
Show-Tree $projectPath

Write-Host ""
Write-Host "다음 단계:" -ForegroundColor Green
Write-Host "  1. cd $projectName"
Write-Host "  2. swift build              # 빌드"
Write-Host "  3. swift run                # 실행"
Write-Host "  또는"
Write-Host "  2. .\build.ps1 run          # 빌드 스크립트 사용"
Write-Host ""
Write-Host "추가 명령어:" -ForegroundColor Cyan
Write-Host "  .\build.ps1 debug           # 디버그 빌드"
Write-Host "  .\build.ps1 release         # 릴리즈 빌드"
Write-Host "  .\build.ps1 clean           # 빌드 정리"
Write-Host ""