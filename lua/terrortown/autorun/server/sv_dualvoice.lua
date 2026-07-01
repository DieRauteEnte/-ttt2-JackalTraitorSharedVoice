------------------------------------------------------------------------------
-- MAIN FIX                                                                 --
-- For allowing previous teammates to communicate with eachother            --
------------------------------------------------------------------------------
hook.Add("TTT2CanHearVoiceChat", "TTT2_DualTeamVoice", function(listener, talker, isTeam)
    if not IsValid(listener) or not IsValid(talker) then
        return 
    end

    -- Use default system, if it is global voice chat
    if not isTeam then
        return
    end

    -- Use default system if talker is spectator (already dead). No idea if talking in team voice is even possible when dead
    if talker:IsSpec() then
        return
    end

    local listenerTeam = listener:GetTeam()
    local talkerTeam = talker:GetTeam()

    -- Make sure that sidekick can talk to old traitor voice chat and new jackal chat
    if talkerTeam == TEAM_JACKAL and talker.oldTeam then
        if listenerTeam == talker.oldTeam or listenerTeam == TEAM_JACKAL then
            return true, false
        end
    end   

    -- Also make sure that sidekick can hear old traitor chat
    if listenerTeam == TEAM_JACKAL and listener.oldTeam then
        if talkerTeam == listener.oldTeam or talkerTeam == TEAM_JACKAL then
            return true, false
        end
    end

    -- In other cases, return nothing -> old system decides
end)

hook.Add("TTT2UpdateTeam", "DualVoice_TrackOldTeam", function(ply, oldTeam, newTeam)
    if oldTeam ~= TEAM_INNOCENT then
        ply.oldTeam = oldTeam
    end
end)

hook.Add("TTT2PreBeginRound", "DualVoice_ResetOldTeam", function()
    for _, ply in ipairs(player.GetAll()) do
        ply.oldTeam = nil
    end
end)

----------------------------------------------------------------------------------
-- TEAM VOICE CHAT UI                                                           --
-- Makes sure that previous teammates see the right team color in voice chat    --
----------------------------------------------------------------------------------
local function AddOldVoiceTeamMembers(speaker, recipients)
    local oldTeam = speaker.oldTeam

    if not oldTeam then
        return recipients
    end

    local alreadyAdded = {}

    for _, ply in ipairs(recipients) do
        alreadyAdded[ply] = true
    end

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then
            continue
        end

        if not ply:IsTerror() then
            continue
        end

        if ply:GetTeam() ~= oldTeam then
            continue
        end

        if alreadyAdded[ply] then
            continue
        end

        recipients[#recipients + 1] = ply
        alreadyAdded[ply] = true
    end

    return recipients
end


-- Overrides the original `GetTeamMemberFilter` function used for voice mode updates.
-- This is required because the main function `SendRoleVoiceState` is local and cannot be overridden from outside the module.
--
-- This replaces behavior from base TTT2 and may break if upstream changes how voice mode recipients are handled in future versions.
-- The implementation is intentionally somewhat hacky due to the limitations imposed by the original local function.
local oldGetTeamMemberFilter = GetTeamMemberFilter
function GetTeamMemberFilter(ply, aliveOnly)
    local recipients = oldGetTeamMemberFilter(ply, aliveOnly)

    -- We only change how the function works if we called this function from inside sv_voice.lua.
    -- This is done because even though `GetTeamMemberFilter` is only used in sv_voice.lua, other addons may use this function.
    local info = debug.getinfo(2)
    if info and string.find(info.short_src, "sv_voice.lua") then
        return AddOldVoiceTeamMembers(ply, recipients)
    end

    return recipients
end