#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>

#define SYNC_KEY "oldcat_flashlight_sync"
#define TOKEN_LENGTH 24

char g_ReadyToken[MAXPLAYERS + 1][TOKEN_LENGTH + 1];

public Plugin myinfo =
{
    name = "Oldcat Flashlight Sync",
    author = "Oldcat Flashlight contributors",
    description = "Notifies opted-in clients to apply their local flashlight profile",
    version = "1.0.0"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int maxlen)
{
    if (GetEngineVersion() == Engine_Left4Dead2)
        return APLRes_Success;

    strcopy(error, maxlen, "This plugin requires Left 4 Dead 2.");
    return APLRes_SilentFailure;
}

public void OnMapStart()
{
    for (int client = 1; client <= MaxClients; client++)
        g_ReadyToken[client][0] = '\0';
}

public void OnClientDisconnect(int client)
{
    g_ReadyToken[client][0] = '\0';
}

public void OnClientSettingsChanged(int client)
{
    if (!IsClientInGame(client) || IsFakeClient(client))
        return;

    char token[TOKEN_LENGTH + 2];
    if (!GetClientInfo(client, SYNC_KEY, token, sizeof(token)) || !IsReadyToken(token))
        return;

    if (StrEqual(token, g_ReadyToken[client]))
        return;

    strcopy(g_ReadyToken[client], sizeof(g_ReadyToken[]), token);
    PrintToConsole(client, "OLDCAT_FLASHLIGHT_LOAD %s", token);
}

bool IsReadyToken(const char[] token)
{
    if (strlen(token) != TOKEN_LENGTH)
        return false;

    for (int i = 0; i < TOKEN_LENGTH; i++)
    {
        if (!IsCharNumeric(token[i]) && (token[i] < 'a' || token[i] > 'f'))
            return false;
    }
    return true;
}
