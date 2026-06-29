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
    if talker:GetSubRole() == ROLE_SIDEKICK and talker.was_traitor_before then
        if listenerTeam == TEAM_TRAITOR or listenerTeam == TEAM_JACKAL then
            print(listener:Nick(), "(traitor or jackal) hears the sidekick (prev. traitor)", talker:Nick())
            return true, false
        end
    end

    -- Also make sure that sidekick can hear old traitor chat
    if listener:GetSubRole() == ROLE_SIDEKICK and listener.was_traitor_before then
        if talkerTeam == TEAM_TRAITOR or talkerTeam == TEAM_JACKAL then
            print(listener:Nick(), "(sidekick, prev. traitor) hears the jackal/traitor", talker:Nick())
            return true, false
        end
    end

    -- In other cases, return nothing -> old system decides
end)

hook.Add("TTT2UpdateBaserole", "DualVoice_TrackOldTraitors", function(ply, oldRole, newRole)
    if oldRole == ROLE_TRAITOR then
        ply.was_traitor_before = true
        ply:SetNWBool("WasTraitorBefore", true)
        print(ply:Nick(), "was traitor but switched sides!")
    end
end)

hook.Add("TTT2PreBeginRound", "DualVoice_ResetOldTraitors", function()
    for _, ply in ipairs(player.GetAll()) do
        ply.was_traitor_before = false
        ply:SetNWBool("WasTraitorBefore", false)
        print(ply:Nick(), "'s old traitor status was reset!")
    end
end)