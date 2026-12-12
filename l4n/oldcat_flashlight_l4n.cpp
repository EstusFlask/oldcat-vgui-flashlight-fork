#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <locale>
#include <optional>
#include <sstream>
#include <string>

#include <windows.h>
#undef CreateEvent

#include "l4n_plugin.h"
#include "cdll_int.h"
#include "filesystem.h"
#include "icvar.h"
#include "igameevents.h"
#include "tier1/convar.h"

namespace
{
struct Setting
{
    const char* name;
    double defaultValue;
    double lower;
    double upper;
};

// Keep these ranges and defaults in sync with oldcat_flashlight_settings.nut.
constexpr std::array settings{
    Setting{"r_flashlightconstant", 0.25, 0, 1},
    Setting{"cl_max_shadow_renderable_dist", 0, 0, 3000},
    Setting{"r_flashlightfov", 100, 1, 179},
    Setting{"r_flashlightfar", 950, 750, 3000},
};

constexpr auto addonResource = "resource/ui/l4d360ui/oldcat_flashlight_read_missing.res";
constexpr auto saveRequest = "oldcat_flashlight_save";
constexpr auto nativeSaveActive = "oldcat_flashlight_l4n_active";
constexpr auto configName = "oldcat_flashlight.cfg";
constexpr auto menuProfileName = "oldcat_flashlight_profile.res";
constexpr UINT tickInterval = 50;
constexpr ULONGLONG loadDelay = 250;

using Values = std::array<double, settings.size()>;
using Variables = std::array<ConVar*, settings.size()>;
namespace fs = std::filesystem;

template<class Interface>
Interface* FindInterface(const wchar_t* module, const char* version)
{
    const HMODULE handle = GetModuleHandleW(module);
    if (!handle)
        return nullptr;
    const auto factory = reinterpret_cast<CreateInterfaceFn>(GetProcAddress(handle, "CreateInterface"));
    return factory ? static_cast<Interface*>(factory(version, nullptr)) : nullptr;
}

fs::path GetProfileDirectory()
{
    std::wstring path(32768, L'\0');
    const auto length = GetModuleFileNameW(nullptr, path.data(), static_cast<DWORD>(path.size()));
    if (!length || length >= path.size())
        return {};
    path.resize(length);
    return fs::path(path).parent_path() / "left4dead2" / "ems";
}

bool WriteFile(const fs::path& path, const std::string& contents)
{
    std::error_code error;
    fs::create_directories(path.parent_path(), error);
    if (error)
        return false;

    // Replace only after the entire new file has been written and closed.
    auto temporary = path;
    temporary += L"." + std::to_wstring(GetCurrentProcessId()) + L".tmp";
    std::ofstream stream(temporary, std::ios::binary | std::ios::trunc);
    stream << contents;
    stream.close();
    if (stream && MoveFileExW(temporary.c_str(), path.c_str(), MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH))
        return true;

    fs::remove(temporary, error);
    return false;
}

bool SaveConfig(const fs::path& path, const Values& values)
{
    std::ostringstream contents;
    contents.imbue(std::locale::classic());
    contents << "// Oldcat flashlight settings\n" << std::fixed << std::setprecision(6);
    for (std::size_t i = 0; i < settings.size(); ++i)
        contents << settings[i].name << ' ' << values[i] << '\n';
    return WriteFile(path, contents.str());
}

std::optional<Values> ReadConfig(const fs::path& path)
{
    Values values{};
    for (std::size_t i = 0; i < settings.size(); ++i)
        values[i] = settings[i].defaultValue;

    std::ifstream file(path, std::ios::binary);
    if (!file)
    {
        std::error_code error;
        if (fs::exists(path, error) || error || !SaveConfig(path, values))
            return std::nullopt;
        return values;
    }

    std::string line;
    while (std::getline(file, line))
    {
        if (line.compare(0, 3, "\xef\xbb\xbf") == 0)
            line.erase(0, 3);
        const auto end = std::min(line.find("//"), line.find('\0'));
        if (end != std::string::npos)
            line.resize(end);

        std::istringstream input(line);
        input.imbue(std::locale::classic());
        std::string name;
        std::string extra;
        double value;
        if (!(input >> name >> value) || (input >> extra) || !std::isfinite(value))
            continue;

        for (std::size_t i = 0; i < settings.size(); ++i)
        {
            const auto& setting = settings[i];
            if (name == setting.name)
                values[i] = std::clamp(value, setting.lower, setting.upper);
        }
    }
    return file.bad() ? std::nullopt : std::optional{values};
}

void WriteSlider(std::ostream& output, const std::string& field, const char* convar, double lower, double upper)
{
    output << "\t\"" << field << "\"\n\t{\n"
           << "\t\t\"ControlName\" \"SliderControl\"\n"
           << "\t\t\"fieldName\" \"" << field << "\"\n"
           << "\t\t\"visible\" \"0\"\n\t\t\"enabled\" \"0\"\n"
           << "\t\t\"wide\" \"1\"\n\t\t\"tall\" \"1\"\n"
           << "\t\t\"minValue\" \"" << lower << "\"\n\t\t\"maxValue\" \"" << upper << "\"\n"
           << "\t\t\"stepSize\" \"0.01\"\n\t\t\"conCommand\" \"" << convar << "\"\n\t}\n";
}

bool SaveMenuProfile(const fs::path& path, const Values& values)
{
    std::ostringstream resource;
    resource.imbue(std::locale::classic());
    resource << "\"OldcatFlashlightProfile\"\n{\n" << std::fixed << std::setprecision(6);
    for (std::size_t i = 0; i < settings.size(); ++i)
    {
        const auto& setting = settings[i];
        const double value = values[i];
        const auto number = std::to_string(i);
        WriteSlider(resource, "OldcatCeiling" + number, setting.name, std::min(setting.lower, value - 0.01), value);
        WriteSlider(resource, "OldcatFloor" + number, setting.name, value, std::max(setting.upper, value + 0.01));
    }

    resource << "\t\"FlashlightProfileValues\"\n\t{\n"
             << "\t\t\"labelText\" \"存档（亮度 / 阴影 / 角度 / 射程）  " << std::defaultfloat
             << values[0] << " / " << values[1] << " / " << values[2] << " / " << values[3]
             << "\"\n\t}\n}\n";
    return WriteFile(path, resource.str());
}

class OldcatFlashlight final : public IL4NPlugin, public IGameEventListener2
{
public:
    const char* GetName() override { return "Oldcat Flashlight"; }
    const char* GetVersion() override { return "1.0.0"; }

    void OnGameLaunch() override
    {
        // L4N invokes this on the game thread. Dispatch through that thread's
        // Windows message loop so engine interfaces are never used by a worker.
        if (!timer_)
            timer_ = SetTimer(nullptr, 0, tickInterval, Tick);
    }

    void FireGameEvent(IGameEvent*) override { BeginLoad(); }
    int GetEventDebugID() override { return EVENT_DEBUG_ID_INIT; }

private:
    static void CALLBACK Tick(HWND, UINT, UINT_PTR, DWORD);

    bool ConnectInterfaces()
    {
        if (!engine_)
            engine_ = FindInterface<IVEngineClient>(L"engine.dll", VENGINE_CLIENT_INTERFACE_VERSION);
        if (!cvars_)
            cvars_ = FindInterface<ICvar>(L"vstdlib.dll", CVAR_INTERFACE_VERSION);
        if (!files_)
            files_ = FindInterface<IFileSystem>(L"filesystem_stdio.dll", FILESYSTEM_INTERFACE_VERSION);
        if (!engine_ || !cvars_ || !files_)
            return false;

        if (!listening_)
        {
            auto* events = FindInterface<IGameEventManager2>(L"engine.dll", INTERFACEVERSION_GAMEEVENTSMANAGER2);
            if (events)
            {
                // These events also identify a new load when the map name stays the same.
                const bool spawn = events->AddListener(this, "server_spawn", false);
                const bool newMap = events->AddListener(this, "game_newmap", false);
                listening_ = spawn || newMap;
            }
        }
        return true;
    }

    void BeginLoad()
    {
        readyAt_ = 0;
        applied_ = false;
    }

    void OnTick()
    {
        if (!ConnectInterfaces())
            return;

        if (!engine_->IsConnected() || !engine_->IsInGame() || engine_->IsDrawingLoadingImage())
        {
            BeginLoad();
            return;
        }

        const auto now = GetTickCount64();
        if (!readyAt_)
        {
            if (!files_->FileExists(addonResource, "GAME"))
                return;

            readyAt_ = now + loadDelay;
            engine_->ClientCmd("setinfo oldcat_flashlight_save 0");
            engine_->ClientCmd("setinfo oldcat_flashlight_l4n_active 1");
        }

        if (!applied_)
        {
            if (now < readyAt_)
                return;
            const auto variables = FindSettings();
            if (!variables)
                return;

            applied_ = true;
            ApplyProfile(*variables);
        }

        auto* request = cvars_->FindVar(saveRequest);
        if (!request || request->GetFloat() <= 0.0f)
            return;

        // The VGUI slider emits a fractional value. Use the float setter too,
        // since the integer half of a request below 1 is already zero.
        static_cast<IConVar*>(request)->SetValue(0.0f);
        const auto variables = FindSettings();
        if (variables && SaveProfile(*variables))
        {
            Report("Saved local flashlight settings.");
            engine_->ClientCmd("playgamesound VGUI_button.release");
        }
        else
        {
            Report("Could not save local flashlight settings. Check the ems directory.");
            engine_->ClientCmd("playgamesound ScavengeSB.RoundTimeIncrement");
        }
    }

    std::optional<Variables> FindSettings() const
    {
        Variables variables{};
        for (std::size_t i = 0; i < settings.size(); ++i)
        {
            variables[i] = cvars_->FindVar(settings[i].name);
            if (!variables[i])
                return std::nullopt;
        }
        return variables;
    }

    void ApplyProfile(const Variables& variables)
    {
        const auto values = directory_.empty() ? std::nullopt : ReadConfig(directory_ / configName);
        if (!values)
        {
            Report("Could not read or initialize the local flashlight profile.");
            return;
        }

        for (std::size_t i = 0; i < settings.size(); ++i)
            static_cast<IConVar*>(variables[i])->SetValue(static_cast<float>((*values)[i]));

        Report("Applied local flashlight settings.");
        UpdateMenuProfile(*values);
    }

    bool SaveProfile(const Variables& variables) const
    {
        if (directory_.empty())
            return false;

        Values values{};
        for (std::size_t i = 0; i < settings.size(); ++i)
        {
            const double value = variables[i]->GetFloat();
            if (!std::isfinite(value))
                return false;
            values[i] = std::clamp(value, settings[i].lower, settings[i].upper);
        }

        if (!SaveConfig(directory_ / configName, values))
            return false;
        UpdateMenuProfile(values);
        return true;
    }

    void UpdateMenuProfile(const Values& values) const
    {
        if (!SaveMenuProfile(directory_ / menuProfileName, values))
            Report("Could not update the manual Read menu's local resource.");
    }

    static void Report(const char* message)
    {
        using Print = void (__cdecl*)(const char*, ...);
        const auto logging = GetModuleHandleW(L"tier0.dll");
        const auto print = logging ? reinterpret_cast<Print>(GetProcAddress(logging, "Msg")) : nullptr;
        if (print)
            print("[Oldcat Flashlight] %s\n", message);
    }

    const fs::path directory_ = GetProfileDirectory();
    IVEngineClient* engine_ = nullptr;
    ICvar* cvars_ = nullptr;
    IFileSystem* files_ = nullptr;
    UINT_PTR timer_ = 0;
    ULONGLONG readyAt_ = 0;
    bool applied_ = false;
    bool listening_ = false;
};

OldcatFlashlight plugin;

void CALLBACK OldcatFlashlight::Tick(HWND, UINT, UINT_PTR timer, DWORD)
{
    try
    {
        plugin.OnTick();
    }
    catch (...)
    {
        KillTimer(nullptr, timer);
        plugin.Report("Stopped after an unexpected error.");
        if (auto* flag = plugin.cvars_ ? plugin.cvars_->FindVar(nativeSaveActive) : nullptr)
            static_cast<IConVar*>(flag)->SetValue(0);
    }
}
}

extern "C" __declspec(dllexport) IL4NPlugin* GetL4NPluginInstance()
{
    return &plugin;
}
