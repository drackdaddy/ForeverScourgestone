-- Changelog
-- In-game copy of CHANGELOG.md, shown with /scourge changelog.
-- Events: none
-- SavedVariables: none

local _, ns = ...

-- Newest first. Keep in step with CHANGELOG.md.
local CHANGELOG = {
    {
        version = "1.0.1",
        date = "2026-12-26",
        lines = {
            "Turn-ins now work in every game language. Before, clients in languages such as German and French didn't recognize the Scourgestone quests.",
            "More reliable alongside other quest addons, such as Leatrix Plus with Automate quests on.",
            "Turn-ins no longer stop early when your bags are slow to update after a hand-in.",
        },
    },
    {
        version = "1.0.0",
        date = "2026-12-21",
        lines = {
            "First release for World of Warcraft: Forever.",
            "Talk to an Argent Dawn officer to hand in every Minion's, Invader's and Corruptor's Scourgestone turn-in you have enough stones for.",
            "Hold Shift while talking to the officer to pause it.",
            "/scourge toggles it, /scourge status shows your stone counts, /scourge quiet hides turn-in messages, /scourge changelog shows this list.",
        },
    },
}

function ns.PrintChangelog()
    for _, entry in ipairs(CHANGELOG) do
        ns.Print(("|cffffd100%s|r (%s)"):format(entry.version, entry.date))
        for _, line in ipairs(entry.lines) do
            ns.Print("  - " .. line)
        end
    end
end
