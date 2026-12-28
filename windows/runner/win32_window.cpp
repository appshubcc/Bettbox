#include "win32_window.h"
#include "app_links/app_links_plugin_c_api.h"

#include <dwmapi.h>
#include <flutter_windows.h>

#include <algorithm>

#include "resource.h"

namespace
{

/// Window attribute that enables dark mode window decorations.
///
/// Redefined in case the developer's machine has a Windows SDK older than
/// version 10.0.22000.0.
/// See: https://docs.microsoft.com/windows/win32/api/dwmapi/ne-dwmapi-dwmwindowattribute
#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif

#ifdef BETTBOX_DEV
  constexpr const wchar_t kWindowClassName[] = L"BETTBOX_DEV_RUNNER_WIN32_WINDOW";
#else
  constexpr const wchar_t kWindowClassName[] = L"BETTBOX_RUNNER_WIN32_WINDOW";
#endif

  /// Registry key for app theme preference.
  ///
  /// A value of 0 indicates apps should use dark mode. A non-zero or missing
  /// value indicates apps should use light mode.
  constexpr const wchar_t kGetPreferredBrightnessRegKey[] =
      L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize";
  constexpr const wchar_t kGetPreferredBrightnessRegValue[] = L"AppsUseLightTheme";

  // The number of Win32Window objects that currently exist.
  static int g_active_window_count = 0;

  constexpr UINT kWmDpiChangedBeforeParent = 0x02E2;
  constexpr UINT kWmSyncDisplayMetrics = WM_APP + 1;

  using EnableNonClientDpiScaling = BOOL __stdcall(HWND hwnd);

  // Scale helper to convert logical scaler values to physical using passed in
  // scale factor
  int Scale(int source, double scale_factor)
  {
    return static_cast<int>(source * scale_factor);
  }

  // Dynamically loads the |EnableNonClientDpiScaling| from the User32 module.
  // This API is only needed for PerMonitor V1 awareness mode.
  void EnableFullDpiSupportIfAvailable(HWND hwnd)
  {
    HMODULE user32_module = LoadLibraryA("User32.dll");
    if (!user32_module)
    {
      return;
    }
    auto enable_non_client_dpi_scaling =
        reinterpret_cast<EnableNonClientDpiScaling *>(
            GetProcAddress(user32_module, "EnableNonClientDpiScaling"));
    if (enable_non_client_dpi_scaling != nullptr)
    {
      enable_non_client_dpi_scaling(hwnd);
    }
    FreeLibrary(user32_module);
  }

} // namespace

// Manages the Win32Window's window class registration.
class WindowClassRegistrar
{
public:
  ~WindowClassRegistrar() = default;

  // Returns the singleton registrar instance.
  static WindowClassRegistrar *GetInstance()
  {
    if (!instance_)
    {
      instance_ = new WindowClassRegistrar();
    }
    return instance_;
  }

  // Returns the name of the window class, registering the class if it hasn't
  // previously been registered.
  const wchar_t *GetWindowClass();

  // Unregisters the window class. Should only be called if there are no
  // instances of the window.
  void UnregisterWindowClass();

private:
  WindowClassRegistrar() = default;

  static WindowClassRegistrar *instance_;

  bool class_registered_ = false;
};

WindowClassRegistrar *WindowClassRegistrar::instance_ = nullptr;

const wchar_t *WindowClassRegistrar::GetWindowClass()
{
  if (!class_registered_)
  {
    WNDCLASS window_class{};
    window_class.hCursor = LoadCursor(nullptr, IDC_ARROW);
    window_class.lpszClassName = kWindowClassName;
    window_class.style = CS_HREDRAW | CS_VREDRAW;
    window_class.cbClsExtra = 0;
    window_class.cbWndExtra = 0;
    window_class.hInstance = GetModuleHandle(nullptr);
    window_class.hIcon =
        LoadIcon(window_class.hInstance, MAKEINTRESOURCE(IDI_APP_ICON));
    window_class.hbrBackground = 0;
    window_class.lpszMenuName = nullptr;
    window_class.lpfnWndProc = Win32Window::WndProc;
    RegisterClass(&window_class);
    class_registered_ = true;
  }
  return kWindowClassName;
}

void WindowClassRegistrar::UnregisterWindowClass()
{
  UnregisterClass(kWindowClassName, nullptr);
  class_registered_ = false;
}

Win32Window::Win32Window()
{
  ++g_active_window_count;
}

Win32Window::~Win32Window()
{
  --g_active_window_count;
  Destroy();
}

bool Win32Window::Create(const std::wstring &title,
                         const Point &origin,
                         const Size &size,
                         bool activate_existing)
{

  if (activate_existing && SendAppLinkToInstance(title))
  {
    return false;
  }
  Destroy();

  const wchar_t *window_class =
      WindowClassRegistrar::GetInstance()->GetWindowClass();

  const POINT target_point = {static_cast<LONG>(origin.x),
                              static_cast<LONG>(origin.y)};
  HMONITOR monitor = MonitorFromPoint(target_point, MONITOR_DEFAULTTONEAREST);
  UINT dpi = FlutterDesktopGetDpiForMonitor(monitor);
  double scale_factor = dpi / 96.0;
  last_dpi_ = dpi;
  pending_display_sync_ = false;
  display_sync_scheduled_ = false;
  in_size_move_ = false;
  is_minimized_ = false;
  is_reconciling_ = false;

  HWND window = CreateWindow(
      window_class, title.c_str(), WS_OVERLAPPEDWINDOW,
      Scale(origin.x, scale_factor), Scale(origin.y, scale_factor),
      Scale(size.width, scale_factor), Scale(size.height, scale_factor),
      nullptr, nullptr, GetModuleHandle(nullptr), this);

  if (!window)
  {
    return false;
  }

  UpdateTheme(window);

  return OnCreate();
}

bool Win32Window::Show()
{
  return ShowWindow(window_handle_, SW_SHOWNORMAL);
}

bool Win32Window::SendAppLinkToInstance(const std::wstring &title)
{
  // Find our exact window
  HWND hwnd = ::FindWindow(kWindowClassName, title.c_str());

  if (hwnd)
  {
    // Dispatch new link to current window
    SendAppLink(hwnd);

    // (Optional) Restore our window to front in same state
    WINDOWPLACEMENT place = {sizeof(WINDOWPLACEMENT)};
    GetWindowPlacement(hwnd, &place);

    switch (place.showCmd)
    {
    case SW_SHOWMAXIMIZED:
      ShowWindow(hwnd, SW_SHOWMAXIMIZED);
      break;
    case SW_SHOWMINIMIZED:
      ShowWindow(hwnd, SW_RESTORE);
      break;
    default:
      ShowWindow(hwnd, SW_NORMAL);
      break;
    }

    SetWindowPos(hwnd, HWND_TOP, 0, 0, 0, 0, SWP_SHOWWINDOW | SWP_NOSIZE | SWP_NOMOVE);
    SetForegroundWindow(hwnd);

    // Window has been found, don't create another one.
    return true;
  }

  return false;
}

// static
LRESULT CALLBACK Win32Window::WndProc(HWND const window,
                                      UINT const message,
                                      WPARAM const wparam,
                                      LPARAM const lparam) noexcept
{
  if (message == WM_NCCREATE)
  {
    auto window_struct = reinterpret_cast<CREATESTRUCT *>(lparam);
    SetWindowLongPtr(window, GWLP_USERDATA,
                     reinterpret_cast<LONG_PTR>(window_struct->lpCreateParams));

    auto that = static_cast<Win32Window *>(window_struct->lpCreateParams);
    EnableFullDpiSupportIfAvailable(window);
    that->window_handle_ = window;
  }
  else if (Win32Window *that = GetThisFromHandle(window))
  {
    return that->MessageHandler(window, message, wparam, lparam);
  }

  return DefWindowProc(window, message, wparam, lparam);
}

LRESULT
Win32Window::MessageHandler(HWND hwnd,
                            UINT const message,
                            WPARAM const wparam,
                            LPARAM const lparam) noexcept
{
  switch (message)
  {
  case WM_DESTROY:
    window_handle_ = nullptr;
    Destroy();
    if (quit_on_close_)
    {
      PostQuitMessage(0);
    }
    return 0;

  case WM_ENTERSIZEMOVE:
    in_size_move_ = true;
    break;

  case WM_EXITSIZEMOVE:
    in_size_move_ = false;
    if (pending_display_sync_)
    {
      ScheduleDisplaySync();
    }
    break;

  case WM_DISPLAYCHANGE:
    pending_display_sync_ = true;
    if (IsWindowVisible(hwnd) && !IsIconic(hwnd) && !in_size_move_)
    {
      ScheduleDisplaySync();
    }
    break;

  case WM_DPICHANGED:
  {
    const UINT new_dpi = LOWORD(wparam);
    if (IsIconic(hwnd))
    {
      // Minimized windows have no normal rect to resize; sync on restore.
      pending_display_sync_ = true;
      return 0;
    }

    auto newRectSize = reinterpret_cast<RECT *>(lparam);
    LONG newWidth = newRectSize->right - newRectSize->left;
    LONG newHeight = newRectSize->bottom - newRectSize->top;

    SetWindowPos(hwnd, nullptr, newRectSize->left, newRectSize->top, newWidth,
                 newHeight, SWP_NOZORDER | SWP_NOACTIVATE);
    if (new_dpi > 0)
    {
      last_dpi_ = new_dpi;
    }
    if (IsWindowVisible(hwnd))
    {
      ScheduleDisplaySync();
    }
    else
    {
      // Defer child view metrics and work-area clamping until shown.
      pending_display_sync_ = true;
    }

    return 0;
  }

  case WM_SHOWWINDOW:
    if (wparam == TRUE)
    {
      HMONITOR monitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
      const UINT dpi = monitor ? FlutterDesktopGetDpiForMonitor(monitor) : 0;
      if (pending_display_sync_ ||
          (dpi > 0 && last_dpi_ > 0 && dpi != last_dpi_))
      {
        pending_display_sync_ = true;
        ScheduleDisplaySync();
      }
    }
    break;

  case WM_SIZE:
  {
    if (wparam == SIZE_MINIMIZED)
    {
      is_minimized_ = true;
      return 0;
    }

    const bool restored_from_minimized = is_minimized_;
    is_minimized_ = false;

    RECT rect = GetClientArea();
    if (child_content_ != nullptr)
    {
      // Size and position the child window.
      MoveWindow(child_content_, rect.left, rect.top, rect.right - rect.left,
                 rect.bottom - rect.top, TRUE);
    }

    if (restored_from_minimized)
    {
      HMONITOR monitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
      const UINT dpi = monitor ? FlutterDesktopGetDpiForMonitor(monitor) : 0;
      if (pending_display_sync_ ||
          (dpi > 0 && last_dpi_ > 0 && dpi != last_dpi_))
      {
        pending_display_sync_ = true;
        ScheduleDisplaySync();
      }
    }
    return 0;
  }

  case WM_ACTIVATE:
    if (child_content_ != nullptr)
    {
      SetFocus(child_content_);
    }
    return 0;

  case WM_DWMCOLORIZATIONCOLORCHANGED:
    UpdateTheme(hwnd);
    return 0;

  case WM_POWERBROADCAST:
    if (wparam == PBT_APMRESUMESUSPEND ||
        wparam == PBT_APMRESUMEAUTOMATIC ||
        wparam == PBT_APMRESUMECRITICAL)
    {
      pending_display_sync_ = true;
      if (IsWindowVisible(hwnd) && !IsIconic(hwnd))
      {
        ScheduleDisplaySync();
      }
    }
    return TRUE;

  case kWmSyncDisplayMetrics:
    display_sync_scheduled_ = false;
    ReconcileWindowToMonitor();
    return 0;

  }

  return DefWindowProc(hwnd, message, wparam, lparam);
}

void Win32Window::Destroy()
{
  OnDestroy();

  if (window_handle_)
  {
    DestroyWindow(window_handle_);
    window_handle_ = nullptr;
  }
  last_dpi_ = 0;
  pending_display_sync_ = false;
  display_sync_scheduled_ = false;
  in_size_move_ = false;
  is_minimized_ = false;
  is_reconciling_ = false;
  if (g_active_window_count == 0)
  {
    WindowClassRegistrar::GetInstance()->UnregisterWindowClass();
  }
}

Win32Window *Win32Window::GetThisFromHandle(HWND const window) noexcept
{
  return reinterpret_cast<Win32Window *>(
      GetWindowLongPtr(window, GWLP_USERDATA));
}

void Win32Window::SetChildContent(HWND content)
{
  child_content_ = content;
  SetParent(content, window_handle_);
  RECT frame = GetClientArea();

  MoveWindow(content, frame.left, frame.top, frame.right - frame.left,
             frame.bottom - frame.top, true);

  SetFocus(child_content_);
}

RECT Win32Window::GetClientArea()
{
  RECT frame;
  GetClientRect(window_handle_, &frame);
  return frame;
}

HWND Win32Window::GetHandle()
{
  return window_handle_;
}

void Win32Window::SetQuitOnClose(bool quit_on_close)
{
  quit_on_close_ = quit_on_close;
}

bool Win32Window::OnCreate()
{
  // No-op; provided for subclasses.
  return true;
}

void Win32Window::ScheduleDisplaySync()
{
  if (!window_handle_ || display_sync_scheduled_)
  {
    return;
  }
  display_sync_scheduled_ = true;
  if (!PostMessage(window_handle_, kWmSyncDisplayMetrics, 0, 0))
  {
    display_sync_scheduled_ = false;
  }
}

void Win32Window::ReconcileWindowToMonitor()
{
  if (is_reconciling_ || !window_handle_)
  {
    return;
  }
  if (!IsWindowVisible(window_handle_) || IsIconic(window_handle_))
  {
    pending_display_sync_ = true;
    return;
  }

  struct ScopedReset
  {
    bool &flag;
    ~ScopedReset() { flag = false; }
  };

  is_reconciling_ = true;
  ScopedReset reset{is_reconciling_};

  HMONITOR monitor = MonitorFromWindow(window_handle_, MONITOR_DEFAULTTONEAREST);
  MONITORINFO mi{};
  mi.cbSize = sizeof(mi);
  const bool has_monitor_info =
      monitor != nullptr && GetMonitorInfo(monitor, &mi) != 0;
  const UINT monitor_dpi =
      monitor != nullptr ? FlutterDesktopGetDpiForMonitor(monitor) : 0;

  const bool should_reconcile_geometry = pending_display_sync_ && !in_size_move_;
  if (!in_size_move_)
  {
    pending_display_sync_ = false;
  }

  if (should_reconcile_geometry && has_monitor_info)
  {
    if (IsZoomed(window_handle_))
    {
      SetWindowPos(window_handle_, nullptr, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE |
                       SWP_FRAMECHANGED);
      if (monitor_dpi > 0)
      {
        last_dpi_ = monitor_dpi;
      }
    }
    else
    {
      RECT rect{};
      if (GetWindowRect(window_handle_, &rect))
      {
        const LONG cur_w = rect.right - rect.left;
        const LONG cur_h = rect.bottom - rect.top;

        LONG inset_left = 0;
        LONG inset_top = 0;
        LONG inset_right = 0;
        LONG inset_bottom = 0;
        RECT visible_rect{};
        if (SUCCEEDED(DwmGetWindowAttribute(
                window_handle_, DWMWA_EXTENDED_FRAME_BOUNDS, &visible_rect,
                sizeof(visible_rect))) &&
            visible_rect.right > visible_rect.left &&
            visible_rect.bottom > visible_rect.top)
        {
          inset_left = (std::max)(0L, visible_rect.left - rect.left);
          inset_top = (std::max)(0L, visible_rect.top - rect.top);
          inset_right = (std::max)(0L, rect.right - visible_rect.right);
          inset_bottom = (std::max)(0L, rect.bottom - visible_rect.bottom);
        }

        const LONG vis_w = (std::max)(1L, cur_w - inset_left - inset_right);
        const LONG vis_h = (std::max)(1L, cur_h - inset_top - inset_bottom);
        const LONG vis_x = rect.left + inset_left;
        const LONG vis_y = rect.top + inset_top;

        const RECT &work = mi.rcWork;
        const LONG work_w = (std::max)(1L, work.right - work.left);
        const LONG work_h = (std::max)(1L, work.bottom - work.top);
        const LONG clamped_vis_w = (std::clamp)(vis_w, 1L, work_w);
        const LONG clamped_vis_h = (std::clamp)(vis_h, 1L, work_h);
        const LONG clamped_vis_x = (std::clamp)(
            vis_x, work.left, (std::max)(work.left, work.right - clamped_vis_w));
        const LONG clamped_vis_y = (std::clamp)(
            vis_y, work.top, (std::max)(work.top, work.bottom - clamped_vis_h));

        const LONG new_x = clamped_vis_x - inset_left;
        const LONG new_y = clamped_vis_y - inset_top;
        const LONG new_w = clamped_vis_w + inset_left + inset_right;
        const LONG new_h = clamped_vis_h + inset_top + inset_bottom;

        if (monitor_dpi > 0)
        {
          last_dpi_ = monitor_dpi;
        }
        if (new_x != rect.left || new_y != rect.top || new_w != cur_w ||
            new_h != cur_h)
        {
          SetWindowPos(window_handle_, nullptr, static_cast<int>(new_x),
                       static_cast<int>(new_y), static_cast<int>(new_w),
                       static_cast<int>(new_h),
                       SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED);
        }
      }
    }
  }
  else if (monitor_dpi > 0)
  {
    last_dpi_ = monitor_dpi;
  }

  SyncChildViewMetrics();
}

void Win32Window::SyncChildViewMetrics()
{
  if (!window_handle_ || !child_content_ || !IsWindowVisible(window_handle_) ||
      IsIconic(window_handle_))
  {
    return;
  }

  RECT rect = GetClientArea();
  const LONG width = rect.right - rect.left;
  const LONG height = rect.bottom - rect.top;
  if (width <= 0 || height <= 0)
  {
    return;
  }

  SendMessage(child_content_, kWmDpiChangedBeforeParent, 0, 0);

  RECT child_rect{};
  GetClientRect(child_content_, &child_rect);
  if ((child_rect.right - child_rect.left) != width ||
      (child_rect.bottom - child_rect.top) != height)
  {
    MoveWindow(child_content_, static_cast<int>(rect.left),
               static_cast<int>(rect.top), static_cast<int>(width),
               static_cast<int>(height), TRUE);
  }

  SendMessage(child_content_, WM_SIZE,
              IsZoomed(window_handle_) ? SIZE_MAXIMIZED : SIZE_RESTORED,
              MAKELPARAM(width, height));

  OnDisplayMetricsSynced();
}

void Win32Window::OnDestroy()
{
  // No-op; provided for subclasses.
}

void Win32Window::OnDisplayMetricsSynced()
{
  // No-op; provided for subclasses.
}

void Win32Window::UpdateTheme(HWND const window)
{
  DWORD light_mode;
  DWORD light_mode_size = sizeof(light_mode);
  LSTATUS result = RegGetValue(HKEY_CURRENT_USER, kGetPreferredBrightnessRegKey,
                               kGetPreferredBrightnessRegValue,
                               RRF_RT_REG_DWORD, nullptr, &light_mode,
                               &light_mode_size);

  if (result == ERROR_SUCCESS)
  {
    BOOL enable_dark_mode = light_mode == 0;
    DwmSetWindowAttribute(window, DWMWA_USE_IMMERSIVE_DARK_MODE,
                          &enable_dark_mode, sizeof(enable_dark_mode));
  }
}