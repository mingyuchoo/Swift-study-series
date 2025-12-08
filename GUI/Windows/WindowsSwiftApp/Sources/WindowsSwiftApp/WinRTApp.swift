import WinSDK
import Foundation

// Note: WinRT import removed - swift-winrt package has compatibility issues
// The WinRT functionality below is placeholder/example code

// Windows Runtime API를 사용하는 예제
class ModernWindowsApp {
    
    // 파일 선택 다이얼로그 표시
    func showFilePicker() async throws {
        // FileOpenPicker 사용 (Windows.Storage)
        // Swift/WinRT를 통해 Windows Runtime API 접근
        print("파일 선택 다이얼로그를 표시합니다...")
        
        // 실제 구현 시 Windows.Storage.Pickers 네임스페이스 사용
        // let picker = FileOpenPicker()
        // picker.fileTypeFilter.append("*")
        // let file = try await picker.pickSingleFileAsync()
    }
    
    // 알림 표시 (Toast Notification)
    func showNotification(title: String, message: String) {
        print("알림: \(title) - \(message)")
        
        // Windows.UI.Notifications를 사용한 토스트 알림
        // let toastXml = ToastNotificationManager.getTemplateContent(.toastText02)
        // ... XML 수정 및 알림 표시
    }
    
    // 시스템 정보 가져오기
    func getSystemInfo() {
        print("\n=== 시스템 정보 ===")
        
        // Windows.System.Profile 사용
        var computerName = [WCHAR](repeating: 0, count: Int(MAX_COMPUTERNAME_LENGTH) + 1)
        var size = DWORD(MAX_COMPUTERNAME_LENGTH + 1)
        
        if GetComputerNameW(&computerName, &size) {
            let name = String(decodingCString: computerName, as: UTF16.self)
            print("컴퓨터 이름: \(name)")
        }
        
        // 사용자 이름
        var userName = [WCHAR](repeating: 0, count: 256)
        var userSize = DWORD(256)
        
        if GetUserNameW(&userName, &userSize) {
            let name = String(decodingCString: userName, as: UTF16.self)
            print("사용자 이름: \(name)")
        }
        
        // OS 버전
        var osVersion = OSVERSIONINFOEXW()
        osVersion.dwOSVersionInfoSize = DWORD(MemoryLayout<OSVERSIONINFOEXW>.size)
        
        print("Windows 버전 정보 확인 완료\n")
    }
    
    // HTTP 요청 (Windows.Web.Http 사용 예제)
    func fetchDataFromWeb(url: String) async {
        print("웹에서 데이터 가져오기: \(url)")
        
        // Swift/WinRT를 통한 HttpClient 사용
        // let httpClient = HttpClient()
        // let response = try await httpClient.getAsync(Uri(url))
        // let content = try await response.content.readAsStringAsync()
        
        print("데이터 가져오기 완료")
    }
}

// 버튼과 컨트롤이 있는 고급 윈도우
class ModernWindow {
    var hwnd: HWND?
    var buttonHwnd: HWND?
    
    func create() {
        let hInstance = GetModuleHandleW(nil)
        
        // 윈도우 생성
        hwnd = CreateWindowExW(
            0,
            "BUTTON".withCString(encodedAs: UTF16.self) { _ in
                "STATIC".withCString(encodedAs: UTF16.self) { $0 }
            },
            "Swift Windows 앱".withCString(encodedAs: UTF16.self) { $0 },
            DWORD(WS_OVERLAPPEDWINDOW) | DWORD(WS_VISIBLE),
            100, 100, 600, 400,
            nil, nil, hInstance, nil
        )
        
        // 버튼 추가
        if let hwnd = hwnd {
            buttonHwnd = CreateWindowExW(
                0,
                "BUTTON".withCString(encodedAs: UTF16.self) { $0 },
                "클릭하세요".withCString(encodedAs: UTF16.self) { $0 },
                DWORD(WS_CHILD) | DWORD(WS_VISIBLE) | DWORD(BS_PUSHBUTTON),
                200, 150, 200, 50,
                hwnd, HMENU(bitPattern: 1), hInstance, nil
            )
        }
    }
    
    func show() {
        if let hwnd = hwnd {
            ShowWindow(hwnd, SW_SHOW)
            UpdateWindow(hwnd)
        }
    }
}

// 사용 예제
func demonstrateSwiftWinRT() async {
    let app = ModernWindowsApp()
    
    // 시스템 정보 출력
    app.getSystemInfo()
    
    // 알림 표시
    app.showNotification(title: "환영합니다", message: "Swift로 만든 Windows 앱입니다!")
    
    // 웹 데이터 가져오기
    await app.fetchDataFromWeb(url: "https://api.example.com/data")
}
