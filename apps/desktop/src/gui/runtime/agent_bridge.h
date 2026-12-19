// MuratusDesk: ajan (Muratus Fare) erisimi.
// MuratusDesk penceresinden baglanilan cihaz, kullanicinin ust cubukta sectigi yetkiyle
// (Kapali / Izle / Kontrol) ajanin kayitli cihaz defterine otomatik eklenir. Sifre disari
// yalnizca bir borunun stdin ucundan gider; node araci onu sistem anahtarligina (keyring)
// yazar. Hicbir dosyaya duz yazi sifre konmaz.
#pragma once

#include <string>

#if defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>

#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <thread>

#include <nlohmann/json.hpp>

namespace crossdesk::agent_bridge {

enum class Access { Off = 0, Observe = 1, Control = 2 };

inline std::wstring EnvW(const wchar_t* name) {
  wchar_t buffer[2048];
  const DWORD n = GetEnvironmentVariableW(name, buffer, 2048);
  if (n == 0 || n >= 2048) return L"";
  return std::wstring(buffer, n);
}

inline std::filesystem::path StateFile() {
  auto base = EnvW(L"LOCALAPPDATA");
  if (base.empty()) return {};
  return std::filesystem::path(base) / L"MuratusDesk" / L"ajan-erisim.txt";
}

// Varsayilan: Kontrol (mu-ra: ajanin bagli cihazda tam erisimi olsun). Ust cubuktan Izle/Kapali secilebilir.
inline Access Load() {
  try {
    const auto file = StateFile();
    if (file.empty()) return Access::Control;
    std::ifstream in(file);
    std::string word;
    in >> word;
    if (word == "observe") return Access::Observe;
    if (word == "off") return Access::Off;
  } catch (...) {
  }
  return Access::Control;
}

inline const char* Word(Access access) {
  return access == Access::Control ? "control" : access == Access::Observe ? "observe" : "off";
}

inline bool Save(Access access) {
  try {
    const auto file = StateFile();
    if (file.empty()) return false;
    std::filesystem::create_directories(file.parent_path());
    std::ofstream out(file, std::ios::trunc);
    out << Word(access) << "\n";
    return static_cast<bool>(out);
  } catch (...) {
    return false;
  }
}

inline std::wstring NodeExe() {
  wchar_t found[MAX_PATH];
  if (SearchPathW(nullptr, L"node.exe", nullptr, MAX_PATH, found, nullptr) > 0) return found;
  const std::wstring fallback = L"C:\\Program Files\\nodejs\\node.exe";
  if (std::filesystem::exists(fallback)) return fallback;
  return L"";
}

// node main.js <args>; stdin_data varsa boruyla yazilir. 40 sn icinde bitmezse birakilir.
inline bool RunTool(const std::wstring& args, const std::string& stdin_data) {
  const auto profile = EnvW(L"USERPROFILE");
  if (profile.empty()) return false;
  const std::filesystem::path script = std::filesystem::path(profile) / L"muratusdesk-panel" / L"dist" / L"main.js";
  const std::filesystem::path config = std::filesystem::path(profile) / L"crossdesk-mcp-config";
  const auto node = NodeExe();
  if (node.empty() || !std::filesystem::exists(script)) return false;

  std::wstring command = L"\"" + node + L"\" \"" + script.wstring() + L"\" " + args +
                         L" --config-dir \"" + config.wstring() + L"\"";

  SECURITY_ATTRIBUTES sa{sizeof(sa), nullptr, TRUE};
  HANDLE read_end = nullptr, write_end = nullptr;
  if (!CreatePipe(&read_end, &write_end, &sa, 0)) return false;
  SetHandleInformation(write_end, HANDLE_FLAG_INHERIT, 0);
  HANDLE nul = CreateFileW(L"NUL", GENERIC_WRITE, FILE_SHARE_WRITE | FILE_SHARE_READ, &sa, OPEN_EXISTING, 0, nullptr);

  STARTUPINFOW si{};
  si.cb = sizeof(si);
  si.dwFlags = STARTF_USESTDHANDLES;
  si.hStdInput = read_end;
  si.hStdOutput = nul;
  si.hStdError = nul;
  PROCESS_INFORMATION pi{};
  std::wstring mutable_command = command;
  const BOOL ok = CreateProcessW(nullptr, mutable_command.data(), nullptr, nullptr, TRUE,
                                 CREATE_NO_WINDOW, nullptr, nullptr, &si, &pi);
  CloseHandle(read_end);
  if (nul != INVALID_HANDLE_VALUE) CloseHandle(nul);
  if (!ok) {
    CloseHandle(write_end);
    return false;
  }
  if (!stdin_data.empty()) {
    DWORD written = 0;
    WriteFile(write_end, stdin_data.data(), static_cast<DWORD>(stdin_data.size()), &written, nullptr);
  }
  CloseHandle(write_end);
  const DWORD wait = WaitForSingleObject(pi.hProcess, 40000);
  DWORD code = 1;
  if (wait == WAIT_OBJECT_0) GetExitCodeProcess(pi.hProcess, &code);
  CloseHandle(pi.hThread);
  CloseHandle(pi.hProcess);
  return wait == WAIT_OBJECT_0 && code == 0;
}

// Baglanti kuruldugunda cagrilir. Yetki Kapali ise hicbir sey yapmaz.
inline void RegisterAsync(const std::string& id, const std::string& password, const std::string& server,
                          int port, const std::string& name) {
  const Access access = Load();
  if (access == Access::Off) return;
  if (id.size() != 9 || id.find_first_not_of("0123456789") != std::string::npos || password.empty()) return;
  nlohmann::json message = {{"device_id", id},   {"server", server},      {"port", port},
                            {"name", name},      {"mode", Word(access)}, {"password", password}};
  std::string line = message.dump(-1, ' ', false, nlohmann::json::error_handler_t::replace) + "\n";
  std::thread([line = std::move(line)]() mutable {
    RunTool(L"register", line);
    std::fill(line.begin(), line.end(), '\0');
  }).detach();
}

// Ust cubuktaki secim degisince kayitli cihazlarin yetkisini gunceller.
inline void ApplyAccessAsync(Access access) {
  std::thread([access] {
    const std::wstring mode = access == Access::Control ? L"control" : access == Access::Observe ? L"observe" : L"off";
    RunTool(L"set-access --mode " + mode, "");
  }).detach();
}

}  // namespace crossdesk::agent_bridge

#else
namespace crossdesk::agent_bridge {
enum class Access { Off = 0, Observe = 1, Control = 2 };
inline Access Load() { return Access::Off; }
inline bool Save(Access) { return false; }
inline void RegisterAsync(const std::string&, const std::string&, const std::string&, int, const std::string&) {}
inline void ApplyAccessAsync(Access) {}
}  // namespace crossdesk::agent_bridge
#endif
