-- Scourgestone turn-in
-- Talk to an Argent Dawn officer and every Scourgestone turn-in you have
-- enough stones for is handed in, one after another. Hold Shift at the NPC
-- to pause. Quest and gossip calls used here are not protected, so there is
-- nothing to defer in combat.
-- Events: GOSSIP_SHOW, QUEST_GREETING, QUEST_DETAIL, QUEST_PROGRESS, QUEST_COMPLETE
-- SavedVariables: ForeverScourgestoneDB.enabled, ForeverScourgestoneDB.verbose
-- Slash: /scourge [on|off|status|quiet|changelog]

local _, ns = ...

-- English name is the fallback until the client has cached the item.
local STONES = {
    { item = 12840, name = "Minion's Scourgestone",    need = 20 },
    { item = 12841, name = "Invader's Scourgestone",   need = 10 },
    { item = 12843, name = "Corruptor's Scourgestone", need = 1  },
}

-- How long to skip a turn-in the game says isn't completable, so we don't
-- bounce in and out of the quest window.
local BLOCK_SECONDS = 30
local blocked = {}

local function ItemName(stone)
    return C_Item.GetItemNameByID(stone.item) or stone.name
end

local function Count(stone)
    return C_Item.GetItemCount(stone.item) or 0
end

-- Returns the STONES entry whose item name appears in a quest title
-- ("Minion's Scourgestones"), or nil. Checks localized and English names.
local function StoneForTitle(title)
    if type(title) ~= "string" then return nil end
    local t = title:lower()
    for _, s in ipairs(STONES) do
        if t:find(ItemName(s):lower(), 1, true) or t:find(s.name:lower(), 1, true) then
            return s
        end
    end
end

local function CanTurnIn(title)
    local s = StoneForTitle(title)
    if not s then return false end
    local t = blocked[title]
    if t and GetTime() - t < BLOCK_SECONDS then return false end
    return Count(s) >= s.need
end

local function Paused()
    return not ns.db.enabled or IsShiftKeyDown()
end

-- Title of the quest open in the quest frame, if it is a Scourgestone one.
local function CurrentStoneQuest()
    local title = GetTitleText()
    if StoneForTitle(title) then return title end
end

-- NPC windows: pick the next turn-in we can afford.

local function HandleGossip()
    if Paused() then return end
    for _, q in ipairs(C_GossipInfo.GetActiveQuests()) do
        if CanTurnIn(q.title) then
            C_GossipInfo.SelectActiveQuest(q.questID)
            return
        end
    end
    for _, q in ipairs(C_GossipInfo.GetAvailableQuests()) do
        if CanTurnIn(q.title) then
            C_GossipInfo.SelectAvailableQuest(q.questID)
            return
        end
    end
end

-- Quest-greeting window: NPCs that only offer quests, with no gossip text.
local function HandleGreeting()
    if Paused() then return end
    for i = 1, GetNumActiveQuests() do
        if CanTurnIn(GetActiveTitle(i)) then
            SelectActiveQuest(i)
            return
        end
    end
    for i = 1, GetNumAvailableQuests() do
        if CanTurnIn(GetAvailableTitle(i)) then
            SelectAvailableQuest(i)
            return
        end
    end
end

-- Quest frame steps: accept if asked, hand in, take the reward.

local function HandleDetail()
    if Paused() then return end
    if CurrentStoneQuest() then AcceptQuest() end
end

local function HandleProgress()
    if Paused() then return end
    local title = CurrentStoneQuest()
    if not title then return end
    if IsQuestCompletable() then
        CompleteQuest()
    else
        blocked[title] = GetTime()
        ns.Print("not enough stones for " .. title .. ", skipping.")
    end
end

local function HandleComplete()
    if Paused() then return end
    local title = CurrentStoneQuest()
    if not title then return end
    local choices = GetNumQuestChoices()
    if choices > 1 then
        ns.Print("pick a reward for " .. title .. " yourself.")
        return
    end
    GetQuestReward(choices) -- 0 = no choice, 1 = the only choice
    if ns.db.verbose then
        local s = StoneForTitle(title)
        -- The bag count updates a moment after the hand-in.
        C_Timer.After(0.5, function()
            ns.Print(("turned in %s (%d left)"):format(ItemName(s), Count(s)))
        end)
    end
end

-- The quest frames finish setting up after the event fires, so act a tick later.
local function Later(fn)
    return function() C_Timer.After(0.05, fn) end
end

ns.On("GOSSIP_SHOW", Later(HandleGossip))
ns.On("QUEST_GREETING", Later(HandleGreeting))
ns.On("QUEST_DETAIL", Later(HandleDetail))
ns.On("QUEST_PROGRESS", Later(HandleProgress))
ns.On("QUEST_COMPLETE", Later(HandleComplete))

-- Ask the client to cache the item names so localized titles match.
for _, s in ipairs(STONES) do ItemName(s) end

SLASH_FOREVERSCOURGESTONE1 = "/scourge"
SlashCmdList.FOREVERSCOURGESTONE = function(msg)
    msg = msg:lower():match("^%s*(.-)%s*$")
    local db = ns.db
    if msg == "on" then
        db.enabled = true
    elseif msg == "off" then
        db.enabled = false
    elseif msg == "quiet" then
        db.verbose = not db.verbose
        ns.Print("turn-in messages " .. (db.verbose and "on" or "off"))
        return
    elseif msg == "status" then
        ns.Print("auto turn-in is " .. (db.enabled and "ON" or "OFF"))
        for _, s in ipairs(STONES) do
            ns.Print(("  %s: %d (needs %d)"):format(ItemName(s), Count(s), s.need))
        end
        return
    elseif msg == "changelog" then
        ns.PrintChangelog()
        return
    else
        db.enabled = not db.enabled
    end
    ns.Print("auto turn-in " .. (db.enabled and "ON" or "OFF") .. " (hold Shift to pause at an NPC)")
end
