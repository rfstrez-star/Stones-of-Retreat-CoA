-- Pierres de retraite : détection (personnage et compte) et commandes.
local ADDON, ns = ...
local L, C = ns.L, ns.C

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff35d0a5[" .. L("PREFIX") .. "]|r " .. C(msg))
end
local Print = ns.Print

local db, charKey
ns.spellNames = {} -- nom exact du sort appris, par pierre

------------------------------------------------------------------------
-- CoA_FR ne doit pas retraduire nos fenêtres : nos textes sont déjà dans
-- la langue choisie (sinon le mode anglais s'affichait en français).
------------------------------------------------------------------------
local function ProtegerDeCoAFR()
    local fr = _G.CoAFR
    if type(fr) ~= "table" or type(fr.SorteDeCadre) ~= "function" or fr.pierresRetraite then return end
    fr.pierresRetraite = true
    local original = fr.SorteDeCadre
    fr.SorteDeCadre = function(cadre, ...)
        local nom = cadre and cadre.GetName and cadre:GetName()
        if type(nom) == "string" and nom:find("^PierresRetraite") then return "exclu" end
        return original(cadre, ...)
    end
end
ProtegerDeCoAFR()

------------------------------------------------------------------------
-- Index des pierres par nom (dans toutes les langues, en minuscules)
------------------------------------------------------------------------
local byName = {}
local ALIASES = { ["ghost walker post"] = "Ghost Walker's Post", ["refuge pointe"] = "Refuge Point" }
local function Index(p)
    byName[strlower(p.en)] = p
    byName[strlower(p.fr)] = p
    for _, noms in pairs(ns.NOMS) do
        local nom = noms[p.en]
        if nom then byName[strlower(nom[1])] = p end
    end
end
for _, p in ipairs(ns.PIERRES) do Index(p) end
for alias, en in pairs(ALIASES) do byName[alias] = byName[strlower(en)] end

local function PlaceFromName(name)
    if not name then return nil end
    local low = strlower(strtrim(name))
    for _, l in ipairs(ns.LANGUES) do
        local debut = strlower(l[3])
        if low:sub(1, #debut) == debut then return strtrim(name:sub(#debut + 1)) end
    end
end

-- Nom d'objet -> pierre. Une pierre absente de la liste y est ajoutée.
-- « Stockade (Stormwind) » = « Stockade » : on essaie aussi sans la parenthèse.
local function Lookup(place)
    local low = strlower(place)
    return byName[low] or byName[(low:gsub("%s*%b()%s*$", ""))]
end

local function StoneFromName(name)
    local place = PlaceFromName(name)
    if not place then return nil end
    local p = Lookup(place)
    if not p then
        p = { en = place, fr = place, fac = "n", extra = true }
        table.insert(ns.PIERRES, p)
        Index(p)
        db.extra[place] = true
        Print(string.format(L("NEW_STONE"), place))
    end
    return p
end

function ns.Place(p, lang)
    lang = lang or ns.Lang()
    if lang == "fr" then return p.fr end
    local noms = ns.NOMS[lang]
    return noms and noms[p.en] and noms[p.en][1] or p.en
end

function ns.Dest(p)
    local lang = ns.Lang()
    if lang == "fr" then return p.dest_fr end
    local noms = ns.NOMS[lang]
    return noms and noms[p.en] and noms[p.en][2] or p.dest_en
end

function ns.FullName(p)
    return string.format(L("STONE"), ns.Place(p))
end

function ns.ItemID(p)
    return p.id or db.ids[p.en]
end

------------------------------------------------------------------------
-- Sources d'information
------------------------------------------------------------------------
-- Collection cosmétique du compte (Ascension).
local function InCollection(p)
    local id = ns.ItemID(p)
    local api = _G.C_VanityCollection
    if not id or type(api) ~= "table" or type(api.IsCollectionItemOwned) ~= "function" then return nil end
    local ok, owned = pcall(api.IsCollectionItemOwned, id)
    if not ok then return nil end
    return owned and true or false
end

-- Sort appris par le personnage quand il utilise la pierre.
local function KnownSpell(p)
    if p.sort then
        if type(IsSpellKnown) == "function" then
            local ok, known = pcall(IsSpellKnown, p.sort)
            if ok and known then return true end
        end
        local name = GetSpellInfo(p.sort)
        if name and GetSpellInfo(name) then return true end
    end
    for _, name in ipairs(p.noms or {}) do
        if GetSpellInfo(name) then return true end
    end
    for _, l in ipairs(ns.LANGUES) do
        if GetSpellInfo(l[3] .. ns.Place(p, l[1])) then return true end
    end
    return false
end

-- Apprend les numéros d'objet manquants auprès de la collection (si le client le permet).
local function LearnFromCollection()
    local api = _G.C_VanityCollection
    if type(api) ~= "table" or type(api.QueryItems) ~= "function" then return end
    for _, search in ipairs({ "Stone of Retreat", "Pierre de retraite" }) do
        local ok, result = pcall(api.QueryItems, search, 0, 0, 1, 0, 200)
        local items = ok and type(result) == "table" and (result.items or result) or nil
        if type(items) == "table" then
            for _, item in pairs(items) do
                if type(item) == "table" then
                    local id = item.itemid or item.itemID
                    local p = id and StoneFromName(item.name or GetItemInfo(id))
                    if p and not p.id then db.ids[p.en] = id end
                end
            end
        end
    end
end

------------------------------------------------------------------------
-- Analyse
------------------------------------------------------------------------
local bankOpen = false

function ns.Scan(verbose)
    if not db then return end
    local bags = { 0, 1, 2, 3, 4 }
    if bankOpen then
        bags[#bags + 1] = -1
        for b = 5, 11 do bags[#bags + 1] = b end
    end

    local counts = {}
    for _, bag in ipairs(bags) do
        for slot = 1, (GetContainerNumSlots(bag) or 0) do
            local link = GetContainerItemLink(bag, slot)
            if link then
                local p = StoneFromName(link:match("%[(.-)%]"))
                if p then
                    local id = tonumber(link:match("item:(%d+)"))
                    if id and not p.id then db.ids[p.en] = id end
                    local _, n = GetContainerItemInfo(bag, slot)
                    counts[p.en] = (counts[p.en] or 0) + (n or 1)
                end
            end
        end
    end

    -- Pierres apprises : on lit le grimoire (le nom du sort peut différer de la liste).
    local learned = {}
    if GetNumSpellTabs and GetSpellTabInfo and GetSpellName then
        for t = 1, GetNumSpellTabs() do
            local _, _, offset, num = GetSpellTabInfo(t)
            for i = (offset or 0) + 1, (offset or 0) + (num or 0) do
                local spell = GetSpellName(i, BOOKTYPE_SPELL or "spell")
                local p = StoneFromName(spell)
                if p then learned[p.en] = true; ns.spellNames[p.en] = spell end
            end
        end
    end

    local mine = {}
    for _, p in ipairs(ns.PIERRES) do
        local n = counts[p.en] or 0
        local id = ns.ItemID(p)
        if id then n = math.max(n, GetItemCount(id, true) or 0) end
        if n > 0 then
            mine[p.en] = n
        elseif learned[p.en] or KnownSpell(p) then
            mine[p.en] = -1 -- apprise
        end
        local coll = InCollection(p)
        if coll then db.account[p.en] = true end
        -- possédée par un personnage = forcément dans la collection du compte
        if mine[p.en] then db.account[p.en] = true end
    end
    db.chars[charKey].stones = mine

    if verbose then
        local onChar, onAccount, total = ns.Counts(true)
        Print(string.format(L("SCANNED"), onChar, onAccount, total))
        if not bankOpen then Print(L("BANK_TIP")) end
    end
    if ns.Refresh then ns.Refresh() end
end

------------------------------------------------------------------------
-- Infos pour l'affichage
------------------------------------------------------------------------
-- "char" (sur le personnage), "account" (sur le compte seulement) ou nil.
-- Second retour : nombre dans les sacs (ou -1 si apprise).
function ns.State(p)
    if not db then return nil end
    local n = db.chars[charKey].stones[p.en]
    if n then return "char", n end
    if db.account[p.en] or ns.OwnedBy(p)[1] then return "account" end
    return nil
end

-- Autres personnages du compte qui l'ont.
function ns.OwnedBy(p)
    local list = {}
    for key, c in pairs(db.chars) do
        if key ~= charKey and c.stones and c.stones[p.en] then list[#list + 1] = c.name or key end
    end
    table.sort(list)
    return list
end

function ns.PlayerFaction()
    local f = UnitFactionGroup("player")
    return f == "Alliance" and "a" or f == "Horde" and "h" or nil
end

function ns.Usable(p)
    local mine = ns.PlayerFaction()
    return p.fac == "n" or not mine or p.fac == mine
end

-- Nombre de pierres sur le personnage, sur le compte (personnage compris) et au total,
-- sans celles des extensions pas encore ouvertes.
function ns.Counts(onlyUsable)
    local onChar, onAccount, total = 0, 0, 0
    for _, p in ipairs(ns.PIERRES) do
        if not p.bientot and (not onlyUsable or ns.Usable(p)) then
            total = total + 1
            local s = ns.State(p)
            if s == "char" then onChar = onChar + 1 end
            if s then onAccount = onAccount + 1 end
        end
    end
    return onChar, onAccount, total
end

------------------------------------------------------------------------
-- Événements
------------------------------------------------------------------------
local ev = CreateFrame("Frame")
local pending = 0
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        PierresRetraiteDB = PierresRetraiteDB or {}
        db = PierresRetraiteDB
        ns.db = db
        db.chars = db.chars or {}
        db.ids = db.ids or {}
        db.extra = db.extra or {}
        db.account = db.account or {}
        local name, realm = UnitName("player"), GetRealmName()
        charKey = realm .. " - " .. name
        db.chars[charKey] = db.chars[charKey] or {}
        local c = db.chars[charKey]
        c.name, c.realm = name, realm
        c.class = select(2, UnitClass("player"))
        c.stones = c.stones or {}
        for place in pairs(db.extra) do
            if not Lookup(place) then
                local p = { en = place, fr = place, fac = "n", extra = true }
                table.insert(ns.PIERRES, p)
                Index(p)
            end
        end
        ProtegerDeCoAFR()
        if ns.OnLogin then ns.OnLogin() end
        for _, e in ipairs({ "BAG_UPDATE", "BANKFRAME_OPENED", "BANKFRAME_CLOSED",
                             "PLAYERBANKSLOTS_CHANGED", "LEARNED_SPELL_IN_TAB" }) do
            pcall(self.RegisterEvent, self, e)
        end
        pending = 3
        ns.learnPending = true
    elseif event == "BANKFRAME_OPENED" then
        bankOpen = true
        pending = 0.3
    elseif event == "BANKFRAME_CLOSED" then
        bankOpen = false
    else
        pending = 0.5 -- les BAG_UPDATE arrivent en rafale : on regroupe
    end
end)
ev:SetScript("OnUpdate", function(self, elapsed)
    if pending > 0 then
        pending = pending - elapsed
        if pending <= 0 then
            if ns.learnPending then ns.learnPending = false; LearnFromCollection() end
            ns.Scan()
        end
    end
end)

------------------------------------------------------------------------
-- Commandes
------------------------------------------------------------------------
SLASH_PIERRESRETRAITE1, SLASH_PIERRESRETRAITE2, SLASH_PIERRESRETRAITE3 = "/pierres", "/pdr", "/retraite"
SlashCmdList.PIERRESRETRAITE = function(msg)
    local cmd, arg = (msg or ""):match("^(%S*)%s*(.-)$")
    cmd = strlower(cmd or "")
    if cmd == "" then
        ns.Toggle()
    elseif cmd == "info" then
        ns.Scan()
        local onChar, onAccount, total = ns.Counts(true)
        Print(L("MY_FACTION") .. (ns.Lang() == "fr" and " : " or ": ") .. string.format(L("SUMMARY2"), onChar, onAccount, total))
    elseif cmd == "manquantes" or cmd == "missing" then
        for _, p in ipairs(ns.PIERRES) do
            local s = ns.State(p)
            if ns.Usable(p) and not p.bientot and s ~= "char" then
                DEFAULT_CHAT_FRAME:AddMessage("  " .. C(ns.FullName(p), s and "ffd100" or "ff5555")
                    .. (s and C("  (" .. L("ON_ACCOUNT") .. ")", "a0a0a0") or ""))
            end
        end
    elseif cmd == "scan" then
        LearnFromCollection()
        ns.Scan(true)
    elseif cmd == "lang" or cmd == "langue" or cmd == "language" then
        local auto = strlower(arg or "") == "auto"
        local lang = ns.CodeLangue(arg)
        if auto or lang then
            db.lang = not auto and lang or nil
            Print(L("LANG_SET"))
            if ns.Refresh then ns.Refresh() end
        else
            local codes = {}
            for _, l in ipairs(ns.LANGUES) do codes[#codes + 1] = l[1] end
            codes[#codes + 1] = "auto"
            Print(string.format(L("LANG_USAGE"), table.concat(codes, " / ")))
        end
    elseif cmd == "minimap" then
        db.minimapHidden = not db.minimapHidden
        ns.ApplyMinimap()
        Print(db.minimapHidden and L("MM_HIDDEN") or L("MM_SHOWN"))
    elseif cmd == "debug" then
        local filtre = strlower(arg or "")
        for _, p in ipairs(ns.PIERRES) do
            local id = ns.ItemID(p)
            local bags = id and GetItemCount(id, true) or 0
            local coll = InCollection(p)
            local show = filtre ~= "" and (strlower(p.en):find(filtre, 1, true) or strlower(ns.Place(p)):find(filtre, 1, true))
            if show or (filtre == "" and (bags > 0 or coll or KnownSpell(p))) then
                Print(string.format(L("DEBUG"), p.en, tostring(id), bags, tostring(KnownSpell(p)), tostring(coll)))
            end
        end
    else
        for _, line in ipairs(L("HELP")) do Print(line) end
    end
end
