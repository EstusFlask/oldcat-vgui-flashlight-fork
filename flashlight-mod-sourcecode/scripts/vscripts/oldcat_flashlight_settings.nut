if ("OldcatFlashlightSettings" in getroottable())
    return;

::OldcatFlashlightSettings <- {
    configFile = "oldcat_flashlight.cfg",
    menuProfileFile = "oldcat_flashlight_profile.res",
    saveRequest = "oldcat_flashlight_save",
    menuControlsInitialized = false,
    requestsInProgress = {},
    actionListener = null,
    // All modes in the original mod's gamemodes.txt used these defaults.
    settings = [
        { name = "r_flashlightconstant", defaultValue = 0.25, minValue = 0.0, maxValue = 1.0 },
        { name = "cl_max_shadow_renderable_dist", defaultValue = 0.0, minValue = 0.0, maxValue = 3000.0 },
        { name = "r_flashlightfov", defaultValue = 100.0, minValue = 1.0, maxValue = 179.0 },
        { name = "r_flashlightfar", defaultValue = 950.0, minValue = 750.0, maxValue = 3000.0 }
    ],
    decimal = regexp("^[-+]?([0-9]+([.][0-9]*)?|[.][0-9]+)$"),

    function Defaults() {
        local values = {};
        foreach (setting in settings)
            values[setting.name] <- setting.defaultValue;
        return values;
    },

    function LimitValue(value, setting) {
        if (value < setting.minValue)
            return setting.minValue;
        if (value > setting.maxValue)
            return setting.maxValue;
        return value;
    },

    function WriteConfig(values) {
        local contents = "// Oldcat flashlight settings\n";
        foreach (setting in settings)
            contents += format("%s %.6f\n", setting.name, values[setting.name]);
        StringToFile(configFile, contents);
        return FileToString(configFile) == contents;
    },

    function ProfileSlider(field, convar, lower, upper) {
        return format(
            "\t\"%s\"\n\t{\n\t\t\"ControlName\" \"SliderControl\"\n\t\t\"fieldName\" \"%s\"\n"
            + "\t\t\"visible\" \"0\"\n\t\t\"enabled\" \"0\"\n\t\t\"wide\" \"1\"\n\t\t\"tall\" \"1\"\n"
            + "\t\t\"minValue\" \"%.6f\"\n\t\t\"maxValue\" \"%.6f\"\n\t\t\"stepSize\" \"0.01\"\n"
            + "\t\t\"conCommand\" \"%s\"\n\t}\n",
            field, field, lower, upper, convar
        );
    },

    function WriteMenuProfile(values) {
        local resource = "\"OldcatFlashlightProfile\"\n{\n";
        local summary = "";
        foreach (index, setting in settings) {
            local target = LimitValue(values[setting.name], setting);
            if (index > 0)
                summary += " / ";
            summary += format("%.6g", target);
            // The first control caps the current value and the second raises it to the saved value.
            local lower = setting.minValue < target - 0.01 ? setting.minValue : target - 0.01;
            local upper = setting.maxValue > target + 0.01 ? setting.maxValue : target + 0.01;
            resource += ProfileSlider(format("OldcatCeiling%d", index), setting.name, lower, target);
            resource += ProfileSlider(format("OldcatFloor%d", index), setting.name, target, upper);
        }
        resource += format(
            "\t\"FlashlightProfileValues\"\n\t{\n\t\t\"labelText\" \"存档（亮度 / 阴影 / 角度 / 射程）  %s\"\n\t}\n",
            summary
        );
        resource += "}\n";
        if (FileToString(menuProfileFile) == resource)
            return;

        StringToFile(menuProfileFile, resource);
        if (FileToString(menuProfileFile) != resource)
            printl("[Oldcat Flashlight] Could not update ems/" + menuProfileFile);
    },

    function Load() {
        local contents = FileToString(configFile);
        local values = Defaults();
        if (contents == null) {
            if (!WriteConfig(values))
                printl("[Oldcat Flashlight] Could not create ems/" + configFile);
        } else {
            foreach (line in split(contents, "\n")) {
                local comment = line.find("//");
                if (comment != null)
                    line = line.slice(0, comment);
                local fields = split(line, " \t\r");
                if (fields.len() == 2 && fields[0] in values && decimal.match(fields[1]))
                    values[fields[0]] = fields[1].tofloat();
            }
        }
        Apply(values);
        WriteMenuProfile(values);
    },

    function Apply(values) {
        foreach (setting in settings)
            Convars.SetValue(setting.name, LimitValue(values[setting.name], setting));
    },

    function Save() {
        local values = {};
        foreach (setting in settings) {
            local value = Convars.GetFloat(setting.name);
            if (value == null)
                return false;
            values[setting.name] <- LimitValue(value, setting);
        }
        if (!WriteConfig(values))
            return false;

        WriteMenuProfile(values);
        return true;
    },

    function HasMenuRequest(name, player) {
        local value = Convars.GetClientConvarValue(name, player.GetEntityIndex());
        if (value == null || value == "")
            return false;
        local request = Convars.GetFloat(name);
        return request != null && request > 0.0;
    },

    function TakeMenuRequest(name, player) {
        if (!HasMenuRequest(name, player)) {
            if (name in requestsInProgress)
                delete requestsInProgress[name];
            return false;
        }
        if (name in requestsInProgress)
            return false;

        requestsInProgress[name] <- true;
        SendToConsole("setinfo " + name + " 0");
        return true;
    },

    function HandleMenuActions() {
        local player = Director.IsSinglePlayerGame() ? PlayerInstanceFromIndex(1) : GetListenServerHost();
        if (player == null)
            return;

        if (Convars.GetClientConvarValue("oldcat_flashlight_l4n_active", player.GetEntityIndex()) == "1")
            return;

        if (!menuControlsInitialized) {
            SendToConsole("setinfo " + saveRequest + " 0");
            menuControlsInitialized = true;
            return;
        }

        if (!TakeMenuRequest(saveRequest, player))
            return;

        local saved = Save();
        local message = saved ? "手电筒设置已写入 CFG。" : "手电筒设置保存失败，请检查 ems 目录的写入权限。";
        ClientPrint(player, 3, message);
        // Refresh the sliders after saving and clearing the request.
        SendToConsole("ui_reloadscheme");
        SendToConsole(saved ? "playgamesound VGUI_button.release" : "playgamesound ScavengeSB.RoundTimeIncrement");
    },

    function StartActionListener() {
        if (actionListener != null && actionListener.IsValid())
            return;

        // The listen server and its local GameUI share this client cvar.
        actionListener = SpawnEntityFromTable("info_target", {});
        if (actionListener == null || !actionListener.ValidateScriptScope())
            return;
        actionListener.GetScriptScope().CheckOldcatFlashlightAction <- function() {
            ::OldcatFlashlightSettings.HandleMenuActions();
            return 0.05;
        };
        AddThinkToEnt(actionListener, "CheckOldcatFlashlightAction");
    },

    function OnGameEvent_round_start_post_nav(event) {
        Load();
        StartActionListener();
    }
};

OldcatFlashlightSettings.Load();
OldcatFlashlightSettings.StartActionListener();
__CollectEventCallbacks(OldcatFlashlightSettings, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
