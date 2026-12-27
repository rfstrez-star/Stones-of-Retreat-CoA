-- Fenêtre et bouton de la minimap, avec l'habillage commun « by Strez ».
local ADDON, ns = ...
local L, C = ns.L, ns.C
local S = StrezStyle
local ICONE = "Interface\\AddOns\\" .. ADDON .. "\\Media\\pierres"
local ROW_H, HEADER_H = 20, 34

local FACTION = {
    a = { key = "ALLIANCE", color = "4a9eff", icon = "Interface\\Icons\\inv_item_stonea" },
    h = { key = "HORDE",    color = "ff5a5a", icon = "Interface\\Icons\\inv_item_stoneh" },
    n = { key = "NEUTRAL",  color = "c8c8c8", icon = "Interface\\Icons\\inv_item_stonen" },
}

-- Groupe à part, en bas de liste : extensions pas encore ouvertes.
local GROUPE_BIENTOT = { key = "SOON", color = "c79bff" }

local filter = "all"

------------------------------------------------------------------------
-- Polices : celles du jeu, sauf en russe sur un client dont les polices
-- n'ont pas le cyrillique (celle fournie dans Media prend le relais).
------------------------------------------------------------------------
local CYRILLIQUE = "Interface\\AddOns\\" .. ADDON .. "\\Media\\DejaVuSansCondensed.ttf"
local polices = {}
for _, nom in ipairs({ "GameFontNormal", "GameFontNormalLarge", "GameFontHighlight", "GameFontHighlightSmall",
                       "GameTooltipHeaderText", "GameTooltipText" }) do
    local police = CreateFont("PierresRetraite" .. nom)
    police:SetFontObject(_G[nom])
    polices[nom] = police
end
-- Toujours en cyrillique : « Русский » doit rester lisible dans le menu des langues.
local policeLangues = CreateFont("PierresRetraitePoliceLangues")
policeLangues:SetFontObject(GameFontHighlightSmall)
policeLangues:SetFont(CYRILLIQUE, 11, "")

local function AppliquerPolices()
    local russe = ns.Lang() == "ru" and GetLocale() ~= "ruRU"
    for nom, police in pairs(polices) do
        local fichier, taille, options = _G[nom]:GetFont()
        police:SetFont(russe and CYRILLIQUE or fichier, taille, options)
    end
end
AppliquerPolices()

-- Infobulle à nous : CoA_FR traduit celles du jeu (GameTooltip), ce qui
-- remettait du français en mode anglais.
local tip = CreateFrame("GameTooltip", "PierresRetraiteTooltip", UIParent, "GameTooltipTemplate")
local function ShowTip()
    S.Fond(tip, 0.95) -- à chaque fois : le jeu remet ses couleurs quand l'infobulle se ferme
    for i = 1, tip:NumLines() do
        local police = i == 1 and polices.GameTooltipHeaderText or polices.GameTooltipText
        for _, cote in ipairs({ "Left", "Right" }) do
            local texte = _G["PierresRetraiteTooltipText" .. cote .. i]
            if texte then texte:SetFontObject(police) end
        end
    end
    tip:Show()
end
local STATE_COLOR = { char = "33ff33", account = "ffd100" }

------------------------------------------------------------------------
-- Fenêtre
------------------------------------------------------------------------
local win = CreateFrame("Frame", "PierresRetraiteFrame", UIParent)
win:SetWidth(380); win:SetHeight(480)
win:SetPoint("CENTER")
win:SetFrameStrata("DIALOG")
S.Fond(win)
S.Entete(win, HEADER_H)
win:SetMovable(true); win:EnableMouse(true); win:SetClampedToScreen(true)
win:RegisterForDrag("LeftButton")
win:SetScript("OnDragStart", function(self) self:StartMoving() end)
win:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    ns.db.pos = { p, rp, x, y }
end)
win:Hide()
tinsert(UISpecialFrames, "PierresRetraiteFrame") -- Échap ferme la fenêtre

local logo = win:CreateTexture(nil, "ARTWORK")
logo:SetTexture(ICONE)
logo:SetWidth(HEADER_H - 6); logo:SetHeight(HEADER_H - 6)
logo:SetPoint("TOPLEFT", 8, -4)

local title = win:CreateFontString(nil, "ARTWORK", "PierresRetraiteGameFontNormalLarge")
title:SetPoint("TOPLEFT", 44, -10)
title:SetTextColor(1, 1, 1)

local croix = CreateFrame("Button", "PierresRetraiteCroix", win, "UIPanelCloseButton")
S.Croix(croix)
croix:SetPoint("TOPRIGHT", -6, -6)
croix:SetScript("OnClick", function() win:Hide() end)

local summary = win:CreateFontString(nil, "ARTWORK", "PierresRetraiteGameFontHighlight")
summary:SetPoint("TOPLEFT", 14, -46)

local function MakeButton(width)
    local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    b:SetWidth(width); b:SetHeight(22)
    b:SetNormalFontObject(polices.GameFontNormal)
    b:SetHighlightFontObject(polices.GameFontHighlight)
    S.Bouton(b)
    return b
end

-- Filtres
local filterButtons = {}
local FILTERS = { { "all", "ALL" }, { "char", "F_CHAR" }, { "account", "F_ACCOUNT" }, { "missing", "F_MISSING" } }
for i, def in ipairs(FILTERS) do
    local b = MakeButton(86)
    b:SetPoint("TOPLEFT", 12 + (i - 1) * 89, -66)
    b:SetScript("OnClick", function() filter = def[1]; ns.Refresh() end)
    b.key = def[2]
    filterButtons[def[1]] = b
end

-- Seules les pierres utilisables par la faction du personnage sont listées.
local mineText = win:CreateFontString(nil, "ARTWORK", "PierresRetraiteGameFontHighlightSmall")
mineText:SetPoint("TOPLEFT", 14, -98)

-- Liste avec défilement : molette ou barre à droite
local DEFAULT_W, DEFAULT_H = 380, 480
local scroll = CreateFrame("ScrollFrame", "PierresRetraiteScroll", win)
scroll:SetPoint("TOPLEFT", 10, -120)
scroll:SetPoint("BOTTOMRIGHT", -24, 44)
local content = CreateFrame("Frame", nil, scroll)
content:SetWidth(DEFAULT_W - 34); content:SetHeight(ROW_H)
scroll:SetScrollChild(content)

local bar = CreateFrame("Slider", "PierresRetraiteScrollBar", win)
bar:SetOrientation("VERTICAL")
bar:SetWidth(8)
bar:SetPoint("TOPRIGHT", -10, -120)
bar:SetPoint("BOTTOMRIGHT", -10, 44)
local barBg = bar:CreateTexture(nil, "BACKGROUND")
barBg:SetTexture("Interface\\Buttons\\WHITE8X8")
barBg:SetVertexColor(S.ardoise[1], S.ardoise[2], S.ardoise[3], 1)
barBg:SetAllPoints()
local thumb = bar:CreateTexture(nil, "OVERLAY")
thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
thumb:SetVertexColor(S.jade[1], S.jade[2], S.jade[3], 0.9)
thumb:SetWidth(8); thumb:SetHeight(40)
bar:SetThumbTexture(thumb)
bar:SetMinMaxValues(0, 0)
bar:SetValueStep(1)
bar:SetValue(0)
bar:SetScript("OnValueChanged", function(self, value) scroll:SetVerticalScroll(value) end)

local function UpdateScrollBar()
    local maxScroll = math.max(0, content:GetHeight() - scroll:GetHeight())
    bar:SetMinMaxValues(0, maxScroll)
    -- taille du curseur proportionnelle à la partie visible
    local h = bar:GetHeight()
    if h and h > 0 and content:GetHeight() > 0 then
        thumb:SetHeight(math.max(20, h * math.min(1, scroll:GetHeight() / content:GetHeight())))
    end
    if bar:GetValue() > maxScroll then bar:SetValue(maxScroll) end
    if maxScroll > 0 then bar:Show() else bar:Hide(); bar:SetValue(0); scroll:SetVerticalScroll(0) end
end

scroll:EnableMouseWheel(true)
scroll:SetScript("OnMouseWheel", function(self, delta)
    bar:SetValue(bar:GetValue() - delta * ROW_H * 3)
end)
scroll:SetScript("OnSizeChanged", function(self, w)
    if w and w > 0 then content:SetWidth(w) end
    UpdateScrollBar()
end)

-- Fenêtre retaillable : poignée en bas à droite (clic droit = taille par défaut)
win:SetResizable(true)
win:SetMinResize(DEFAULT_W, 260)
win:SetMaxResize(900, 1200)
local grip = CreateFrame("Button", "PierresRetraiteGrip", win)
grip:SetWidth(16); grip:SetHeight(16)
grip:SetPoint("BOTTOMRIGHT", -3, 3)
grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
grip:RegisterForClicks("LeftButtonUp", "RightButtonUp")
grip:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" then win:StartSizing("BOTTOMRIGHT") end
end)
grip:SetScript("OnMouseUp", function(self, button)
    win:StopMovingOrSizing()
    if button == "RightButton" then
        win:SetWidth(DEFAULT_W); win:SetHeight(DEFAULT_H)
        ns.db.size = nil
    else
        ns.db.size = { win:GetWidth(), win:GetHeight() }
    end
    local p, _, rp, x, y = win:GetPoint()
    ns.db.pos = { p, rp, x, y }
    UpdateScrollBar()
end)
grip:SetScript("OnEnter", function(self)
    tip:SetOwner(self, "ANCHOR_RIGHT")
    tip:AddLine(C(L("TIP_RESIZE")))
    ShowTip()
end)
grip:SetScript("OnLeave", function() tip:Hide() end)

local sep = win:CreateTexture(nil, "ARTWORK")
sep:SetTexture("Interface\\Buttons\\WHITE8X8")
sep:SetVertexColor(S.trait[1], S.trait[2], S.trait[3], 1)
sep:SetPoint("TOPLEFT", 10, -116); sep:SetPoint("TOPRIGHT", -10, -116)
sep:SetHeight(1)

-- Boutons du bas
local scanBtn = MakeButton(110)
scanBtn:SetPoint("BOTTOMLEFT", 12, 12)
scanBtn:SetScript("OnClick", function() ns.Scan(true) end)

local langBtn = MakeButton(110)
langBtn:SetPoint("BOTTOMRIGHT", -24, 12)
langBtn:SetNormalFontObject(policeLangues)
langBtn:SetHighlightFontObject(policeLangues)

------------------------------------------------------------------------
-- Menu des langues : ouvert par le bouton du bas ou par Maj + clic sur la minimap
------------------------------------------------------------------------
local menu = CreateFrame("Frame", "PierresRetraiteLangues", UIParent)
menu:SetFrameStrata("FULLSCREEN_DIALOG")
menu:SetClampedToScreen(true)
menu:EnableMouse(true)
menu:SetWidth(130)
S.Fond(menu, 1)
menu:Hide()

local menuLignes = {}
local function LigneMenu(i, code)
    local b = CreateFrame("Button", nil, menu)
    b:SetHeight(18)
    b:SetPoint("TOPLEFT", 2, -2 - (i - 1) * 18)
    b:SetPoint("TOPRIGHT", -2, -2 - (i - 1) * 18)
    local survol = b:CreateTexture(nil, "HIGHLIGHT")
    survol:SetTexture("Interface\\Buttons\\WHITE8X8")
    survol:SetVertexColor(S.jade[1], S.jade[2], S.jade[3], 0.15)
    survol:SetAllPoints()
    b.texte = b:CreateFontString(nil, "ARTWORK", "PierresRetraitePoliceLangues")
    b.texte:SetPoint("LEFT", 8, 0)
    b.code = code
    b:SetScript("OnClick", function()
        menu:Hide()
        SlashCmdList.PIERRESRETRAITE("lang " .. code)
    end)
    menuLignes[i] = b
end
for i, l in ipairs(ns.LANGUES) do LigneMenu(i, l[1]) end
LigneMenu(#ns.LANGUES + 1, "auto")
menu:SetHeight(#menuLignes * 18 + 4)

-- Se ferme tout seul quand la souris s'en éloigne.
menu:SetScript("OnUpdate", function(self, elapsed)
    if MouseIsOver(self) or MouseIsOver(self.ancre) then self.loin = 0; return end
    self.loin = self.loin + elapsed
    if self.loin > 1.5 then self:Hide() end
end)

local function ToggleMenu(ancre, point, versPoint)
    if menu:IsShown() and menu.ancre == ancre then menu:Hide(); return end
    menu.ancre, menu.loin = ancre, 0
    local choix = ns.db.lang or "auto"
    for i, b in ipairs(menuLignes) do
        local nom = ns.LANGUES[i] and ns.LANGUES[i][2] or L("LANG_AUTO")
        b.texte:SetText(C(nom, b.code == choix and "35d0a5" or "ffffff"))
    end
    menu:ClearAllPoints()
    menu:SetPoint(point, ancre, versPoint, 0, 0)
    menu:Show()
end

langBtn:SetScript("OnClick", function(self) ToggleMenu(self, "BOTTOMRIGHT", "TOPRIGHT") end)
win:SetScript("OnHide", function() if menu.ancre == langBtn then menu:Hide() end end)

------------------------------------------------------------------------
-- Lignes
------------------------------------------------------------------------
local rows = {}

local function RowTooltip(self)
    local p = self.stone
    if not p then return end
    tip:SetOwner(self, "ANCHOR_RIGHT")
    tip:AddLine(C(ns.FullName(p)))
    local dest = ns.Dest(p)
    if dest then tip:AddLine(C(string.format(L("T_DEST"), dest), "ffd100"), nil, nil, nil, true) end
    local fac = p.fac == "a" and L("ONLY_A") or p.fac == "h" and L("ONLY_H") or L("ANY")
    tip:AddLine(C(fac, FACTION[p.fac].color))
    if p.bientot then tip:AddLine(C(L("T_SOON"), GROUPE_BIENTOT.color), nil, nil, nil, true) end
    tip:AddLine(" ")
    local state, n = ns.State(p)
    if state == "char" then
        if n and n > 0 then
            tip:AddLine(C(string.format(L("IN_BAGS"), n), "33ff33"))
        else
            tip:AddLine(C(L("T_SPELL"), "33ff33"))
        end
    elseif state == "account" then
        tip:AddLine(C(L("T_ACCOUNT"), "ffd100"))
        tip:AddLine(C(L("T_NOT_CHAR"), "a9b8c4"), nil, nil, nil, true)
    else
        tip:AddLine(C(L("MISSING"), "ff5555"))
    end
    local others = ns.OwnedBy(p)
    if #others > 0 then
        tip:AddLine(C(string.format(L("SEEN_ON"), table.concat(others, ", ")), "a9b8c4"), nil, nil, nil, true)
    end
    local left = self.action == "use" and ns.Remaining(self.cdKind, self.cdValue)
    if left then
        tip:AddLine(" ")
        tip:AddLine(C(string.format(L("COOLDOWN"), ns.FormatTime(left)), "ff9933"))
    elseif self.action == "use" then
        tip:AddLine(" ")
        tip:AddLine(C(L("CLICK_USE"), "35d0a5"))
    elseif self.action == "deliver" then
        tip:AddLine(" ")
        tip:AddLine(C(L("CLICK_DELIVER"), "35d0a5"))
    end
    ShowTip()
end

local function Row(i)
    if rows[i] then return rows[i] end
    -- Bouton sécurisé : un clic utilise la pierre (sort ou objet), comme une barre d'action.
    local r = CreateFrame("Button", "PierresRetraiteRow" .. i, content, "SecureActionButtonTemplate")
    r:RegisterForClicks("AnyUp")
    r.stone = false
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
    r:SetPoint("RIGHT", content, "RIGHT", 0, 0)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\WHITE8X8")
    hl:SetVertexColor(S.jade[1], S.jade[2], S.jade[3], 0.12)
    hl:SetAllPoints()

    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetWidth(ROW_H - 4); r.icon:SetHeight(ROW_H - 4)
    r.icon:SetPoint("LEFT", 4, 0)
    r.status = r:CreateFontString(nil, "ARTWORK", "PierresRetraiteGameFontHighlightSmall")
    r.status:SetPoint("RIGHT", -6, 0)
    r.status:SetJustifyH("RIGHT")
    r.name = r:CreateFontString(nil, "ARTWORK", "PierresRetraiteGameFontHighlight")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.name:SetPoint("RIGHT", r.status, "LEFT", -6, 0)
    r.name:SetJustifyH("LEFT")

    r:SetScript("OnEnter", RowTooltip)
    r:SetScript("OnLeave", function() tip:Hide() end)
    r:SetScript("PostClick", function(self, button)
        local p = self.stone
        if not p then return end
        if IsShiftKeyDown() then
            -- Maj + clic : lien de la pierre dans le chat
            local id = ns.ItemID(p)
            local _, link = id and GetItemInfo(id)
            if link then ChatEdit_InsertLink(link) end
        elseif self.action == "deliver" then
            ns.Deliver(p)
        elseif self.action == "none" then
            if not ns.Usable(p) then ns.Print(L("CANT_USE"))
            elseif ns.State(p) then ns.Print(L("DELIVER_FAIL"))
            else ns.Print(L("NOT_OWNED")) end
        end
    end)
    rows[i] = r
    return r
end

-- Ce que fait un clic sur la ligne. Les attributs sécurisés ne peuvent
-- changer qu'hors combat (Refresh n'est pas appelé en combat).
local function SetAction(r, p)
    local action, kind, value = "none", nil, nil
    if p then
        local state, n = ns.State(p)
        local id = ns.ItemID(p)
        if state == "char" and n and n > 0 and id then
            action, kind, value = "use", "item", "item:" .. id
        elseif state == "char" then
            action, kind = "use", "spell"
            value = ns.spellNames[p.en] or (p.sort and GetSpellInfo(p.sort)) or ("Stone of Retreat: " .. p.en)
        elseif state == "account" and id then
            action = "deliver"
        end
        if not ns.Usable(p) then action, kind, value = "none", nil, nil end
    end
    r.action = action
    r.cdKind, r.cdValue = kind, value
    r:SetAttribute("type", kind)
    r:SetAttribute("spell", kind == "spell" and value or nil)
    r:SetAttribute("item", kind == "item" and value or nil)
    r:SetAttribute("shift-type1", "lien")    -- Maj + clic : aucune action, juste le lien
end

-- Temps de recharge restant (en secondes) de la pierre d'une ligne, ou nil.
local function Remaining(kind, value)
    local start, duration
    if kind == "item" and value then
        start, duration = GetItemCooldown(tonumber(value:match("%d+")))
    elseif kind == "spell" and value then
        start, duration = GetSpellCooldown(value)
    end
    if not start or not duration or start == 0 or duration <= 1.5 then return nil end -- 1,5 s = recharge globale
    local left = start + duration - GetTime()
    return left > 0 and left or nil
end
ns.Remaining = Remaining

local function FormatTime(sec)
    sec = math.ceil(sec)
    if sec >= 3600 then return string.format("%d h %02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60)) end
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end
ns.FormatTime = FormatTime

-- Texte de la colonne d'état : minuteur en orange tant que la pierre se recharge.
local function UpdateStatus(r)
    local p = r.stone
    if not p then return end
    local state = ns.State(p)
    if state == "char" then
        local left = Remaining(r.cdKind, r.cdValue)
        if left then
            r.status:SetText(C(FormatTime(left), "ff9933"))
        else
            r.status:SetText(C(L("ON_CHAR"), STATE_COLOR.char))
        end
    elseif state == "account" then
        r.status:SetText(C(L("ON_ACCOUNT"), STATE_COLOR.account))
    elseif p.bientot then
        r.status:SetText(C("-", "8a96a0"))
    else
        r.status:SetText(C(L("MISSING"), "ff5555"))
    end
end

local function SetHeaderRow(r, text)
    SetAction(r, nil)
    r.stone = false
    r.icon:Hide()
    r.name:SetText(text)
    r.status:SetText("")
    r:EnableMouse(false)
    r:Show()
end

local function SetStoneRow(r, p)
    r.stone = p
    SetAction(r, p)
    r.icon:SetTexture(FACTION[p.fac].icon)
    r.icon:Show()
    local state = ns.State(p)
    local place = ns.Place(p)
    r.icon:SetDesaturated(state ~= "char")
    if state == "char" then
        r.name:SetText(C(place))
    elseif state == "account" then
        r.name:SetText(C(place, "d8d0b0"))
    else
        r.name:SetText(C(place, "8a96a0"))
    end
    UpdateStatus(r)
    r:EnableMouse(true)
    r:Show()
end

------------------------------------------------------------------------
-- Rafraîchissement
------------------------------------------------------------------------
local function GroupOrder()
    local mine = ns.PlayerFaction()
    if mine == "h" then return { "h", "n", "a", "bientot" } end
    return { "a", "n", "h", "bientot" }
end

local function Group(p)
    return p.bientot and "bientot" or p.fac
end

-- Minuteurs : mis à jour toutes les demi-secondes quand la fenêtre est ouverte.
local tick = 0
win:SetScript("OnUpdate", function(self, elapsed)
    tick = tick + elapsed
    if tick < 0.5 then return end
    tick = 0
    for _, r in ipairs(rows) do
        if r.stone and r:IsShown() then UpdateStatus(r) end
    end
end)

local refreshAfterCombat = false
function ns.Refresh()
    if not ns.db then return end
    AppliquerPolices()
    title:SetText(L("TITLE") .. S.signature)
    if not win:IsShown() then return end
    -- en combat, les lignes (boutons sécurisés) ne peuvent pas être modifiées
    if InCombatLockdown() then refreshAfterCombat = true; return end

    local db = ns.db
    local onChar, onAccount, total = ns.Counts(true)
    summary:SetText(C(string.format(L("SUMMARY2"), onChar, onAccount, total)))
    for key, b in pairs(filterButtons) do
        b:SetNormalFontObject(polices.GameFontNormal)
        b:SetHighlightFontObject(polices.GameFontHighlight)
        b:SetText(C(L(b.key), key == filter and "35d0a5" or "ffffff"))
        if b:GetTextWidth() > b:GetWidth() - 12 then -- mot long (« Personaggio ») : police plus petite
            b:SetNormalFontObject(polices.GameFontHighlightSmall)
            b:SetHighlightFontObject(polices.GameFontHighlightSmall)
        end
    end
    local fac = ns.PlayerFaction()
    mineText:SetText(C(string.format(L("FOR_FACTION"), L(fac == "h" and "HORDE" or fac == "a" and "ALLIANCE" or "NEUTRAL")), "a9b8c4"))
    scanBtn:SetText(C(L("SCAN_BTN")))
    for _, l in ipairs(ns.LANGUES) do
        if l[1] == ns.Lang() then langBtn:SetText(C(l[2])) end
    end

    local n = 0
    for _, key in ipairs(GroupOrder()) do
        local group, groupOwned, count = {}, 0, 0
        for _, p in ipairs(ns.PIERRES) do
            if Group(p) == key and ns.Usable(p) then
                count = count + 1
                local o = ns.State(p)
                if o then groupOwned = groupOwned + 1 end
                if filter == "all" or filter == o or (filter == "missing" and not o and not p.bientot) then
                    group[#group + 1] = p
                end
            end
        end
        if #group > 0 then
            table.sort(group, function(a, b) return ns.Place(a) < ns.Place(b) end)
            n = n + 1
            local info = FACTION[key] or GROUPE_BIENTOT
            SetHeaderRow(Row(n), C(L(info.key), info.color) .. C(string.format("  (%d / %d)", groupOwned, count), "a0a0a0"))
            for _, p in ipairs(group) do
                n = n + 1
                SetStoneRow(Row(n), p)
            end
        end
    end
    for i = n + 1, #rows do rows[i]:Hide(); rows[i].stone = false end
    content:SetHeight(math.max(ROW_H, n * ROW_H))
    UpdateScrollBar()
end

win:SetScript("OnShow", function() ns.Scan() end)

local combat = CreateFrame("Frame")
combat:RegisterEvent("PLAYER_REGEN_ENABLED")
combat:SetScript("OnEvent", function()
    if refreshAfterCombat then refreshAfterCombat = false; ns.Refresh() end
end)

-- Pierre sur le compte mais pas sur le personnage : on la demande à la collection.
function ns.Deliver(p)
    local api = _G.C_VanityCollection
    local id = ns.ItemID(p)
    if id and type(api) == "table" and type(api.RequestDelivery) == "function" and pcall(api.RequestDelivery, id) then
        ns.Print(string.format(L("DELIVERING"), ns.FullName(p)))
    else
        ns.Print(L("DELIVER_FAIL"))
    end
end

function ns.Toggle()
    if win:IsShown() then win:Hide() else win:Show() end
end

------------------------------------------------------------------------
-- Bouton autour de la minimap
------------------------------------------------------------------------
local mm = CreateFrame("Button", "PierresRetraiteMinimapButton", Minimap)
mm:SetWidth(31); mm:SetHeight(31)
mm:SetFrameStrata("MEDIUM"); mm:SetFrameLevel(8)
mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")
mm:RegisterForDrag("LeftButton")
mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local mmIcon = mm:CreateTexture(nil, "BACKGROUND")
mmIcon:SetTexture(ICONE)
mmIcon:SetPoint("CENTER", mm, "CENTER", 0, 0)
mmIcon:SetWidth(28); mmIcon:SetHeight(28)
mm:Hide()

local function PlaceMinimap()
    local a = math.rad(ns.db.minimapAngle or 230)
    local r = (Minimap:GetWidth() / 2) + 10
    mm:ClearAllPoints()
    mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

mm:SetScript("OnDragStart", function(self)
    self:LockHighlight()
    self:SetScript("OnUpdate", function()
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        ns.db.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx)) % 360
        PlaceMinimap()
    end)
end)
mm:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
    self:UnlockHighlight()
end)

local function MinimapTooltip(self)
    tip:SetOwner(self, "ANCHOR_LEFT")
    tip:AddLine(C(L("TITLE"), "ffd100") .. S.signature)
    local onChar, onAccount, total = ns.Counts(true)
    tip:AddLine(C(L("MY_FACTION"), "a9b8c4"))
    tip:AddDoubleLine(C(L("ON_CHAR")), C(onChar .. " / " .. total, STATE_COLOR.char))
    tip:AddDoubleLine(C(L("ON_ACCOUNT")), C(onAccount .. " / " .. total, STATE_COLOR.account))
    tip:AddLine(" ")
    tip:AddLine(C(L("TIP_LEFT"), "b3b3b3"))
    tip:AddLine(C(L("TIP_RIGHT"), "b3b3b3"))
    tip:AddLine(C(L("TIP_SHIFT"), "b3b3b3"))
    tip:AddLine(C(L("TIP_DRAG"), "b3b3b3"))
    ShowTip()
end

mm:SetScript("OnClick", function(self, button)
    if IsShiftKeyDown() then
        tip:Hide()
        ToggleMenu(self, "TOPRIGHT", "BOTTOMLEFT")
    elseif button == "RightButton" then
        SlashCmdList.PIERRESRETRAITE("info")
    else
        ns.Toggle()
    end
end)
mm:SetScript("OnEnter", MinimapTooltip)
mm:SetScript("OnLeave", function() tip:Hide() end)

function ns.ApplyMinimap()
    if ns.db.minimapHidden then mm:Hide() else PlaceMinimap(); mm:Show() end
end

function ns.OnLogin()
    local db = ns.db
    if db.pos then
        win:ClearAllPoints()
        win:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
    end
    if db.size then win:SetWidth(db.size[1]); win:SetHeight(db.size[2]) end
    ns.ApplyMinimap()
end
