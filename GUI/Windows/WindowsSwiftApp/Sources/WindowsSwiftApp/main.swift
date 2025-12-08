import WinSDK
import Foundation

// 윈도우 클래스 이름을 전역으로 유지 (포인터 유효성 보장)
let windowClassName: [WCHAR] = Array("SwiftWindowClass".utf16) + [0]

// Windows 메시지 루프를 위한 구조체
class WindowsApp {
    var hwnd: HWND?
    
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
        wc.hCursor = LoadCursorW(nil, MAKEINTRESOURCEW(32512)) // IDC_ARROW
        wc.hbrBackground = GetSysColorBrush(COLOR_WINDOW)
        
        let registerResult = windowClassName.withUnsafeBufferPointer { buffer -> ATOM in
            wc.lpszClassName = buffer.baseAddress
            return RegisterClassExW(&wc)
        }
        
        if registerResult == 0 {
            let error = GetLastError()
            // ERROR_CLASS_ALREADY_EXISTS = 1410 은 무시
            if error != 1410 {
                print("윈도우 클래스 등록 실패. 에러 코드: \(error)")
                return false
            }
        }
        
        // 윈도우 타이틀
        let windowTitle: [WCHAR] = Array("Swift로 만든 Windows 앱".utf16) + [0]
        
        // 윈도우 생성
        hwnd = windowClassName.withUnsafeBufferPointer { classNamePtr in
            windowTitle.withUnsafeBufferPointer { titlePtr in
                CreateWindowExW(
                    0,
                    classNamePtr.baseAddress,
                    titlePtr.baseAddress,
                    DWORD(WS_OVERLAPPEDWINDOW),
                    CW_USEDEFAULT, CW_USEDEFAULT, 800, 600,
                    nil, nil, hInstance, nil
                )
            }
        }
        
        guard let hwnd = hwnd else {
            let error = GetLastError()
            print("윈도우 생성 실패. 에러 코드: \(error)")
            return false
        }
        
        // 윈도우 표시
        ShowWindow(hwnd, SW_SHOW)
        UpdateWindow(hwnd)
        
        return true
    }
    
    func runMessageLoop() {
        var msg = MSG()
        while GetMessageW(&msg, nil, 0, 0) {
            TranslateMessage(&msg)
            DispatchMessageW(&msg)
        }
    }
}

// MAKEINTRESOURCEW helper
func MAKEINTRESOURCEW(_ i: WORD) -> LPCWSTR? {
    return LPCWSTR(bitPattern: UInt(i))
}

// 윈도우 프로시저
func WindowProc(_ hwnd: HWND?, _ msg: UINT, _ wParam: WPARAM, _ lParam: LPARAM) -> LRESULT {
    switch msg {
    case UINT(WM_PAINT):
        var ps = PAINTSTRUCT()
        let hdc = BeginPaint(hwnd, &ps)
        
        // 텍스트 그리기
        let text: [WCHAR] = Array("안녕하세요! Swift로 만든 Windows 앱입니다.".utf16) + [0]
        var rect = RECT()
        GetClientRect(hwnd, &rect)
        
        text.withUnsafeBufferPointer { ptr in
            _ = DrawTextW(hdc, ptr.baseAddress, -1, &rect, UINT(DT_CENTER | DT_VCENTER | DT_SINGLELINE))
        }
        
        EndPaint(hwnd, &ps)
        return 0
        
    case UINT(WM_LBUTTONDOWN):
        // 마우스 클릭 처리
        let message: [WCHAR] = Array("마우스를 클릭했습니다!".utf16) + [0]
        let title: [WCHAR] = Array("알림".utf16) + [0]
        
        message.withUnsafeBufferPointer { msgPtr in
            title.withUnsafeBufferPointer { titlePtr in
                _ = MessageBoxW(hwnd, msgPtr.baseAddress, titlePtr.baseAddress, UINT(MB_OK | MB_ICONINFORMATION))
            }
        }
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
            print("앱 종료")
        }
    }
}
