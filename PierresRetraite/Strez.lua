-- Habillage commun des addons « by Strez ». Fichier identique dans chaque addon :
-- le premier charge sert a tous. Uniquement du visuel.
local ADDON = ...
if StrezStyle and StrezStyle.version >= 1 then return end

local S = { version = 1 }
StrezStyle = S
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local BLANC = "Interface\\Buttons\\WHITE8X8"

S.encre = { 0.055, 0.075, 0.106 }
S.ardoise = { 0.102, 0.141, 0.188 }
S.trait = { 0.204, 0.275, 0.337 }
S.jade = { 0.208, 0.816, 0.647 }
S.signature = " |cffa9b8c4by|r |cff35d0a5Strez|r"

function S.Icone(nom) return MEDIA .. nom end

-- Panneau sombre a bord fin.
function S.Fond(cadre, opacite, couleur)
  local c = couleur or S.encre
  cadre:SetBackdrop({ bgFile = BLANC, edgeFile = BLANC, tile = false, edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 } })
  cadre:SetBackdropColor(c[1], c[2], c[3], opacite or 0.95)
  cadre:SetBackdropBorderColor(S.trait[1], S.trait[2], S.trait[3], 1)
end

-- Bandeau de titre, souligne d'un trait jade. L'icone est facultative.
function S.Entete(cadre, hauteur, icone)
  local bande = cadre:CreateTexture(nil, "BORDER")
  bande:SetTexture(BLANC)
  bande:SetVertexColor(S.ardoise[1], S.ardoise[2], S.ardoise[3], 1)
  bande:SetPoint("TOPLEFT", 1, -1)
  bande:SetPoint("TOPRIGHT", -1, -1)
  bande:SetHeight(hauteur)
  local trait = cadre:CreateTexture(nil, "ARTWORK")
  trait:SetTexture(BLANC)
  trait:SetVertexColor(S.jade[1], S.jade[2], S.jade[3], 1)
  trait:SetPoint("TOPLEFT", 1, -1 - hauteur)
  trait:SetPoint("TOPRIGHT", -1, -1 - hauteur)
  trait:SetHeight(2)
  if icone then
    local t = cadre:CreateTexture(nil, "ARTWORK")
    t:SetTexture(S.Icone(icone))
    t:SetWidth(hauteur - 6)
    t:SetHeight(hauteur - 6)
    t:SetPoint("TOPLEFT", 8, -4)
  end
end

local function effacer(objet)
  for _, region in ipairs({ objet:GetRegions() }) do
    if region:GetObjectType() == "Texture" then
      region:SetTexture(nil)
      region:SetAlpha(0)
    end
  end
end

-- Bouton plat ; le bord passe au jade au survol.
function S.Bouton(b)
  if not b or b.strez then return end
  b.strez = true
  effacer(b)
  S.Fond(b, 1, S.ardoise)
  b:HookScript("OnEnter", function(self) self:SetBackdropBorderColor(S.jade[1], S.jade[2], S.jade[3], 1) end)
  b:HookScript("OnLeave", function(self) self:SetBackdropBorderColor(S.trait[1], S.trait[2], S.trait[3], 1) end)
end

function S.Case(c)
  if not c or c.strez then return end
  c.strez = true
  c:SetNormalTexture(S.Icone("case"))
  c:SetPushedTexture(S.Icone("case"))
  c:SetCheckedTexture(S.Icone("coche"))
  c:SetDisabledCheckedTexture(S.Icone("coche"))
  c:SetHighlightTexture(S.Icone("case"), "ADD")
end

function S.Croix(b)
  if not b or b.strez then return end
  b.strez = true
  b:SetNormalTexture(S.Icone("croix"))
  b:SetPushedTexture(S.Icone("croix"))
  b:SetHighlightTexture(S.Icone("croix"), "ADD")
  b:SetWidth(24)
  b:SetHeight(24)
end

-- Medaillon de minicarte : l'anneau est dans l'image.
function S.Minicarte(bouton, icone, nom, bord, fond)
  if bord then bord:Hide() end
  if fond then fond:Hide() end
  icone:SetTexture(S.Icone(nom))
  icone:SetTexCoord(0, 1, 0, 1)
  icone:ClearAllPoints()
  icone:SetPoint("CENTER", bouton, "CENTER", 0, 0)
  icone:SetWidth(28)
  icone:SetHeight(28)
end
