-- Scourgestone turn-in
-- Talk to an Argent Dawn officer and every Scourgestone turn-in you have
-- enough stones for is handed in, one after another. Hold Shift at the NPC
-- to pause. Quest and gossip calls used here are not protected, so there is
-- nothing to defer in combat.
-- Events: GOSSIP_SHOW, QUEST_GREETING, QUEST_DETAIL, QUEST_PROGRESS, QUEST_COMPLETE
-- SavedVariables: ForeverScourgestoneDB.enabled, ForeverScourgestoneDB.verbose
-- Slash: /scourge [on|off|status|quiet|changelog]

local _, ns = ...

-- need: stones per turn-in. quests: the turn-in's quest ID at each officer.
-- name: English fallback until the client has cached the item.
local STONES = {
    { item = 12840, name = "Minion's Scourgestone",    need = 20, quests = { 5402, 5408, 5510 } },
    { item = 12841, name = "Invader's Scourgestone",   need = 10, quests = { 5403, 5407, 5509 } },
    { item = 12843, name = "Corruptor's Scourgestone", need = 1,  quests = { 5404, 5406, 5508 } },
}

-- Quest ID -> STONES entry. Matching by ID works in every client language;
-- localized quest titles often don't contain the item's name.
local STONE_BY_QUEST = {}
for _, s in ipairs(STONES) do
    for _, questID in ipairs(s.quests) do STONE_BY_QUEST[questID] = s end
end

-- How long to skip a turn-in the game says isn't completable, so we don't
-- bounce in and out of the quest window.
local BLOCK_SECONDS = 30
local blocked = {}

-- The NPC window can come back before the bags show a hand-in, so for a few
-- seconds after one, don't count more stones than should be left.
local SETTLE_SECONDS = 3
local handedIn = {} -- [stone] = { left = stones that should be left, time = GetTime() }

local function ItemName(stone)
    return C_Item.GetItemNameByID(stone.item) or stone.name
end

local function Count(stone)
    return C_Item.GetItemCount(stone.item)
end

-- Stones left to spend, allowing for a hand-in the bags don't show yet.
local function Spendable(stone)
    local h = handedIn[stone]
    if h and GetTime() - h.time < SETTLE_SECONDS then return min(Count(stone), h.left) end
    return Count(stone)
end

-- How many times questID can be handed in right now; 0 if it isn't a
-- Scourgestone turn-in or is being skipped.
local function TurnInsLeft(questID)
    local s = STONE_BY_QUEST[questID]
    if not s then return 0 end
    local t = blocked[s]
    if t and GetTime() - t < BLOCK_SECONDS then return 0 end
    return floor(Spendable(s) / s.need)
end

local function Paused()
    return not ns.db.enabled or IsShiftKeyDown()
end

-- STONES entry for the quest open in the quest frame, or nil.
local function CurrentStone()
    return STONE_BY_QUEST[GetQuestID()]
end

-- NPC windows: pick the turn-in with the most hand-ins left. The game
-- seems to close the window after a hand-in when only one kind of stone is
-- left, so use the kinds up evenly instead of finishing one before the next.

local function HandleGossip()
    if Paused() then return end
    local most, questID, Select = 0, nil, nil
    for _, q in ipairs(C_GossipInfo.GetActiveQuests()) do
        local left = TurnInsLeft(q.questID)
        if left > most then most, questID, Select = left, q.questID, C_GossipInfo.SelectActiveQuest end
    end
    for _, q in ipairs(C_GossipInfo.GetAvailableQuests()) do
        local left = TurnInsLeft(q.questID)
        if left > most then most, questID, Select = left, q.questID, C_GossipInfo.SelectAvailableQuest end
    end
    if Select then Select(questID) end
end

-- Quest-greeting window: NPCs that only offer quests, with no gossip text.
local function HandleGreeting()
    if Paused() then return end
    local most, index, Select = 0, nil, nil
    for i = 1, GetNumActiveQuests() do
        local left = TurnInsLeft(GetActiveQuestID(i))
        if left > most then most, index, Select = left, i, SelectActiveQuest end
    end
    for i = 1, GetNumAvailableQuests() do
        local _, _, _, _, questID = GetAvailableQuestInfo(i)
        local left = TurnInsLeft(questID)
        if left > most then most, index, Select = left, i, SelectAvailableQuest end
    end
    if Select then Select(index) end
end

-- Quest frame steps: accept if asked, hand in, take the reward.

local function HandleDetail()
    if Paused() then return end
    if CurrentStone() then AcceptQuest() end
end

local function HandleProgress()
    if Paused() then return end
    local s = CurrentStone()
    if not s then return end
    if IsQuestCompletable() then
        CompleteQuest()
    else
        blocked[s] = GetTime()
        ns.Print("not enough stones to turn in " .. ItemName(s) .. ", skipping.")
    end
end

local function HandleComplete()
    if Paused() then return end
    local s = CurrentStone()
    if not s then return end
    local choices = GetNumQuestChoices()
    if choices > 1 then
        ns.Print("pick a reward for " .. ItemName(s) .. " yourself.")
        return
    end
    handedIn[s] = { left = Spendable(s) - s.need, time = GetTime() }
    GetQuestReward(choices) -- 0 = no choice, 1 = the only choice
    if ns.db.verbose then
        -- The bag count updates a moment after the hand-in.
        C_Timer.After(0.5, function()
            ns.Print(("turned in %s (%d left)"):format(ItemName(s), Count(s)))
        end)
    end
end

-- Act during the event, not on a delay: another quest addon may already have
-- moved the window on to a different page by the time a delayed call runs.
ns.On("GOSSIP_SHOW", HandleGossip)
ns.On("QUEST_GREETING", HandleGreeting)
ns.On("QUEST_DETAIL", HandleDetail)
ns.On("QUEST_PROGRESS", HandleProgress)
ns.On("QUEST_COMPLETE", HandleComplete)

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
