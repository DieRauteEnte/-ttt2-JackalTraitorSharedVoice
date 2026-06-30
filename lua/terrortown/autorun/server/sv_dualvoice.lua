hook.Add("TTT2CanHearVoiceChat", "TTT2_DualTeamVoice", function(listener, talker, isTeam)
    if not IsValid(listener) or not IsValid(talker) then
        print("Invalid!")
        return 
    end

    -- Use default system, if it is global voice chat
    if not isTeam then
        print("Not in team chat")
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
            print(listener:Nick(), "(traitor or jackal) hears the sidekick (prev. traitor)", talker:Nick())
            return true, false
        end
    end   

    -- Also make sure that sidekick can hear old traitor chat
    if listenerTeam == TEAM_JACKAL and listener.oldTeam then
        if talkerTeam == talker.oldTeam or talkerTeam == TEAM_JACKAL then
            print(listener:Nick(), "(sidekick, prev. traitor) hears the jackal/traitor", talker:Nick())
            return true, false
        end
    end

    -- In other cases, return nothing -> old system decides
end)

hook.Add("TTT2UpdateTeam", "DualVoice_TrackOldTeam", function(ply, oldTeam, newTeam)
    if oldTeam ~= TEAM_INNOCENT then
        ply.oldTeam = oldTeam
        print(ply:Nick(), "was switched teams!")
    end
end)

hook.Add("TTT2PreBeginRound", "DualVoice_ResetOldTeam", function()
    for _, ply in ipairs(player.GetAll()) do
        ply.oldTeam = nil
        print(ply:Nick(), "'s old team status was reset!")
    end
end)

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

function SendRoleVoiceState(speaker)
    local rf = GetTeamMemberFilter(speaker, true)
    print("(Old) Sending voice state to", #rf, "players")
    for _, p in ipairs(rf) do
        print(" -> ", p:Nick())
    end

    rf = AddOldVoiceTeamMembers(speaker, rf)

    print("Sending voice state to", #rf, "players")
    for _, p in ipairs(rf) do
        print(" -> ", p:Nick())
    end

    net.Start("TTT_RoleVoiceState")
    net.WriteUInt(speaker:EntIndex() - 1, 7)
    net.WriteBit(speaker[speaker:GetTeam() .. "_gvoice"])

    if rf then
        net.Send(rf)
    else
        net.Broadcast()
    end
end

