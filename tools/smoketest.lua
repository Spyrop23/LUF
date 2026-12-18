-- Lizzarick's Unit Frames smoke test: loads the addon in a mocked client, fires the login
-- sequence, casts, and clicks through every page of the options window.
-- Secret values are userdata that throw on arithmetic and comparison, like
-- the real client. Run from the repository root: lua5.1 tools/smoketest.lua
local secretMeta = {}
local function secret(v)
    local p = newproxy(true)
    local m = getmetatable(p)
    local function boom() error("attempt to use a secret value", 2) end
    m.__add, m.__sub, m.__mul, m.__div, m.__lt, m.__le, m.__concat, m.__unm = boom, boom, boom, boom, boom, boom, boom, boom
    m.__index = function() error("attempt to index a secret value", 2) end
    m.__tostring = function() return "<secret>" end
    secretMeta[p] = v
    return p
end
function issecretvalue(v) return secretMeta[v] ~= nil end
function canaccessvalue(v) return not issecretvalue(v) end
local function reveal(v) if secretMeta[v] ~= nil then return secretMeta[v] end return v end

-- widgets ---------------------------------------------------------------
local frames = {}
local Widget = {}
Widget.__index = function(t, k)
    local v = rawget(Widget, k)
    if v then return v end
    -- unknown methods (Capitalized) are no-ops, unknown fields are nil
    if k:match("^%u%l") and not k:match("^PlayerFrame") then return function() end end
end
local function newWidget(kind, name)
    local w = setmetatable({ kind = kind, shown = true, scripts = {}, events = {}, w = 100, h = 20 }, Widget)
    table.insert(frames, w)
    if name then _G[name] = w end
    return w
end
function Widget:CreateTexture() return newWidget("Texture") end
function Widget:CreateFontString() return newWidget("FontString") end
function Widget:SetScript(k, fn) self.scripts[k] = fn end
function Widget:GetScript(k) return self.scripts[k] end
function Widget:GetStatusBarTexture() self.fill = self.fill or newWidget("Texture"); return self.fill end
function Widget:HookScript(k, fn)
    local old = self.scripts[k]
    self.scripts[k] = old and function(...) old(...); fn(...) end or fn
end
function Widget:RegisterEvent(e) self.events[e] = true end
function Widget:RegisterUnitEvent(e, unit) self.events[e] = unit or true end
function Widget:UnregisterEvent(e) self.events[e] = nil end
function Widget:Show() self.shown = true; if self.scripts.OnShow then self.scripts.OnShow(self) end end
function Widget:Hide() self.shown = false end
function Widget:SetShown(s) self.shown = s and true or false end
function Widget:IsShown() return self.shown end
function Widget:IsVisible() return self.shown end
function Widget:SetSize(w, h) self.w, self.h = w, h end
function Widget:SetWidth(w) self.w = w end
function Widget:SetHeight(h) self.h = h end
function Widget:SetWordWrap(w) self.wordWrap = w end
function Widget:SetMaxLines(n) self.maxLines = n end
function Widget:GetWidth() return self.w end
function Widget:GetHeight() return self.h end
function Widget:GetLeft() return 10 end
function Widget:GetRight() return 110 end
function Widget:GetTop() return 700 end
function Widget:GetCenter() return 60, 690 end
function Widget:GetEffectiveScale() return 1 end
function Widget:GetFrameLevel() return 1 end
function Widget:IsMouseOver() return false end
function Widget:GetChildren() return end
function Widget:SetFormattedText(fmt, ...)
    local args = { ... }
    for i = 1, select("#", ...) do args[i] = reveal(args[i]) end
    self.text = string.format(fmt, unpack(args, 1, select("#", ...)))
end
function Widget:SetText(t) self.text = reveal(t) end
function Widget:GetText() return self.text end
function Widget:GetStringWidth() return #(self.text or "") * 6 end
function Widget:SetValue(v)
    self.value = reveal(v)
    if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, self.value, true) end
end
function Widget:GetValue() return self.value end
function Widget:SetMinMaxValues(a, b) self.min, self.max = reveal(a), reveal(b) end
function Widget:SetChecked(c) self.checked = c end
function Widget:GetChecked() return self.checked end
function Widget:SetTimerDuration(d) self.duration = d end
function Widget:SetTexture(t) self.texture = t; return true end
function Widget:SetAttribute(k, v) self.attrs = self.attrs or {}; self.attrs[k] = v end
function Widget:GetAttribute(k) return self.attrs and self.attrs[k] end
function Widget:SetStatusBarColor(r, g, b) self.color = { r, g, b } end
function Widget:SetVertexColor(r, g, b, a) self.vertexColor = { r, g, b, a } end
function Widget:SetupMenu(gen) self.menuGen = gen; self:GenerateMenu() end
function Widget:GenerateMenu()
    local radios = {}
    local root = { CreateRadio = function(_, text, isSel, setSel, data)
        table.insert(radios, { text = text, isSel = isSel, set = setSel })
    end }
    self.menuGen(self, root)
    self.radios = radios
    for _, r in ipairs(radios) do r.isSel() end
end
function Widget:SetCancelAuraButtons(v) self.cancel = v; return true end
function Widget:SetMouseClickEnabled(v) self.clicks = v end
function Widget:AddAuraGroup(key, filterString, opts)
    assert(type(filterString) == "string" and filterString ~= "", "filter string")
    self.groups = self.groups or {}
    assert(not self.unitSet, "group added after SetUnit")
    local button = newWidget("AuraButton")
    self.groups[key] = { filter = filterString, max = opts.maxFrameCount, cf = opts.candidateFilters,
        button = button, newLine = opts.layout and opts.layout.forceNewLine }
    opts.initializeFrame(button)   -- the engine builds buttons at once
end
function Widget:SetUnit(u) self.unitSet = u end
function Widget:SetDurationText(fs, opts) self.durationText, self.durationOptions = fs, opts; return true end
function Widget:AddItemEnchantment(slot, opts)
    self.enchants = self.enchants or {}
    local button = newWidget("AuraButton")
    self.enchants[slot] = { button = button, hidePermanent = opts.hidePermanent }
    opts.initializeFrame(button)
    return button
end
function Widget:AddAuraSlot(key, filterString, opts)
    assert(type(filterString) == "string" and filterString ~= "", "slot filter")
    assert(not self.unitSet, "slot added after SetUnit")
    self.slots = self.slots or {}
    local b = newWidget("AuraButton")
    opts.initializeFrame(b)
    self.slots[key] = { filter = filterString, ids = opts.candidateFilters and opts.candidateFilters.includeSpellIDs, button = b }
    return b
end
function CreateFrame(kind, name, parent, template)
    local w = newWidget(kind, name)
    w.parentFrame, w.template = parent, template
    return w
end
UIParent = newWidget("Frame", "UIParent")
Minimap = newWidget("Frame", "Minimap")
GameTooltip = newWidget("GameTooltip", "GameTooltip")
PlayerFrame = newWidget("Frame", "PlayerFrame")
BuffFrame = newWidget("Frame", "BuffFrame")
PlayerFrame.PlayerFrameContainer = newWidget("Frame")
TargetFrame = newWidget("Frame", "TargetFrame")
TargetFrame.totFrame = newWidget("Frame")
newWidget("Frame", "PetFrame")
newWidget("Frame", "FocusFrame")
newWidget("Frame", "PaladinPowerBarFrame")
newWidget("Frame", "PartyFrame")
newWidget("Frame", "PlayerCastingBarFrame")
UISpecialFrames = {}
AuraUtil = {
    AuraFilters = { Helpful = "HELPFUL", Harmful = "HARMFUL", Player = "PLAYER", Raid = "RAID" },
    CreateFilterString = function(...) return table.concat({ ... }, "|") end,
}
AnchorUtil = { FlowDirection = { Left = -1, Right = 1, Up = 1, Down = -1 } }
AuraContainerSortMethod = { Default = 0 }
AuraContainerSortDirection = { Normal = 0 }
AuraContainerItemEnchantmentSlot = { MainHand = 0, OffHand = 1, Ranged = 2 }

-- API --------------------------------------------------------------------
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
Enum = {
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 },
    StatusBarInterpolation = { Immediate = 0 },
    CustomAuraButtonDispelTypeTextureStyle = { PreserveAsset = 3 },
    LootMethod = { Masterlooter = 2 },
    DurationTextBindingProperty = { RemainingDuration = 0 },
    LuaCurveType = { Step = 1 },
}
CurveConstants = { ScaleTo100 = { curve = true } }
C_SwingTimer = {}
C_AddOns = { GetAddOnMetadata = function() return "0.2.0" end }
C_Timer = { After = function(_, fn) fn() end }
function GetTime() return 1000 end
C_CurveUtil = { CreateColorCurve = function()
    local c = { points = {} }
    function c:AddPoint(x, color) table.insert(self.points, { x, color }) end
    function c:SetType(t) self.type = t end
    return c
end }
Settings = {
    RegisterCanvasLayoutCategory = function() return {} end,
    RegisterAddOnCategory = function() end,
}
local SPELLS = { [706] = { "Demon Armor", "Rank 1" }, [11735] = { "Demon Armor", "" }, [1454] = { "Life Tap", "Rank 1" } }
C_Spell = {
    GetSpellInfo = function(n) if n == "Demon Armor" then return { spellID = 11735 } end end,
    GetSpellName = function(id) return SPELLS[id] and SPELLS[id][1] end,
    GetSpellSubtext = function(id) return SPELLS[id] and SPELLS[id][2] or "" end,
    GetSpellTexture = function(id) return SPELLS[id] and 136185 end,
    RequestLoadSpellData = function(id) SPELLS[id][2] = SPELLS[id][2] == "" and "Rank 5" or SPELLS[id][2] end,
}
function GetRaidTargetIndex(u) if u == "target" then return secret(8) end end
function Widget:SetSpriteSheetCell(i) self.cell = reveal(i) end
function UnitIsGroupLeader(u) return secret(u == "party1") end
function UnitIsPVP(u) return u == "player" end
function UnitIsPVPFreeForAll() return false end
function UnitFactionGroup() return "Horde" end
function UnitHasIncomingResurrection(u) return secret(false) end
function UnitGroupRolesAssigned(u) return u == "party1" and "HEALER" or "NONE" end
function UnitIsGroupAssistant(u) return secret(u == "player") end
function GetPartyAssignment(role, u) return secret(role == "MAINTANK" and u == "party1") end
C_PartyInfo = { GetLootMethod = function() return 2, 0, nil end }
function UnitThreatSituation(u) return u == "party1" and 3 or 0 end
function GetThreatStatusColor(s) return 1, 0, 0 end
function UnitCanAttack() return true end
-- LUF_RETAIL=1: the same test as a Retail (Midnight 12.1) client: other
-- build number, no Forever swing timer, no pet happiness.
local RETAIL = os.getenv("LUF_RETAIL") == "1"
C_PetInfo = {
    GetPetHappiness = function() return 2, 100, 0 end,
    GetPetLoyalty = function() return "Loyal" end,
}
function CreateColor(r, g, b) return { r = r, g = g, b = b } end
function GetBuildInfo() return "1.60.1", "69977", "", 16001 end
if RETAIL then
    C_PetInfo, C_SwingTimer = nil, nil
    function GetBuildInfo() return "12.1.0", "69933", "", 120100 end
    PowerBarColor = { RUNIC_POWER = { r = 0, g = 0.82, b = 1 }, ESSENCE = { r = 0.4, g = 0.8, b = 1 } }
end
function GetCursorPosition() return 100, 100 end
function InCombatLockdown() return false end
function hooksecurefunc() end
function RegisterUnitWatch(f) f.watched = true; f.shown = UnitExists(f.unit) end
function UnregisterUnitWatch(f) f.watched = false end
local inRaid = false
function RegisterStateDriver(f, state, rule)
    assert(state == "visibility" and rule:find("%[group:raid%] hide"), "state driver rule")
    f.driver = rule
    f.shown = not inRaid and UnitExists(f.unit)
end
function UnregisterStateDriver(f) f.driver = nil end
function GetRaidRosterInfo(i) return "Member" .. i, 0, ({ 1, 3, 3, 2, 1 })[i] or 1 end
local raidMode = false
function IsInRaid() return raidMode end
function IsInGroup() return true end   -- party1 exists
function IsResting() return true end
-- like the client, setting the same atlas again keeps the old coordinates;
-- on an atlas texture they count within the atlas' piece (0..1)
function Widget:SetAtlas(a) if self.atlas ~= a then self.tc = { 0, 1, 0, 1 } end; self.atlas = a end
function Widget:GetTexCoord() if self.tc then return unpack(self.tc) end end
function Widget:SetTexCoord(...) self.tc = { ... } end
function Widget:CreateAnimationGroup()
    local g = newWidget("AnimationGroup")
    function g:CreateAnimation() return newWidget("Animation") end
    function g:Play() self.playing = true end
    function g:Stop() self.playing = false end
    function g:IsPlaying() return self.playing end
    return g
end
function ReloadUI() reloaded = true end
function UnitInRange(u) return secret(u ~= "party1"), secret(true) end
function UnitIsUnit(a, b) return a == b end
function GetPetExperience() return 150, 600 end
function GetXPExhaustion() return 400 end
function Widget:SetAlpha(a) self.alpha = a end
function Widget:SetPoint(point, rel, relPoint, x, y) self.point = { point, rel, relPoint, x, y } end
function Widget:SetAlphaFromBoolean(b, t, f) self.alpha = reveal(b) and t or f end
function GetRealmName() return "Forever" end
local units = { player = true, target = true, targettarget = true, pet = true, party1 = true }
function UnitExists(u) return units[u] or false end
function UnitName(u) if u == "player" then return "Thrall", nil end return secret("Name-" .. u), nil end
function UnitGUID(u) return u == "player" and "Player-1-0001" or secret("guid") end
function UnitHealth() return secret(1234) end
function UnitHealthMax(u) return u == "player" and 1500 or secret(1500) end
function UnitHealthMissing() return secret(266) end
function UnitHealthPercent(u, pred, curve)
    if curve and curve.curve then return secret(82.3) end
    if curve then return setmetatable({}, { __index = { GetRGB = function() return 1, 1, 0 end } }) end
    return secret(0.823)
end
function UnitPower() return secret(50) end
function UnitPowerMax() return 100 end
function UnitPowerMissing() return secret(50) end
function UnitPowerPercent() return secret(50) end
function UnitPowerType() return 0, "MANA" end
function UnitClass(u) if u == "target" then return secret("Mage"), secret("MAGE") end return "Warrior", "WARRIOR" end
function UnitReaction() return 4 end
function UnitIsPlayer(u) return u ~= "targettarget" and u ~= "pet" end
function UnitIsConnected() return true end
function UnitIsGhost() return false end
function UnitIsDead(u) return u == "targettarget" end
function UnitIsAFK(u) return u == "party1" end
function UnitAffectingCombat(u) if u == "player" then return false end return secret(true) end
function GetGuildInfo(u) return u == "player" and "Forever Guild" or nil end
function UnitXP() return 300 end
function UnitXPMax() return 1200 end
function UnitIsTapDenied() return false end
function UnitLevel(u) return u == "target" and -1 or 60 end
function UnitClassification(u) return u == "target" and "worldboss" or "elite" end
function UnitCreatureType() return "Humanoid" end
local targetCasting = false
function UnitCastingInfo(u)
    if u == "target" and targetCasting then return secret("Fireball"), secret(""), secret(135812) end
    if u == "player" and targetCasting then return "Aimed Shot", "", 135130 end
end
function UnitChannelInfo() end
local duration = { GetRemainingDuration = function() return secret(1.25) end }
function UnitCastingDuration() return duration end
Enum = Enum or {}
function CreateUnitHealPredictionCalculator()
    local c = {}
    function c:SetIncomingHealOverflowPercent(v) self.overflow = v end
    function c:SetIncomingHealClampMode() end
    function c:GetIncomingHeals() return secret(500), secret(200), secret(300), secret(false) end
    function c:GetDamageAbsorbs() return secret(50), secret(false) end
    return c
end
function UnitGetDetailedHealPrediction(unit, healer, calc) assert(calc.GetIncomingHeals) end
function UnitChannelDuration() return duration end
function BreakUpLargeNumbers(v) local n = reveal(v); local s = tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""); return secretMeta[v] and secret(s) or s end
C_StringUtil = { CreateNumericRuleFormatter = function() return { SetBreakpoints = function() end } end }
function AbbreviateNumbers(v) return secretMeta[v] and secret(tostring(secretMeta[v])) or tostring(v) end
function GetCreatureDifficultyColor() return { r = 1, g = 0.8, b = 0 } end
function SetPortraitTexture() end
SlashCmdList = {}

-- load in TOC order -------------------------------------------------------
local ns = {}
for line in io.lines("LizzaricksUnitFrames/LizzaricksUnitFrames.toc") do
    if line:match("%.lua$") then
        local chunk = assert(loadfile("LizzaricksUnitFrames/" .. line:gsub("\\", "/")))
        chunk("LizzaricksUnitFrames", ns)
    end
end

-- fire events on every frame that listens --------------------------------
local function fire(event, ...)
    for _, w in ipairs(frames) do
        local filter = w.events[event]
        if filter and (filter == true or filter == ...) and w.scripts.OnEvent then
            w.scripts.OnEvent(w, event, ...)
        end
    end
end
local function tick()
    for _, w in ipairs(frames) do
        if w.scripts.OnUpdate then w.scripts.OnUpdate(w, 1) end
    end
end

fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
fire("UNIT_HEALTH", "player")
fire("PLAYER_TARGET_CHANGED")
tick()

local function dump()
    local list = {}
    for unit in pairs(ns.UF.frames) do table.insert(list, unit) end
    table.sort(list)
    for _, u in ipairs(list) do
        local f = ns.UF.frames[u]
        if f.shown then
            local function t(bar, side) return bar.text[side].text or "" end
            print(string.format("%-20s | %s | %s || %s | %s", u,
                t(f.healthBar, "left"), t(f.healthBar, "right"), t(f.powerBar, "left"), t(f.powerBar, "right")))
        end
    end
end
dump()
assert(ns.UF.frames.party1.shown and not ns.UF.frames.party2.shown, "party visibility")
assert(ns.UF.frames.pet.shown, "pet shown")
local pet = ns.UF.frames.pet
local pfs = newWidget("FontString")
if RETAIL then
    -- no happiness in Retail: the pet is coloured by reaction, tags stay empty
    assert(ns.isRetail and not ns.isForever, "Retail detected")
    assert(ns.db.units.pet.healthBar.colorType == "class", "pet colour switched from happiness")
    assert(pet.healthBar.color[1] == 0.9 and pet.healthBar.color[2] == 0.7, "pet coloured by reaction")
    ns.Tags.Render(pfs, "[happiness][loyalty]", "pet")
    assert(pfs.text == "", "no pet happiness tags in Retail: " .. tostring(pfs.text))
    -- Retail power types: ours, else Blizzard's PowerBarColor
    assert(ns.colors.power.RUNIC_POWER and ns.colors.class.DEATHKNIGHT, "Retail power and class colours")
    local powerType = UnitPowerType
    UnitPowerType = function() return 19, "ESSENCE" end
    local ec = ns.PowerColor("player")
    assert(ec[1] == 0.4 and ec[3] == 1, "unknown power type falls back to Blizzard's PowerBarColor")
    UnitPowerType = powerType
    print("retail pet ok")
else
    assert(pet.healthBar.color[1] == 0.93 and pet.healthBar.color[3] == 0, "pet coloured by happiness (content = yellow)")
    assert(not pet.happiness.shown, "happiness icon off by default")
    fire("UNIT_HAPPINESS", "pet")
    ns.Tags.Render(pfs, "[happiness] [loyalty]", "pet")
    print("pet tags: " .. pfs.text)
    assert(pfs.text:find("Content") and pfs.text:find("Loyal"), "pet tags")
end

-- heal prediction: own/others split from the calculator, secrets passed through
local ph = ns.UF.frames.player.heal
fire("UNIT_HEAL_PREDICTION", "player")
assert(ph.own.value == 200 and ph.others.value == 300 and ph.absorb.value == 50, "heal prediction values")
print("heal prediction: own=" .. ph.own.value .. " others=" .. ph.others.value .. " absorb=" .. ph.absorb.value)

-- auras: pet has a container with both groups, bound to its unit
local pc = pet.auraContainer
assert(pc and pc.unitSet == "pet" and pc.groups.buffs.filter == "HELPFUL" and pc.groups.debuffs.max == 16, "pet auras")
assert(ns.db.units.pet.auras.debuffSize > ns.db.units.pet.auras.size, "debuffs larger than buffs")
assert(not ns.UF.frames.player.auraContainer, "player auras off by default")
print("pet auras: buffs=" .. pc.groups.buffs.filter .. " debuffs=" .. pc.groups.debuffs.filter)

-- buffs and debuffs at separate places (feature request): two containers
local tau = ns.db.units.target.auras
tau.debuffPosition = "TOP"
ns:ApplyKey("target")
local tfa = ns.UF.frames.target
assert(tfa.auraContainer.groups.buffs and not tfa.auraContainer.groups.debuffs, "buff container only buffs")
assert(tfa.debuffContainer and tfa.debuffContainer.groups.debuffs and not tfa.debuffContainer.groups.buffs, "own debuff container")
assert(tfa.debuffContainer.point[1] == "BOTTOMLEFT" and tfa.debuffContainer.point[3] == "TOPLEFT", "debuffs above the frame")
assert(tfa.auraContainer.point[3] == "BOTTOMLEFT", "buffs below the frame")
assert(tfa.debuffContainer.unitSet == "target", "debuff container bound to the unit")
-- debuffs above, growing from the right edge, half the frame wide
tau.debuffGrow, tau.debuffLimit = "LEFT", 50
ns:ApplyKey("target")
local dp = tfa.debuffContainer.point
assert(dp[1] == "BOTTOMRIGHT" and dp[3] == "TOPRIGHT", "debuffs start at the right edge")
tau.debuffGrow, tau.debuffLimit = "RIGHT", 100
-- offsets move a block: buffs below the frame, 10 px lower, 5 px right
local y0 = tfa.auraContainer.point[5]
tau.buffX, tau.buffY = 5, -10
ns:ApplyKey("target")
assert(tfa.auraContainer.point[4] == 5 and tfa.auraContainer.point[5] == y0 - 10, "buff offset")
tau.buffX, tau.buffY = 0, 0
-- time left in the icon: new container, no extra row height
local before = tfa.auraContainer
tau.durationPosition = "INSIDE"
ns:ApplyKey("target")
assert(tfa.auraContainer ~= before, "time position rebuilds the container")
tau.durationPosition = "BELOW"
tau.debuffPosition = "SAME"
ns:ApplyKey("target")
assert(tfa.auraContainer.groups.debuffs and not tfa.debuffContainer, "back to one container")
assert(tfa.auraContainer.groups.debuffs.newLine and not tfa.auraContainer.groups.buffs.newLine, "debuffs on their own row")
-- debuffs at the buffs' place: a container of their own after the buff block,
-- their offsets work (X from the frame edge, Y from the buffs)
tau.position, tau.debuffPosition, tau.buffGrow, tau.debuffGrow = "TOP", "TOP", "RIGHT", "RIGHT"
tau.buffX, tau.debuffX, tau.debuffY = 5, 12, 3
ns:ApplyKey("target")
local sp = tfa.debuffContainer and tfa.debuffContainer.point
assert(sp and sp[1] == "BOTTOMLEFT" and sp[2] == tfa.auraContainer and sp[3] == "TOPLEFT"
    and sp[4] == 12 - 5 and sp[5] == (tau.groupGap or 4) + 3, "debuffs stacked above the buffs")
tau.debuffGrow = "LEFT"   -- debuffs from the right edge, buffs from the left
ns:ApplyKey("target")
sp = tfa.debuffContainer.point
assert(sp[1] == "BOTTOMRIGHT" and sp[3] == "TOPLEFT" and sp[4] == tfa.db.width + 12 - 5, "stacked, other side")
tau.position, tau.debuffPosition = "BOTTOM", "BOTTOM"
ns:ApplyKey("target")
sp = tfa.debuffContainer.point
assert(sp[1] == "TOPRIGHT" and sp[3] == "BOTTOMLEFT" and sp[5] == -(tau.groupGap or 4) + 3, "stacked below the buffs")
tau.debuffPosition, tau.debuffGrow, tau.buffX, tau.debuffX, tau.debuffY = "SAME", "RIGHT", 0, 0, 0
ns:ApplyKey("target")
assert(not tfa.debuffContainer, "with the buffs again: one container")
-- bigger buffs: your own in a larger group of their own, the rest via "!PLAYER"
tau.biggerBuffs = 4
ns:ApplyKey("target")
local tg = tfa.auraContainer.groups
assert(tg.buffsMine and tg.buffsMine.filter == "HELPFUL|PLAYER" and tg.buffs.filter == "HELPFUL|!PLAYER", "own and others' buffs")
assert(tg.buffsMine.button.w == tau.size + 4 and tg.buffs.button.w == tau.size, "own buffs bigger")
assert(tg.debuffs.newLine and not tg.debuffsMine, "debuffs unchanged, still on their own row")
tau.biggerDebuffs = 6
ns:ApplyKey("target")
tg = tfa.auraContainer.groups
-- both debuff groups break the line: your own group is often empty
assert(tg.debuffsMine.newLine and tg.debuffs.newLine, "own and others' debuffs never join the buff row")
assert(tg.debuffsMine.button.w == tau.debuffSize + 6, "own debuffs bigger")
tau.buffFilter = "own"
ns:ApplyKey("target")
tg = tfa.auraContainer.groups
assert(not tg.buffsMine and tg.buffs.filter == "HELPFUL|PLAYER" and tg.buffs.button.w == tau.size + 4, "only own buffs: all bigger")
tau.buffFilter, tau.biggerBuffs, tau.biggerDebuffs = "all", 0, 0
ns:ApplyKey("target")
assert(not tfa.auraContainer.groups.buffsMine, "bigger buffs off")
print("separate debuffs ok")

-- raid: outside a raid the roster is ignored -> fixed 8x5 grid
assert(ns.UF.frames.raid40.raidGroup == 8 and ns.UF.frames.raid40.raidSlot == 5, "raid grid outside a raid")
assert(ns.UF.frames.raid7.raidGroup == 2 and ns.UF.frames.raid7.raidSlot == 2, "raid grid")
-- in a raid: sorted into subgroup columns
raidMode = true
for i = 1, 5 do units["raid" .. i] = true end
ns.UF.ArrangeRaid()
local r2, r3, r4 = ns.UF.frames.raid2, ns.UF.frames.raid3, ns.UF.frames.raid4
assert(r2.raidGroup == 3 and r2.raidSlot == 1 and r3.raidSlot == 2 and r4.raidGroup == 2, "raid arranged by subgroup")
-- raid grid: 4 groups per row, columns; group 2 = raid6-10
local rdb = ns.db.units.raid
rdb.groupsPerRow = 4
ns.UF.ArrangeRaid()
local p9 = ns.UF.frames.raid9.point
assert(p9[4] == 10 + 1 * (60 + 4) and p9[5] == -420 - 3 * (30 + 2), "raid grid position " .. p9[4] .. "," .. p9[5])
local p26 = ns.UF.frames.raid26.point   -- group 6 -> second row
assert(p26[4] == 10 + 1 * (60 + 4) and p26[5] == -420 - (5 * 30 + 4 * 2 + 4), "raid second row")
rdb.groupDirection = "RIGHT"
ns.UF.ArrangeRaid()
assert(ns.UF.frames.raid9.point[4] == 10 + 1 * (5 * 60 + 4 * 2 + 4) + 3 * (60 + 2), "raid rows")
rdb.groupDirection, rdb.groupsPerRow = "DOWN", 8
-- separate groups: group positions are stored per group
rdb.separateGroups = true
ns.UF.ArrangeRaid()
assert(rdb.groupPos[3], "group position saved")
rdb.separateGroups, rdb.groupPos = false, {}
ns.UF.ArrangeRaid()
-- dragging a party frame hangs the others on it
SlashCmdList.LIZUF("unlock")
local p1, p3 = ns.UF.frames.party1, ns.UF.frames.party3
p1.scripts.OnDragStart(p1)
assert(p3.point[2] == p1, "party members follow while dragging")
p1.scripts.OnDragStop(p1)
assert(p3.point[2] == UIParent, "party back on UIParent after drop")
local r6 = ns.UF.frames.raid6
assert(r6.moverLabel.text == "Grp 2" and ns.UF.frames.raid7.moverLabel.text == "", "group labels")
r6.scripts.OnDragStart(r6)
assert(ns.UF.frames.raid40.point[2] == r6, "raid follows while dragging")
r6.scripts.OnDragStop(r6)
SlashCmdList.LIZUF("lock")

-- party hides in raid through a state driver
assert(ns.UF.frames.party1.driver, "party uses the hide-in-raid driver")
-- you in the party: off by default; on, you sit on top and party1..4 move down
do
    local me, pdb = ns.UF.frames.partyplayer, ns.db.units.party
    assert(me and me.unit == "player" and me.key == "party", "party 'you' frame exists")
    assert(not me.shown and not me.driver, "off by default")
    local y1 = ns.UF.frames.party1.point[5]
    pdb.showPlayer = true
    ns:ApplyKey("party")
    assert(me.driver and me.driver:find("%[group%] show"), "shown while in a group: " .. tostring(me.driver))
    assert(me.point[5] == y1, "you take the first place")
    assert(ns.UF.frames.party1.point[5] == y1 - (pdb.height + pdb.spacing), "party1 one place lower")
    SlashCmdList.LIZUF("unlock")
    assert(me.shown and me.moverLabel.text == "Party (you)", "config mode label")
    SlashCmdList.LIZUF("lock")
    pdb.showPlayer = false
    ns:ApplyKey("party")
    assert(ns.UF.frames.party1.point[5] == y1, "party1 back on top")
    assert(not me.shown, "hidden again")
    print("party you ok")
end
-- range: party1 is out of range (secret false) -> faded to 0.4
tick()
assert(ns.UF.frames.party1.alpha == 0.4, "party1 faded, got " .. tostring(ns.UF.frames.party1.alpha))
assert(ns.UF.frames.pet.alpha ~= 0.4, "own pet never fades")
-- pet XP bar (hunter pets level only in Classic/Forever)
if RETAIL then
    assert(not pet.xpBar.shown, "no pet xp bar in Retail")
else
    assert(pet.xpBar.value == 150 and pet.xpBar.shown, "pet xp bar")
end
print("raid/range/xp ok")

-- squares: aggro on party1, a spell-list buff slot on the player
local pdb = ns.db.units.player.squares
pdb.topleft.enabled, pdb.topleft.type, pdb.topleft.spells = true, "buff", "Demon Armor; 12345"
pdb.bottom.enabled, pdb.bottom.type = true, "missing"
pdb.bottom.spells = "Demon Armor"
ns.db.units.party.squares.center.enabled = true
ns:ApplyKey("player"); ns:ApplyKey("party")
local sc = ns.UF.frames.player.squareContainer
assert(sc and sc.slots.topleft.ids[11735] and sc.slots.topleft.ids[12345] and sc.unitSet == "player", "square slot by spell ID")
assert(sc.slots.bottom and ns.UF.frames.player.squares.bottom.tex.shown, "missing buff shows red under the slot")
ns.Squares.Update(ns.UF.frames.party1)
assert(ns.UF.frames.party1.squares.center.tex.shown, "aggro square on party1")
pdb.top.enabled, pdb.top.type = true, "castable"
pdb.center.enabled, pdb.center.type = true, "mybuffs"
ns:ApplyKey("player")
sc = ns.UF.frames.player.squareContainer
assert(sc.slots.top.filter == "HELPFUL|RAID" and not sc.slots.top.ids, "castable square: any buff I can cast")
assert(sc.slots.center.filter == "HELPFUL|PLAYER" and not sc.slots.center.ids, "my buffs square")
pdb.top.enabled, pdb.center.enabled = false, false
-- several icons in one square: its own aura group, not duplicate slots
pdb.bottomright.enabled, pdb.bottomright.type, pdb.bottomright.count, pdb.bottomright.grow = true, "mybuffs", 3, "LEFT"
ns:ApplyKey("player")
local grp = ns.UF.frames.player.squareGroups.bottomright
assert(grp and grp.groups.square.max == 3 and grp.groups.square.filter == "HELPFUL|PLAYER" and grp.unitSet == "player", "multi-icon square")
assert(not ns.UF.frames.player.squareContainer.slots.bottomright, "no single slot for a multi-icon square")
pdb.bottomright.count = 1
ns:ApplyKey("player")
assert(not ns.UF.frames.player.squareGroups.bottomright and ns.UF.frames.player.squareContainer.slots.bottomright, "back to one slot")
pdb.bottomright.enabled = false
ns:ApplyKey("player")
print("squares ok")

-- filter lists: search by name (ranks after the name) and by ID, add,
-- remove, export/import, and the aura group / square wiring
local FL = ns.Filters
FL.MAX_ID = 30000
assert(FL.Create("Warlock"))
FL.Search("demon armor")
for _ = 1, 5 do tick() end
assert(FL.search.done and #FL.search.results == 2 and FL.search.results[1] == 706, "name search")
local items = FL.SearchItems()
assert(items[1].text:find("Demon Armor") and items[1].text:find("Rank 1") and items[1].text:find("ID: 706"), items[1].text)
FL.Search("1454")
assert(FL.search.done and FL.search.results[1] == 1454, "ID search")
FL.Add("Warlock", 706); FL.Add("Warlock", 1454)
assert(FL.Describe(11735):find("Rank 5"), "rank loaded later")
local exported = FL.Export("Warlock")
assert(exported == "LUF1:Warlock:706,1454", exported)
FL.Remove("Warlock", 1454)
assert(#FL.Items("Warlock") == 1, "remove")
local imported = FL.Import(exported)
assert(imported == "Warlock (2)" and FL.Get(imported)[1454], "import")
assert(not FL.Import("garbage"), "bad import rejected")
local tadb = ns.db.units.target.auras
tadb.buffList, tadb.buffListMode = "Warlock", "include"
tadb.debuffList, tadb.debuffListMode = "Warlock (2)", "exclude"
pdb.topright.enabled, pdb.topright.type, pdb.topright.list = true, "buff", "Warlock"
ns:ApplyKey("target"); ns:ApplyKey("player")
local tc = ns.UF.frames.target.auraContainer
assert(tc.groups.buffs.cf.includeSpellIDs[706] and tc.groups.debuffs.cf.excludeSpellIDs[1454], "aura group filter lists")
assert(ns.UF.frames.player.squareContainer.slots.topright.ids[706], "square takes spells from a list")
FL.Add("Warlock", 172)
assert(ns.UF.frames.target.auraContainer ~= tc, "list change rebuilds the container")
FL.Rename("Warlock", "Lock")
assert(tadb.buffList == "Lock" and pdb.topright.list == "Lock", "rename follows references")
FL.Delete("Lock")
assert(tadb.buffList == "" and pdb.topright.list == "", "delete clears references")
FL.selected = "Warlock (2)"
FL.Search("")
print("filters ok")

-- borders: mouseover and aggro, debuff border as an aura slot
local p1f = ns.UF.frames.party1
ns.db.units.party.borders.aggro = true
ns:ApplyKey("party")
ns.Borders.Update(p1f)
assert(p1f.border.shown and p1f.border.edges[1].shown, "aggro border on party1")
local plf = ns.UF.frames.player
assert(not plf.border.shown, "no border without hover")
plf.scripts.OnEnter(plf)
assert(plf.border.shown, "mouseover border")
plf.scripts.OnLeave(plf)
assert(not plf.border.shown, "mouseover border gone")
assert(plf.borderContainer and plf.borderContainer.slots.border.filter == "HARMFUL|RAID", "debuff border slot")
ns.db.units.player.borders.debuff = "all"; ns:ApplyKey("player")
assert(plf.borderContainer.slots.border.filter == "HARMFUL", "debuff border: all")
ns.db.units.player.borders.debuff = "off"; ns:ApplyKey("player")
assert(not plf.borderContainer, "debuff border off")
print("borders ok")

-- highlight: mouseover, target (secret-safe), debuff tint as an aura slot
local hdb = ns.db.units.player.highlight
hdb.mouseover, hdb.debuff = true, "own"
ns:ApplyKey("player")
plf.scripts.OnEnter(plf)
assert(plf.highlight.shown and plf.highlight.tex.alpha == hdb.alpha, "mouseover highlight")
plf.scripts.OnLeave(plf)
assert(not plf.highlight.shown, "highlight off after leaving")
assert(plf.highlightContainer.slots.highlight.filter == "HARMFUL|RAID", "debuff highlight slot")
local thdb = ns.db.units.target.highlight
thdb.target = true
ns:ApplyKey("target")
local tfr = ns.UF.frames.target
assert(tfr.highlight.shown and tfr.highlight.tex.alpha == thdb.alpha, "target frame highlighted as target")
hdb.mouseover, hdb.debuff, thdb.target = false, "off", false
ns:ApplyKey("player"); ns:ApplyKey("target")
print("highlight ok")

-- class power: points fill themselves from the (secret) value, never compared
local cpf = ns.UF.frames.player.classPower
assert(cpf and not cpf.shown, "warrior: no class power row")
local unitClass, powerMax, unitPower = UnitClass, UnitPowerMax, UnitPower
UnitClass = function(u) if u == "player" then return "Rogue", "ROGUE" end return unitClass(u) end
UnitPowerMax = function(u, pt) if u == "player" and pt == 4 then return 5 end return powerMax(u, pt) end
UnitPower = function(u, pt) if pt == 4 then return secret(3) end return unitPower(u, pt) end
GetComboPoints = function(u, t) return secret(3) end   -- Forever: combo points on the target
if not RETAIL then
    -- Forever: combo points belong to the target, so they sit on the target frame (as in Luna)
    ns.ClassPower.Update(ns.UF.frames.player)
    assert(not cpf.shown, "Forever: no combo points on the player frame")
    local tcp = ns.UF.frames.target.classPower
    ns.UF.Layout(ns.UF.frames.target)
    assert(tcp and tcp.shown and tcp.count == 5 and tcp.points[3].value == 3, "combo points on the target frame")
    -- secret value: empty points invisible, the filled ones show
    assert(tcp.points[5].bg.vertexColor[4] == 0, "secret: empty points hidden")
    -- readable 0: the whole row hides; readable 2: shown with its empty points
    local gcp = GetComboPoints
    GetComboPoints = function() return 0 end
    ns.ClassPower.Update(ns.UF.frames.target)
    assert(not tcp.shown, "no combo points: no row on the target")
    GetComboPoints = function() return 2 end
    ns.ClassPower.Update(ns.UF.frames.target)
    assert(tcp.shown and tcp.points[2].value == 2, "two combo points shown")
    GetComboPoints = gcp
    ns.ClassPower.Update(ns.UF.frames.target)
    assert(ns.ClassPower.Reserved(ns.UF.frames.player, "ABOVE") == 0, "player frame keeps no room for them")
    -- the option puts them back on the player frame
    ns.db.units.player.classPower.comboOnTarget = false
    ns.UF.Layout(ns.UF.frames.target)
    assert(not tcp.shown, "option off: target frame row gone")
else
    assert(not ns.UF.frames.target.classPower, "Retail: combo points stay with the player")
end
ns.ClassPower.Update(ns.UF.frames.player)
assert(cpf.shown and cpf.count == 5 and cpf.points[5].shown and not cpf.points[6].shown, "five combo points")
local p3, p4 = cpf.points[3], cpf.points[4]
assert(p3.value == 3 and p3.max == 3 and p4.min == 3 and p4.max == 4, "point 3 full, point 4 empty")
-- below the frame: points directly on the frame, the cast bar below them
local pldb = ns.db.units.player
pldb.classPower.position = "BELOW"
ns.UF.Layout(ns.UF.frames.player)
assert(cpf.point[3] == "BOTTOMLEFT" and cpf.point[5] == -1, "class power directly under the frame")
local cbp = ns.UF.frames.player.castBar.point
assert(cbp[5] == -1 - (pldb.classPower.height + 1), "cast bar below the class power: " .. tostring(cbp[5]))
pldb.classPower.position = "ABOVE"
ns.UF.Layout(ns.UF.frames.player)
assert(ns.UF.frames.player.castBar.point[5] == -1, "cast bar back on the frame")
UnitClass = function(u) if u == "player" then return "Paladin", "PALADIN" end return unitClass(u) end
UnitPowerMax = function(u, pt) if u == "player" and pt == 9 then return RETAIL and 5 or 0 end return powerMax(u, pt) end
ns.ClassPower.Update(ns.UF.frames.player)
if RETAIL then
    assert(cpf.shown and cpf.count == 5, "Retail: holy power")
else
    assert(not cpf.shown, "Forever: paladins have no holy power")
end
UnitClass, UnitPowerMax, UnitPower = unitClass, powerMax, unitPower
ns.ClassPower.Update(ns.UF.frames.player)
assert(not cpf.shown, "back to warrior")
assert(ns:IsBlizzardHidden("classpower") and PaladinPowerBarFrame.shown == false, "Blizzard's class bar hidden")
ns.db.units.player.classPower.comboOnTarget = true
ns.UF.Layout(ns.UF.frames.target)
-- shaman: the class power row shows four totem timers that run down by themselves
do
    local pf = ns.UF.frames.player
    local unitClass = UnitClass
    UnitClass = function(u) if u == "player" then return "Shaman", "SHAMAN" end return unitClass(u) end
    GetTotemInfo = function(slot) return secret(slot == 2), "Totem", 0, 0, 136098 end
    GetTotemDuration = function(slot)
        return { slot = slot, GetRemainingDuration = function() return slot == 2 and secret(83.4) or 0 end }
    end
    ns.ClassPower.Update(pf)
    local holder = pf.classPower
    assert(holder.shown and holder.count == 4, "four totem bars")
    assert(holder.points[2].duration and holder.points[2].duration.slot == 2, "earth totem timer runs")
    assert(holder.points[2].fill.alpha == 1 and holder.points[1].fill.alpha == 0, "fill only where a totem is")
    -- time left: the secret seconds go straight into the text, empty slots stay invisible
    local t2 = holder.points[2].time
    assert(t2.shown and t2.text == "83" and t2.alpha == 1, "earth totem time left: " .. tostring(t2.text))
    assert(holder.points[1].time.alpha == 0, "no time on an empty slot")
    tick()
    assert(t2.text == "83", "ticker keeps the time")
    ns.db.units.player.classPower.totemTimer = false
    ns.ClassPower.Update(pf)
    assert(not t2.shown, "option off: no time")
    ns.db.units.player.classPower.totemTimer = true
    UnitClass, GetTotemInfo, GetTotemDuration = unitClass, nil, nil
    ns.ClassPower.Update(pf)
    assert(not holder.shown, "warrior again: no row")
    print("totems ok")
end
print("class power ok")

-- five second rule: a mana drop starts the spark, it runs 5 s along the bar (Forever only)
do
    local now = 100
    local getTime = GetTime
    GetTime = function() return now end
    local mana = 80
    UnitPower = function(u, pt) if u == "player" then return mana end return unitPower(u, pt) end
    fire("UNIT_POWER_UPDATE", "player")
    mana = 60
    fire("UNIT_POWER_UPDATE", "player")
    local pf = ns.UF.frames.player
    now = 102.5
    for _, w in ipairs(frames) do
        if w.scripts.OnUpdate then w.scripts.OnUpdate(w, 0.01) end
    end
    local spark = pf.powerBar.fiveSecond
    if RETAIL then
        assert(not (spark and spark.shown), "Retail: no five second rule")
    else
        assert(spark and spark.shown, "spark runs after spending mana")
        now = 106
        tick()
        assert(not spark.shown, "spark gone after 5 s")
        -- secret mana: the spell's mana cost starts it
        UnitPower = unitPower
        C_Spell = C_Spell or {}
        local getCost = C_Spell.GetSpellPowerCost
        C_Spell.GetSpellPowerCost = function(id)
            if id == 133 then return { { type = 0, name = "MANA", cost = 30, costPercent = 0 } } end
            if id == 78 then return { { type = 1, name = "RAGE", cost = 15, costPercent = 0 } } end
        end
        now = 200
        fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 78)
        tick()
        assert(not spark.shown, "rage spell: no spark")
        fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 133)
        now = 201
        for _, w in ipairs(frames) do
            if w.scripts.OnUpdate then w.scripts.OnUpdate(w, 0.01) end
        end
        assert(spark.shown, "mana spell starts the spark with secret mana")
        now = 210
        tick()
        C_Spell.GetSpellPowerCost = getCost
    end
    UnitPower, GetTime = unitPower, getTime
end
print("five second rule ok")

-- combat text: damage, crit, heal, miss; secret amounts go straight to the text
local ctx = plf.combatText
for _, w in ipairs(frames) do
    if w.events.UNIT_COMBAT == "player" then
        w.scripts.OnEvent(w, "UNIT_COMBAT", "player", "WOUND", "", secret(123), 1)
    end
end
assert(ctx.text.shown and ctx.text.text == "-123", "damage text: " .. tostring(ctx.text.text))
ns.CombatText.Show(plf, "HEAL", "CRITICAL", 50)
assert(ctx.text.text == "+50", "heal text")
MISS = "Miss"
ns.CombatText.Show(plf, "MISS", "", 0)
assert(ctx.text.text == "Miss", "miss text")
ns.CombatText.Show(plf, "WOUND", "ABSORB", 0)
assert(ctx.text.text == "Absorb", "absorbed hit shows the reason")
ctx.scripts.OnUpdate(ctx, 5)
assert(not ctx.text.shown, "combat text fades out")
print("combat text ok")

-- party targets: party1target hangs on party1, off by default, polled
local pt = ns.UF.frames.party1target
assert(pt and pt.key == "partytarget" and pt.anchorFrame == ns.UF.frames.party1, "party target frame")
assert(not pt.shown, "party targets off by default")
assert(pt.globalEvents.scripts.OnUpdate, "party target is polled")
ns.db.units.partytarget.enabled = true
units.party1target = true
ns:ApplyKey("partytarget")
assert(pt.driver and pt.shown, "party target shown with its unit, hides in raid")
ns.db.units.partytarget.enabled = false
units.party1target = nil
ns:ApplyKey("partytarget")
print("party target ok")

-- main tank / assist: frames follow the raid roles (10th value of the roster)
local mt1, mtt1, ma1 = ns.UF.frames.maintank1, ns.UF.frames.maintanktarget1, ns.UF.frames.mainassist1
assert(mt1 and mt1.unit == "none" and not mt1.shown, "no main tank outside a raid")
local rosterInfo = GetRaidRosterInfo
GetRaidRosterInfo = function(i)
    local role = (i == 3 and "MAINTANK") or (i == 5 and "MAINASSIST") or nil
    return "Member" .. i, 0, 1, 60, "Warrior", "WARRIOR", "", true, false, role
end
raidMode = true
ns.AssignRaidRoles()
assert(mt1.unit == "raid3" and mtt1.unit == "raid3target" and ma1.unit == "raid5", "roles assigned")
assert(ns.UF.frames.maintank2.unit == "none", "only one main tank")
assert(mtt1.globalEvents.scripts.OnUpdate and mtt1.anchorFrame == mt1, "main tank target polled, next to its tank")
raidMode = false
ns.AssignRaidRoles()
assert(mt1.unit == "none", "roles cleared outside a raid")
GetRaidRosterInfo = rosterInfo
print("main tank ok")

-- raid frames in a party: group 1 shows you and party1-4, party frames step aside
local rdb2 = ns.db.units.raid
rdb2.showInParty = true
ns:ApplyKey("raid")
local r1, r2, r6 = ns.UF.frames.raid1, ns.UF.frames.raid2, ns.UF.frames.raid6
assert(r1.unit == "player" and r2.unit == "party1" and r6.unit == "raid6", "raid frames bound to the party")
assert(r1.raidGroup == 1 and r2.raidSlot == 2, "party in raid group 1")
assert(ns.UF.frames.party1.driver:find("%[group:party%] hide"), "party frames hide while raid frames show the party")
raidMode = true
ns.UF.ArrangeRaid()
assert(r1.unit == "raid1" and r2.unit == "raid2", "back to raid units in a raid")
raidMode = false
rdb2.showInParty = false
ns:ApplyKey("raid")
assert(r1.unit == "raid1" and not ns.UF.frames.party1.driver:find("group:party"), "option off")
print("raid in party ok")

-- focus: our frame replaces Blizzard's, with auras and a cast bar
units.focus = true
fire("PLAYER_FOCUS_CHANGED")
local ff = ns.UF.frames.focus
ns.UF.Watch(ff)
assert(ff.shown and ff.auraContainer and ff.auraContainer.unitSet == "focus" and ff.castBar, "focus frame")
assert(ns:IsBlizzardHidden("focus") and FocusFrame.parent ~= UIParent, "Blizzard's focus frame hidden")
assert(not ns.UF.frames.focustarget.shown, "focus target off by default")
units.focus = nil
print("focus ok")

-- colors page: an override changes the class colour in place, reset restores it
ns.SetColor("class.WARRIOR", 1, 0, 0)
assert(ns.colors.class.WARRIOR[1] == 1 and ns.colors.class.WARRIOR[2] == 0, "class colour override")
assert(plf.healthBar.color[1] == 1 and plf.healthBar.color[2] == 0, "player bar uses the new colour")
ns.SetColor("reaction.4", 0, 0, 1)
assert(ns.colors.reaction[4][3] == 1, "reaction colour override")
ns.ResetColors()
assert(ns.colors.class.WARRIOR[1] == 0.78 and ns.colors.reaction[4][1] == 0.9, "colours reset")
-- incoming heal colours from the Colors page
do
    local f = ns.UF.frames.player
    ns.SetColor("heal.own", 0.1, 0.2, 0.9)
    ns.UF.Layout(f)
    if f.heal then
        assert(f.heal.own.statusColor == nil or f.heal.own.statusColor[3] == 0.9, "own heals use the chosen colour")
    end
    assert(ns.colors.heal.own[3] == 0.9, "own heal colour set")
    ns.ResetColors()
    assert(ns.colors.heal.own[3] == 0.10, "own heal colour reset")
end
print("colors ok")

-- fonts: the client's, the shipped ones; tag texts with X/Y offset
assert(#ns.FontList() >= 12 and ns.Font() == STANDARD_TEXT_FONT or ns.Font():find("FRIZQT"), "default font")
ns.db.font = "Bangers"
assert(ns.Font():find("Media\\Fonts\\Bangers.ttf"), "chosen font: " .. ns.Font())
ns.db.font = "Nope"
assert(not ns.Font():find("Bangers"), "unknown font falls back")
ns.db.font = "Default"
local htags = ns.db.units.player.tags.healthBar
htags.leftX, htags.leftY, htags.rightY = 5, 3, -2
ns.UF.Layout(ns.UF.frames.player)
local ht = ns.UF.frames.player.healthBar.text
assert(ht.right.point[5] == -2, "right text Y offset")
htags.leftX, htags.leftY, htags.rightY = nil, nil, nil
ns.UF.Layout(ns.UF.frames.player)
-- fonts are set again later (a font file that was not loaded yet leaves the text empty)
do
    local fs = ns.UF.frames.player.powerBar.text.left
    local calls = {}
    local setFont = fs.SetFont
    fs.SetFont = function(self, path, size, flags) table.insert(calls, path); return true end
    ns.db.font = "Bangers"
    ns.RefreshFonts()
    assert(#calls == 2 and calls[1] ~= calls[2] and calls[2]:find("Bangers"), "refresh: another font first, then its own")
    fs.SetFont = setFont
    ns.db.font = "Default"
    ns.RefreshFonts()
    ns.PreloadFonts()
end
print("fonts and tag offsets ok")

-- bar order: the empty bar moved to the top of the target frame
do
    local tdb, tf = ns.db.units.target, ns.UF.frames.target
    tdb.emptyBar.enabled = true
    ns.UF.Layout(tf)
    assert(tf.healthBar.point[5] == -1 and tf.emptyBar.point[5] < tf.powerBar.point[5], "usual order: health, power, empty")
    tdb.emptyBar.order = 1
    ns.UF.Layout(tf)
    assert(tf.emptyBar.point[5] == -1, "empty bar on top")
    assert(tf.healthBar.point[5] < -1 and tf.powerBar.point[5] < tf.healthBar.point[5], "health and power below it")
    tdb.emptyBar.order, tdb.emptyBar.enabled = nil, false
    ns.UF.Layout(tf)
    print("bar order ok")
end

-- druid mana bar: shown in cat form (energy), gone in caster form, even in combat
do
    local pf = ns.UF.frames.player
    local unitClass, powerType = UnitClass, UnitPowerType
    UnitClass = function(u) if u == "player" then return "Druid", "DRUID" end return unitClass(u) end
    UnitPowerType = function() return 3, "ENERGY" end
    ns.UF.UpdatePower(pf)
    assert(pf.druidShown and pf.druidBar.shown, "cat form: mana bar shown")
    assert(pf.druidBar.point[5] < pf.powerBar.point[5], "below the power bar")
    UnitPowerType = function() return 0, "MANA" end
    ns.UF.UpdatePower(pf)
    assert(not pf.druidShown and not pf.druidBar.shown, "caster form: gone")
    UnitClass, UnitPowerType = unitClass, powerType
    ns.UF.Layout(pf)
    assert(not pf.druidBar.shown, "warrior: no druid bar")
    print("druid bar ok")
end

-- indicators: raid mark (secret index), leader (secret bool), master looter, pvp, elite
local tgf = ns.UF.frames.target
ns.Indicators.Update(tgf)
assert(tgf.indicators.icons.raidTarget.shown and tgf.indicators.icons.raidTarget.cell == 8, "raid mark")
-- the elite dragon is off by default (the level text shows + / R / B); on, it shows
assert(not ns.db.units.target.indicators.elite.enabled and not tgf.indicators.icons.elite.shown, "elite dragon off by default")
ns.db.units.target.indicators.elite.enabled = true
ns.Indicators.Update(tgf)
assert(tgf.indicators.icons.elite.shown and tgf.indicators.icons.elite.atlas:find("Winged"), "elite dragon")
local eliteTex, eliteDb = tgf.indicators.icons.elite, ns.db.units.target.indicators.elite
assert(eliteDb.side == "RIGHT" and eliteTex.tc[1] == 1 and eliteTex.tc[2] == 0, "right side: dragon mirrored within the atlas piece")
eliteDb.flip, eliteDb.x, eliteDb.y = true, 7, -3
for _ = 1, 3 do ns.Indicators.Update(tgf) end
assert(eliteTex.tc[1] == 0 and eliteTex.tc[2] == 1, "mirror option turns it back, and it stays on every update")
ns.Indicators.Layout(tgf)
assert(eliteTex.tc[1] == 0, "still turned after a layout")
eliteDb.flip = false
for _ = 1, 3 do ns.Indicators.Update(tgf) end
assert(eliteTex.tc[1] == 1, "unticking mirror turns it back")
-- config mode: the dragon shows on any unit so it can be placed
do
    local classify = UnitClassification
    UnitClassification = function() return "normal" end
    ns.Indicators.Update(tgf)
    assert(not eliteTex.shown, "no dragon on a normal unit")
    ns.unlocked = true
    ns.Indicators.Update(tgf)
    assert(eliteTex.shown and eliteTex.atlas:find("Gold"), "config mode previews the dragon")
    ns.unlocked = false
    UnitClassification = classify
    ns.Indicators.Update(tgf)
end
eliteDb.flip = true
assert(eliteTex.point[4] == 7 and eliteTex.point[5] == -3, "elite offset")
eliteDb.flip, eliteDb.x, eliteDb.y = nil, nil, nil
ns.Indicators.Layout(tgf)
ns.Indicators.Update(p1f)
assert(p1f.indicators.icons.leader.alpha == 1, "party1 leads")
ns.Indicators.Update(plf)
assert(plf.indicators.icons.leader.alpha == 0, "player not leader")
assert(plf.indicators.icons.masterLooter.alpha == 1, "player is master looter")
ns.db.units.player.indicators.pvp.enabled = true; ns:ApplyKey("player")
assert(plf.indicators.icons.pvp.shown and plf.indicators.icons.pvp.atlas:find("Horde"), "pvp icon")
assert(p1f.indicators.icons.role.shown and p1f.indicators.icons.role.atlas == "roleicon-tiny-healer", "healer role icon")
assert(not plf.indicators.icons.role.shown, "no role, no icon")
assert(plf.indicators.icons.assistant.alpha == 1 and p1f.indicators.icons.assistant.alpha == 0, "raid assistant icon")
assert(p1f.indicators.icons.mainTank.alpha == 1 and p1f.indicators.icons.mainAssist.alpha == 0, "main tank icon")
assert(plf.indicators.icons.mainTank.alpha == 0, "player is no main tank")
SlashCmdList.LIZUF("unlock")
assert(p1f.indicators.icons.raidTarget.cell == 8, "config mode shows one mark, not the sheet")
local markOf = GetRaidTargetIndex
GetRaidTargetIndex = function() return secret(5) end
ns.Indicators.Update(p1f)
assert(p1f.indicators.icons.raidTarget.cell == 5, "config mode shows the real mark (moon)")
GetRaidTargetIndex = markOf
SlashCmdList.LIZUF("lock")
local tl = ns.db.units.party.squares.topleft
tl.enabled, tl.type, tl.texture, tl.spells = true, "buff", true, "706"
ns:ApplyKey("party")
SlashCmdList.LIZUF("unlock")
ns.Squares.Update(p1f)
assert(not p1f.squares.topleft.tex.shown, "no placeholder for aura squares in config mode")
local p3f = ns.UF.frames.party3
assert(p3f.unit == "player" and p3f.squareContainer.unitSet == "player", "stand-in frame's squares show the player's auras")
SlashCmdList.LIZUF("lock")
ns.Squares.Update(p1f)
assert(p3f.unit == "party3" and p3f.squareContainer.unitSet == "party3", "squares back on the real unit")
tl.enabled = false
print("indicators ok")

-- status icon: resting -> Zzz, combat -> swords
local st = ns.UF.frames.player.status
fire("PLAYER_UPDATE_RESTING")
assert(st.rest.shown and not st.combat.shown and st.anim.playing, "resting icon")
fire("PLAYER_REGEN_DISABLED")
assert(st.combat.shown and not st.rest.shown, "combat icon")
fire("PLAYER_REGEN_ENABLED")
assert(st.rest.shown and not st.combat.shown, "back to resting")
print("status icon ok")

-- tags with arguments
local fs = newWidget("FontString")
ns.Tags.Render(fs, "[shortname:3] [color:ff0000]x[nocolor] [smartlevel] [guild] [xp] [percxp] [afk][combat]", "player")
print("tags: " .. fs.text)
assert(fs.text:find("^Thr "), "shortname")
ns.Tags.Render(fs, "[smarthealth] [ssmarthealth] [shp]", "player")
print("number tags: " .. fs.text)
ns.Tags.Render(fs, "[name] [resting]", "player")
assert(fs.text == "Thrall (Resting)", "resting tag: " .. fs.text)
ns.Tags.Render(fs, "[resting]", "target")
assert(fs.text == "", "resting only for the player")
ns.Tags.Render(fs, "[statuscolor][name]", "player")
assert(fs.text == "|cff33dd33Thrall", "statuscolor resting: " .. fs.text)

-- casts (target: all secret)
targetCasting = true
fire("UNIT_SPELLCAST_START", "target")
fire("UNIT_SPELLCAST_START", "player")
tick()
local tcb = ns.UF.frames.target.castBar
print("target cast: " .. tostring(tcb.name.text) .. " " .. tostring(tcb.time.text) .. " shown=" .. tostring(tcb.shown))
assert(tcb.shown and tcb.name.text == "Fireball" and tcb.time.text == "1.2", "target cast bar")
targetCasting = false
fire("UNIT_SPELLCAST_STOP", "target")
fire("UNIT_SPELLCAST_FAILED", "player")
assert(not tcb.shown and not ns.UF.frames.player.castBar.shown, "cast bars hidden")

-- config mode and dragging
SlashCmdList.LIZUF("unlock")
assert(ns.UF.frames.party3.shown and ns.UF.frames.party3.unit == "player", "party stand-in")
ns.UF.frames.party3.scripts.OnDragStop(ns.UF.frames.party3)
ns.UF.frames.partypet2.scripts.OnDragStop(ns.UF.frames.partypet2)
SlashCmdList.LIZUF("lock")
assert(ns.UF.frames.party3.unit == "party3" and not ns.UF.frames.party3.shown, "party back")

-- options window: open every page and use every control
SlashCmdList.LIZUF("")
local nav = {}
for _, w in ipairs(frames) do
    if w.kind == "Button" and w.sel then table.insert(nav, w) end
end
assert(#nav >= 11, "navigation buttons: " .. #nav)
local used = 0
local function use(w)
    if w.check then
        w.check:SetChecked(not w.check:GetChecked())
        w.check.scripts.OnClick(w.check)
        w.check:SetChecked(not w.check:GetChecked())
        w.check.scripts.OnClick(w.check)
    elseif w.slider then
        w.slider:SetValue(((w.slider.min or 0) + (w.slider.max or 1)) / 2)
        -- typed value: out of range gets clamped to max
        w.valueBox:SetText("99999")
        w.valueBox.scripts.OnEnterPressed(w.valueBox)
        assert(w.slider.value == w.slider.max, "typed value clamped")
        if (w.slider.max or 0) <= 1 then
            w.valueBox:SetText("0,35")
            w.valueBox.scripts.OnEnterPressed(w.valueBox)
            assert(math.abs(w.slider.value - 0.35) < 0.001, "decimal typed: " .. tostring(w.slider.value))
        end
    elseif w.dropdown then
        w.dropdown:GenerateMenu()
        local r = w.dropdown.radios[1]
        if r then r.set() end
    elseif w.edit then
        local old = w.edit:GetText() or ""
        w.edit:SetText(tonumber(old) and "25" or (old .. " [perhp]"))
        w.edit.scripts.OnEnterPressed(w.edit)
    else
        return
    end
    used = used + 1
end
local tabsSeen = 0
for _, btn in ipairs(nav) do
    btn.scripts.OnClick(btn)
    -- click every tab of this page
    local tabs = {}
    for _, w in ipairs(frames) do
        if w.tabId and w.shown then table.insert(tabs, w) end
    end
    for _, t in ipairs(tabs) do
        t.scripts.OnClick(t)
        tabsSeen = tabsSeen + 1
    end
end
assert(tabsSeen >= 60, "tabs clicked: " .. tabsSeen)
for _, w in ipairs(frames) do
    if w.check or w.slider or w.dropdown or w.edit then use(w) end
end
-- colors page: a swatch opens the colour picker, picking stores the colour
local picked
ColorPickerFrame = {
    SetupColorPickerAndShow = function(_, info) picked = info end,
    GetColorRGB = function() return 0.1, 0.2, 0.3 end,
    GetPreviousValues = function() return 0.78, 0.61, 0.43 end,
}
local swatches, warrior, emptySwatch = {}, nil, nil
for _, w in ipairs(frames) do
    if w.swatch then
        table.insert(swatches, w)
        if w.label.text == "Warrior" then warrior = w end
        if w.label.text == "Background colour" and not emptySwatch then emptySwatch = w end
    end
end
assert(#swatches >= 29 and warrior and emptySwatch, "colour swatches: " .. #swatches)
warrior.swatch.scripts.OnClick(warrior.swatch)
picked.swatchFunc()
assert(ns.colors.class.WARRIOR[1] == 0.1 and ns.db.colors["class.WARRIOR"], "colour picked")
picked.cancelFunc()
assert(ns.colors.class.WARRIOR[1] == 0.78, "cancel restores the colour")
ns.ResetColors()
-- empty bar: its background colour comes from its own swatch
emptySwatch.swatch.scripts.OnClick(emptySwatch.swatch)
picked.swatchFunc()
assert(ns.db.units.player.emptyBar.color[1] == 0.1, "empty bar colour picked")
ns.db.units.player.emptyBar.enabled = true
ns:ApplyKey("player")
local eb = ns.UF.frames.player.emptyBar
assert(eb.shown and (eb.text.center.text or ""):find("^Thrall"), "empty bar shows its texts: " .. tostring(eb.text.center.text))
ns.db.units.player.emptyBar.enabled = false
ns:ApplyKey("player")
assert(not eb.shown, "empty bar off")

-- filters page: search, add from the result list, remove from the list
FL.Search("Life")
for _ = 1, 5 do tick() end
local lists = {}
for _, w in ipairs(frames) do if w.rows then table.insert(lists, w) end end
assert(#lists == 2, "two spell lists on the filters page")
-- the page shows the search results first ("Add aura"), the list's auras below
lists[1]:Refresh()
assert(lists[1].rows[1].shown and lists[1].rows[1].item.id == 1454, "search result row")
lists[1].rows[1].button.scripts.OnClick(lists[1].rows[1].button)
assert(FL.Get(FL.selected)[1454], "added from the result row")
lists[1]:Refresh()
assert(lists[1].rows[1].button.text == "Added", "result marked as added")
lists[2]:Refresh()
local before = #FL.Items(FL.selected)
lists[2].rows[1].button.scripts.OnClick(lists[2].rows[1].button)
assert(#FL.Items(FL.selected) == before - 1, "removed from the list row")
lists[1].next.scripts.OnClick(lists[1].next)
lists[1].prev.scripts.OnClick(lists[1].prev)
print("filters page ok")
assert(ns:IsBlizzardHidden("playercast"), "player cast bar was hidden")
print("options: " .. #nav .. " pages, " .. tabsSeen .. " tabs, " .. used .. " controls used")
dump()

-- minimap button
local wasUnlocked = ns.unlocked
LizUFMinimapButton.scripts.OnMouseUp(LizUFMinimapButton, "RightButton")
assert(ns.unlocked ~= wasUnlocked, "right click toggles lock")
LizUFMinimapButton.scripts.OnMouseUp(LizUFMinimapButton, "RightButton")
assert(ns.unlocked == wasUnlocked, "right click toggles back")
LizUFMinimapButton.scripts.OnClick(LizUFMinimapButton, "LeftButton")
LizUFMinimapButton.scripts.OnDragStart(LizUFMinimapButton)
tick()
LizUFMinimapButton.scripts.OnDragStop(LizUFMinimapButton)
LizUF_OnAddonCompartmentClick()

SlashCmdList.LIZUF("profile Raid")
SlashCmdList.LIZUF("profile")
SlashCmdList.LIZUF("reset")
assert(SLASH_LIZUF1 == "/luf" and SLASH_LIZUF2 == "/lzuf", "slash commands: /luf, old /lzuf kept")
SlashCmdList.LIZUF("pet")
C_UnitAuras = { GetAuraDataByIndex = function(unit, i, filter)
    if i == 1 then return { spellId = 19740, name = "Blessing of Might" } end
    if i == 2 and filter == "HELPFUL" then return { spellId = 1459, name = "Arcane Intellect" } end
end }
SlashCmdList.LIZUF("buffs")

-- debug log: a failing handler is caught and reported, the others still run
do
    ns.ClearErrors()
    local ran = false
    ns:RegisterEvent("LUF_TEST_EVENT", function() error("boom") end)
    ns:RegisterEvent("LUF_TEST_EVENT", function() ran = true end)
    fire("LUF_TEST_EVENT")
    fire("LUF_TEST_EVENT")
    assert(ran, "the next handler still runs")
    local errs = ns.Errors()
    assert(#errs == 1 and errs[1].count == 2 and errs[1].msg:find("boom"), "error logged once, counted twice")
    -- a broken tag is logged too, the text stays empty
    ns.Tags.methods.broken = function() error("bad tag") end
    local fs = ns.UF.frames.player.healthBar.text.center
    ns.Tags.Render(fs, "[broken]", "player")
    assert(#ns.Errors() == 2 and ns.Errors()[2].where == "tag", "tag error logged")
    local report = ns.DebugReport()
    assert(report:find("Lizzarick's Unit Frames") and report:find("boom") and report:find("x2"), "report")
    SlashCmdList.LIZUF("debug")
    assert(LizUFDebugWindow and LizUFDebugWindow.shown, "debug window")
    SlashCmdList.LIZUF("debug clear")
    assert(#ns.Errors() == 0, "cleared")
    ns.Tags.methods.broken = nil
    -- the close buttons hide the windows directly (Blizzard's panel manager is locked in combat)
    ns.Options:Open()
    assert(LizUFOptionsFrame.shown, "options open")
    local closeBtn
    for _, w in ipairs(frames) do
        if w.kind == "Button" and w.parentFrame == LizUFOptionsFrame and w.template == "UIPanelCloseButton" then closeBtn = w end
    end
    assert(closeBtn and closeBtn.scripts.OnClick, "options close button")
    closeBtn.scripts.OnClick(closeBtn)
    assert(not LizUFOptionsFrame.shown, "close button hides the options")
    print("debug log ok")

-- surname (Forever): UnitName's second value; Retail keeps the plain name
do
    local unitName = UnitName
    UnitName = function(u) if u == "player" then return "Lizzarick", "Shamtest" end return unitName(u) end
    local fs = ns.UF.frames.player.healthBar.text.center
    ns.Tags.Render(fs, "[fullname]", "player")
    if RETAIL then
        assert(fs.text == "Lizzarick", "Retail: fullname is the name: " .. tostring(fs.text))
    else
        assert(fs.text == "Lizzarick Shamtest", "fullname: " .. tostring(fs.text))
        ns.Tags.Render(fs, "[surname]", "player")
        assert(fs.text == "Shamtest", "surname")
    end
    UnitName = unitName
    ns.Tags.Render(fs, "[fullname]", "player")
    assert(fs.text == "Thrall", "no surname: just the name")
    ns.Tags.Render(fs, "[fullname]", "target")
    assert(fs.text == "Name-target", "secret name still shown")
end

-- [br]: a line break; the text gets room for its lines
do
    local pf = ns.UF.frames.player
    local fs = pf.healthBar.text.center
    ns.Tags.Render(fs, "[name][br][perhp]", "player")
    assert(fs.text and fs.text:find("^Thrall\n"), "line break: " .. tostring(fs.text))
    local tdb = ns.db.units.player.tags.healthBar
    local old = tdb.center
    tdb.center = "[name][br][perhp]"
    ns.UF.Layout(pf)
    assert(fs.h > pf.healthBar.h or fs.h >= 2 * tdb.size, "two lines of room")
    assert(fs.wordWrap == true and fs.maxLines == 2, "font string allows two lines")
    tdb.center = old
    ns.UF.Layout(pf)
    assert(fs.wordWrap == false and fs.maxLines == 1, "single line again")
end

-- width limit (Luna): 50% of the bar, a long text wraps onto a second line;
-- the limited left text no longer leans on the right one
do
    local pf = ns.UF.frames.player
    local tdb = ns.db.units.player.tags.healthBar
    local left = pf.healthBar.text.left
    tdb.leftLimit = 50
    ns.UF.Layout(pf)
    local barWidth = ns.db.units.player.width - pf.barLeft - pf.barRight
    assert(left.w == math.floor(barWidth / 2) and left.wordWrap == true and left.maxLines == 2, "left text: half the bar, two lines")
    assert(left.point[1] == "LEFT", "limited left text keeps its own width")
    tdb.leftLimit = 0
    ns.UF.Layout(pf)
    assert(left.w == 0 and left.wordWrap == false and left.point[1] == "RIGHT", "no limit: one line, up to the right text")
    -- [perhpnum]: the percent without the sign
    local fs = pf.healthBar.text.center
    ns.Tags.Render(fs, "[perhp]|[perhpnum]", "player")
    assert(fs.text and fs.text:match("^%d+%%|%d+$"), "percent with and without sign: " .. tostring(fs.text))
end

-- raid pets: off by default; on, the pets that exist fill the first places
do
    local rdb = ns.db.units.raidpet
    local p1 = ns.UF.frames.raidpet1
    assert(p1 and p1.key == "raidpet" and not p1.shown, "raid pets exist, off by default")
    local unitExists = UnitExists
    UnitExists = function(u) if u == "raidpet3" or u == "raidpet7" then return true end return unitExists(u) end
    rdb.enabled = true
    ns:ApplyKey("raidpet")
    ns.UF.ArrangeRaidPets()
    local f3, f7 = ns.UF.frames.raidpet3, ns.UF.frames.raidpet7
    assert(f3.raidSlot == 1 and f7.raidSlot == 2, "existing pets packed: " .. tostring(f3.raidSlot) .. "," .. tostring(f7.raidSlot))
    assert(f3.point[4] == rdb.x and f7.point[5] == rdb.y - (rdb.height + rdb.spacing), "second pet below the first")
    assert(ns.UF.frames.raidpet1.raidSlot == 3, "missing pets queue behind")
    SlashCmdList.LIZUF("unlock")
    assert(ns.UF.frames.raidpet10.shown and not ns.UF.frames.raidpet11.shown, "config mode shows ten")
    SlashCmdList.LIZUF("lock")
    UnitExists = unitExists
    rdb.enabled = false
    ns:ApplyKey("raidpet")
    assert(not f3.shown, "off again")
    print("raid pets ok")
    -- click casting: every frame is offered to Clique & co.
    assert(ClickCastFrames and ClickCastFrames[ns.UF.frames.player] and ClickCastFrames[ns.UF.frames.raid5]
        and ClickCastFrames[ns.UF.frames.partyplayer], "frames registered for click casting")
end

-- class colour with a secret class (target of an NPC's target): the client's colour object
do
    local unitClass, unitIsPlayer, unitIsDead = UnitClass, UnitIsPlayer, UnitIsDead
    local cc = C_ClassColor
    UnitIsDead = function() return false end   -- the mock's target of target is dead
    UnitClass = function(u) if u == "targettarget" then return secret("Mage"), secret("MAGE") end return unitClass(u) end
    UnitIsPlayer = function(u) if u == "targettarget" then return true end return unitIsPlayer(u) end
    C_ClassColor = { GetClassColor = function(token)
        assert(reveal(token) == "MAGE", "secret class handed over")
        return { GetRGB = function() return secret(0.25), secret(0.78), secret(0.92) end,
            GenerateHexColor = function() return secret("ff3fc7eb") end }
    end }
    local tot = ns.UF.frames.targettarget
    ns.db.units.targettarget.healthBar.colorType = "class"
    ns.UF.UpdateHealth(tot)
    local col = tot.healthBar.statusColor or tot.healthBar.color
    assert(col and reveal(col[2]) == 0.78, "ToT health bar in the class colour: " .. tostring(col and reveal(col[2])))
    local fs = tot.healthBar.text.center
    ns.Tags.Render(fs, "[classcolor][name]", "targettarget")
    assert(fs.text and fs.text:find("^|cff3fc7eb"), "classcolor tag: " .. tostring(fs.text))
    UnitClass, UnitIsPlayer, C_ClassColor, UnitIsDead = unitClass, unitIsPlayer, cc, unitIsDead
    ns.UF.UpdateHealth(tot)
end

-- a dead unit: empty, grey bars (the client still reports some health/mana)
do
    local tot = ns.UF.frames.targettarget
    ns.UF.UpdateHealth(tot)
    ns.UF.UpdatePower(tot)
    local grey = ns.colors.offline
    local hc = tot.healthBar.statusColor or tot.healthBar.color
    assert(reveal(tot.healthBar.value) == 0 and hc and hc[1] == grey[1], "dead: empty grey health bar")
    if ns.db.units.targettarget.powerBar.enabled ~= false then
        assert(reveal(tot.powerBar.value) == 0, "dead: empty power bar")
    end
end

-- aura timers: yellow, red in the last 5 seconds (a step curve the client
-- evaluates), on a layer above the swipe; weapon enchants before the buffs
-- on the player; auras on raid frames
do
    local pdb = ns.db.units.player.auras
    local was = { pdb.buffs, pdb.debuffs }
    pdb.buffs, pdb.debuffs = true, true
    ns:ApplyKey("player")
    local pf = ns.UF.frames.player
    local c = pf.auraContainer
    local button = c and c.groups.buffs.button
    local opts = button and button.durationOptions
    assert(opts and opts.textColor and opts.textColor.property == 0, "timer colour bound to the time left")
    local pts = opts.textColor.curve.points
    assert(opts.textColor.curve.type == 1 and pts[1][1] == 0 and pts[2][1] == 5, "step curve: red below 5 s, then yellow")
    assert(c.enchants and c.enchants[0] and c.enchants[1] and c.enchants[2] and c.enchants[0].hidePermanent,
        "weapon enchants (main hand, off hand, ranged; temporary only)")
    pdb.weaponEnchants = false
    ns:ApplyKey("player")
    assert(not pf.auraContainer.enchants, "weapon enchants off")
    pdb.weaponEnchants, pdb.timerColors = true, false
    ns:ApplyKey("player")
    local b2 = pf.auraContainer.groups.buffs.button
    assert(b2.durationOptions and not b2.durationOptions.textColor, "timer colours off")
    pdb.timerColors = true
    pdb.buffs, pdb.debuffs = was[1], was[2]
    ns:ApplyKey("player")
    -- raid frames have auras now (off by default, small)
    assert(ns.Auras.supported.raid and ns.db.units.raid.auras.size == 12 and not ns.db.units.raid.auras.buffs, "raid auras")
end

-- clicks with Shift/Ctrl/Alt target through a macro (the client's click
-- bindings drop a modified "target" click); a unit change follows, click
-- casting bindings stay
do
    local f = ns.UF.frames.party1
    assert(f:GetAttribute("*type1") == "target", "plain click targets")
    for _, m in ipairs({ "shift-", "ctrl-", "alt-", "alt-ctrl-shift-" }) do
        assert(f:GetAttribute(m .. "type1") == "macro" and f:GetAttribute(m .. "macrotext1") == "/target party1",
            "modifier click targets: " .. m)
    end
    local mt = ns.UF.frames.maintank1
    if mt then
        mt:SetAttribute("ctrl-type1", "spell")   -- a click casting binding
        local unit = mt.realUnit or mt.unit
        ns.UF.SetUnit(mt, "raid7")
        assert(mt:GetAttribute("shift-macrotext1") == "/target raid7", "unit change: macro follows")
        assert(mt:GetAttribute("ctrl-type1") == "spell", "click casting binding kept")
        ns.UF.SetUnit(mt, unit)
    end
end

-- ready check icon: waiting / ready / not ready, kept a few seconds after
do
    local pf = ns.UF.frames.player
    local rc = pf.indicators.icons.readyCheck
    local status = "waiting"
    local getStatus = GetReadyCheckStatus
    GetReadyCheckStatus = function() return status end
    assert(ns.db.units.player.indicators.readyCheck.enabled, "ready check on by default")
    fire("READY_CHECK")
    assert(rc.shown and rc.texture:find("Waiting"), "ready check: waiting")
    status = "ready"
    fire("READY_CHECK_CONFIRM", "player")
    assert(rc.shown and rc.texture:find("Ready$"), "ready check: ready")
    status = nil
    fire("READY_CHECK_FINISHED")
    assert(rc.shown and rc.texture:find("Ready$"), "ready check: the answer stays a few seconds")
    local getTime = GetTime
    GetTime = function() return getTime() + 60 end
    fire("GROUP_ROSTER_UPDATE")
    assert(not rc.shown, "ready check: gone afterwards")
    GetTime, GetReadyCheckStatus = getTime, getStatus
end

-- auras inside the frame (old Luna raid frames): bottom corner, over the bars
do
    local tf = ns.UF.frames.target
    local au = ns.db.units.target.auras
    local was = au.position
    au.position = "INSIDE"
    ns:ApplyKey("target")
    local pt = tf.auraContainer and tf.auraContainer.point
    assert(pt and pt[1] == "BOTTOMLEFT" and pt[2] == tf and pt[3] == "BOTTOMLEFT", "auras inside the frame")
    au.position = was
    ns:ApplyKey("target")
end

-- [rested]: the rested experience as in Luna, nothing without rest
do
    local fs = ns.UF.frames.player.healthBar.text.center
    ns.Tags.Render(fs, "[xp][rested]", "player")
    assert(fs.text and fs.text:find("%(%+400%)$"), "rested experience: " .. tostring(fs.text))
    local exhaustion = GetXPExhaustion
    GetXPExhaustion = function() return nil end
    ns.Tags.Render(fs, "[xp][rested]", "player")
    assert(fs.text and not fs.text:find("%("), "no rest: nothing: " .. tostring(fs.text))
    GetXPExhaustion = exhaustion
    assert(ns.db.units.player.tags.xpBar.center == "[xp][rested] [percxp]", "default experience text shows the rest")
end

-- pet cast bar (Fire Bolt, Seduction ...)
do
    local pet = ns.UF.frames.pet
    assert(pet.castBar and ns.db.units.pet.castBar.enabled, "pet has a cast bar, on by default")
    local info = UnitCastingInfo
    UnitCastingInfo = function(u) if u == "pet" then return "Fire Bolt", "", 135809 end return info(u) end
    for _, w in ipairs(frames) do
        if w.events.UNIT_SPELLCAST_START == "pet" and w.scripts.OnEvent then w.scripts.OnEvent(w, "UNIT_SPELLCAST_START", "pet") end
    end
    assert(pet.castBar.shown and pet.castBar.name.text == "Fire Bolt", "pet cast shown")
    UnitCastingInfo = info
    ns.CastBar.Stop(pet)
end

-- player buffs cancel on a right click (the client's secure aura button does it);
-- Blizzard's buff frame can be hidden
do
    local adb = ns.db.units.player.auras
    local oldBuffs = adb.buffs
    adb.buffs = true
    adb.size = adb.size + 1   -- new signature: a new container
    ns.UF.Layout(ns.UF.frames.player)
    local c = ns.UF.frames.player.auraContainer
    local g = c and c.groups and c.groups.buffs
    assert(g and g.button.cancel == "RightButtonUp" and g.button.clicks == true, "player buffs cancel on right click")
    local tc = ns.UF.frames.target.auraContainer
    local tg = tc and tc.groups and tc.groups.buffs
    assert(not tg or (tg.button.cancel == nil and tg.button.clicks == false), "target buffs: clicks go to the frame")
    adb.size, adb.buffs = adb.size - 1, oldBuffs
    ns.UF.Layout(ns.UF.frames.player)
    ns.db.hideBlizzardBuffs = true
    ns:HideBlizzard("player")
    assert(ns:IsBlizzardHidden("buffs") and BuffFrame.shown == false, "Blizzard's buff frame hidden")
    ns.db.hideBlizzardBuffs = false
end

-- main tanks grow up / right (Luna's growth direction)
do
    local mdb = ns.db.units.maintank
    local m1, m2 = ns.UF.frames.maintank1, ns.UF.frames.maintank2
    ns:ApplyKey("maintank")
    assert(m2.point[5] == mdb.y - (mdb.height + mdb.spacing), "down by default")
    mdb.growth = "UP"
    ns:ApplyKey("maintank")
    assert(m2.point[5] == mdb.y + (mdb.height + mdb.spacing) and m2.point[4] == mdb.x, "grows up")
    mdb.growth = "RIGHT"
    ns:ApplyKey("maintank")
    local tdb = ns.db.units.maintanktarget
    local extra = tdb.enabled and (tdb.x + tdb.width) or 0
    assert(m2.point[4] == mdb.x + mdb.width + mdb.spacing + extra and m2.point[5] == mdb.y, "grows right, past the target")
    mdb.growth = nil
    ns:ApplyKey("maintank")
end

-- raid targets: the target of every raid member, next to the member's frame (polled)
do
    local rt = ns.UF.frames.raid7target
    assert(rt and rt.key == "raidtarget" and rt.anchorFrame == ns.UF.frames.raid7, "raid target frames exist")
    assert(not ns.db.units.raidtarget.enabled and not rt.shown, "off by default")
    ns.db.units.raidtarget.enabled = true
    ns:ApplyKey("raidtarget")
    assert(rt.point[2] == ns.UF.frames.raid7 and rt.point[3] == "TOPRIGHT", "right of the member's frame")
    assert(rt.globalEvents.scripts.OnUpdate, "raid targets are polled")
    assert(ns.db.units.raidtarget.indicators.raidTarget.enabled, "raid marks on raid targets")
    -- the raid groups make room for the targets
    local rdb, tdb = ns.db.units.raid, ns.db.units.raidtarget
    local gx1 = ns.UF.RaidGridOrigin(1)
    local gx2 = ns.UF.RaidGridOrigin(2)
    assert(gx2 - gx1 == rdb.width + tdb.x + tdb.width + rdb.groupSpacing, "group 2 leaves room for group 1's targets")
    ns.db.units.raidtarget.enabled = false
    ns:ApplyKey("raidtarget")
end

-- config mode: placeholder auras up to the max. counts, the real rows step aside
do
    local tf, adb = ns.UF.frames.target, ns.db.units.target.auras
    SlashCmdList.LIZUF("unlock")
    local p = tf.auraPreview
    assert(p and p.buffs.shown and p.buffs.icons and #p.buffs.icons >= adb.maxBuffs, "buff placeholders")
    local shown = 0
    for _, t in ipairs(p.debuffs.icons or {}) do if t.shown then shown = shown + 1 end end
    assert(shown == adb.maxDebuffs, "debuff placeholders: " .. shown)
    assert(not tf.auraContainer.shown, "real rows hidden meanwhile")
    adb.maxBuffs = 3
    ns:ApplyKey("target")
    shown = 0
    for _, t in ipairs(p.buffs.icons) do if t.shown then shown = shown + 1 end end
    assert(shown == 3, "preview follows the max. count: " .. shown)
    SlashCmdList.LIZUF("lock")
    assert(not p.buffs.shown and tf.auraContainer.shown, "locked: real rows back")
    adb.maxBuffs = 16
    ns:ApplyKey("target")
end

-- dispellable debuff border only on units you can help (not a poison on an enemy)
do
    local tf = ns.UF.frames.target
    local canAssist = UnitCanAssist
    UnitCanAssist = function(_, u) return secret(u ~= "target") end
    ns.Borders.Refresh(tf)
    assert(tf.borderContainer and tf.borderContainer.alpha == 0, "no debuff border on an enemy target")
    UnitCanAssist = function() return secret(true) end
    ns.Borders.Refresh(tf)
    if tf.borderContainer then assert(tf.borderContainer.alpha == 1, "debuff border on a friendly target") end
    UnitCanAssist = canAssist
end

-- filter page: a name typed and "Create" clicked without Enter still counts
do
    ns.Options:Open("filters")
    local nameBox
    for _, w in ipairs(frames) do
        if w.kind == "EditBox" and w.scripts.OnTextChanged and w.parentFrame and w.parentFrame.edit == w then
            local lbl = w.parentFrame
            if not nameBox then nameBox = w end
        end
    end
    assert(nameBox, "a live edit box")
    nameBox.text = "Typed only"
    nameBox.scripts.OnTextChanged(nameBox, true)
    local FL = ns.Filters
    local created = FL.Create
    local got
    FL.Create = function(n) got = n return created(n) end
    for _, w in ipairs(frames) do
        if w.kind == "Button" and w.text == "Create" and w.scripts.OnClick then w.scripts.OnClick(w) end
    end
    FL.Create = created
    assert(got == "Typed only" and FL.Get("Typed only"), "list created from the typed name: " .. tostring(got))
    FL.Delete("Typed only")
    ns.Options:Toggle()
end

-- range for targets: measured with one of your spells (also enemies)
do
    local tf = ns.UF.frames.target
    local cls, known, inr, canAttack = UnitClass, IsPlayerSpell, C_Spell and C_Spell.IsSpellInRange, UnitCanAttack
    C_Spell = C_Spell or {}
    UnitClass = function(u) if u == "player" then return "Mage", "MAGE" end return cls(u) end
    IsPlayerSpell = function(id) return id == 133 or id == 1459 end
    UnitCanAttack = function() return true end
    local asked
    C_Spell.IsSpellInRange = function(spell, unit) asked = spell; return secret(false) end
    fire("SPELLS_CHANGED")
    ns.db.units.target.range.enabled = true
    ns.Range.Update(tf)
    assert(asked ~= nil and tf.alpha == ns.db.units.target.range.alpha, "enemy target out of range fades: " .. tostring(tf.alpha))
    C_Spell.IsSpellInRange = function() return true end
    ns.Range.Update(tf)
    assert(tf.alpha == 1, "in range: opaque")
    -- a warrior on a friend: no spell, so the follow distance (28 yards)
    -- counts; not UnitInRange, which calls everyone outside the group out of range
    UnitClass = function(u) if u == "player" then return "Warrior", "WARRIOR" end return cls(u) end
    IsPlayerSpell = function(id) return id == 100 or id == 78 end   -- Charge, Heroic Strike
    fire("SPELLS_CHANGED")
    local cid, uir, combat = CheckInteractDistance, UnitInRange, InCombatLockdown
    local dist
    CheckInteractDistance = function(unit, index) dist = index; return true end
    UnitInRange = function() return secret(false), secret(false) end
    UnitCanAttack = function() return false end   -- a friend
    asked = nil
    C_Spell.IsSpellInRange = function(spell) asked = spell; return false end
    ns.Range.Update(tf)
    assert(asked == nil and dist == 4 and tf.alpha == 1, "warrior, friend in 28 yards: opaque")
    CheckInteractDistance = function() return false end
    ns.Range.Update(tf)
    assert(tf.alpha == ns.db.units.target.range.alpha, "warrior, friend beyond 28 yards: faded")
    -- in combat the follow distance is not asked (the client says "too far"
    -- for everyone then): a friend stays visible, a group member answers
    -- UnitInRange
    local inParty, inRaid = UnitInParty, UnitInRaid
    InCombatLockdown = function() return true end
    dist = nil
    CheckInteractDistance = function(unit, index) dist = index; return false end
    UnitInParty, UnitInRaid = function() return false end, function() return nil end
    ns.Range.Update(tf)
    assert(dist == nil and tf.alpha == 1, "friend in combat: not asked, visible")
    UnitInParty = function() return true end
    UnitInRange = function() return secret(false), secret(true) end
    ns.Range.Update(tf)
    assert(tf.alpha == ns.db.units.target.range.alpha, "group member in combat, out of range: faded")
    UnitInRange = function() return secret(true), secret(true) end
    ns.Range.Update(tf)
    assert(tf.alpha == 1, "group member in combat, in range: visible")
    UnitInParty, UnitInRaid, InCombatLockdown = inParty, inRaid, combat
    UnitInRange = function() return secret(false), secret(false) end
    -- a warrior on an enemy, also in combat: Charge range (8-25) or melee
    -- (the spells come by ID here: the mock has no spell names)
    UnitCanAttack = function() return true end
    InCombatLockdown = function() return true end
    -- Charge can say nothing (outside Battle Stance): Intercept speaks then
    IsPlayerSpell = function(id) return id == 100 or id == 20252 or id == 78 end
    fire("SPELLS_CHANGED")
    local answer = { [20252] = false, [78] = false }   -- Charge: nil
    C_Spell.IsSpellInRange = function(spell) return answer[spell] end
    ns.Range.Update(tf)
    assert(tf.alpha == ns.db.units.target.range.alpha, "warrior in combat, far enemy: faded by Intercept")
    answer[20252] = true
    ns.Range.Update(tf)
    assert(tf.alpha == 1, "Intercept range: visible")
    IsPlayerSpell = function(id) return id == 100 or id == 78 end
    fire("SPELLS_CHANGED")
    answer = { [100] = false, [78] = true }   -- Charge, Heroic Strike
    C_Spell.IsSpellInRange = function(spell) return answer[spell] end
    local faded = ns.db.units.target.range.alpha
    ns.Range.Update(tf)
    assert(tf.alpha == 1, "warrior, enemy in melee (inside Charge's min. range): opaque")
    -- walking out of melee: the few yards before Charge range stay opaque
    answer[78] = false
    ns.Range.Update(tf)
    assert(tf.alpha == 1, "warrior, enemy just out of melee, below Charge range: opaque")
    answer[100] = true
    ns.Range.Update(tf)
    assert(tf.alpha == 1, "warrior, enemy in Charge range: opaque")
    answer[100] = false
    ns.Range.Update(tf)
    assert(tf.alpha == faded, "warrior, enemy beyond Charge range: faded")
    -- out of combat the trade distance (8-11 yards) covers that gap
    InCombatLockdown = combat
    dist = nil
    CheckInteractDistance = function(unit, index) dist = index; return index == 2 end
    ns.Range.Update(tf)
    assert(dist == 2 and tf.alpha == 1, "out of combat, between melee and Charge: opaque")
    CheckInteractDistance = function() return false end
    ns.Range.Update(tf)
    assert(tf.alpha == faded, "out of combat, beyond Charge range: faded")
    -- a new target forgets that the last one was in melee
    InCombatLockdown = function() return true end
    answer[78] = true
    ns.Range.Update(tf)
    answer[78] = false
    fire("PLAYER_TARGET_CHANGED")
    ns.Range.Update(tf)
    assert(tf.alpha == faded, "new target: no melee memory")
    -- a higher rank replaced rank 1 (the ID counts as unknown): the spell is
    -- asked by name and still answers
    local getInfo = C_Spell.GetSpellInfo
    local names = { [100] = "Charge", [20252] = "Intercept", [78] = "Heroic Strike" }
    C_Spell.GetSpellInfo = function(id) return names[id] and { name = names[id] } or nil end
    IsPlayerSpell = function() return false end
    fire("SPELLS_CHANGED")
    local asked = {}
    C_Spell.IsSpellInRange = function(spell)
        asked[spell] = true
        if spell == "Heroic Strike" then return true end
        if spell == "Charge" or spell == "Intercept" then return false end
    end
    ns.Range.Update(tf)
    assert(asked["Heroic Strike"] and tf.alpha == 1, "melee by name (rank 1 ID unknown): visible")
    C_Spell.GetSpellInfo = getInfo
    fire("SPELLS_CHANGED")
    -- a rogue: no spell for enemies; in combat the game does not answer the
    -- follow distance for them, so the frame stays visible
    UnitClass = function(u) if u == "player" then return "Rogue", "ROGUE" end return cls(u) end
    fire("SPELLS_CHANGED")
    dist = nil
    CheckInteractDistance = function(unit, index) dist = index; return false end
    ns.Range.Update(tf)
    assert(dist == nil and tf.alpha == 1, "enemy in combat, no spell: not asked, opaque")
    InCombatLockdown = combat
    ns.Range.Update(tf)
    assert(dist == 4 and tf.alpha == ns.db.units.target.range.alpha, "enemy out of combat: follow distance")
    -- "Your spell only": a rogue has none, so no fading
    ns.db.units.target.range.measure = "spell"
    ns.Range.Update(tf)
    assert(tf.alpha == 1, "spell only, no spell: opaque")
    -- "28 yards" even with a spell
    UnitClass = function(u) if u == "player" then return "Mage", "MAGE" end return cls(u) end
    IsPlayerSpell = function(id) return id == 133 or id == 1459 end
    fire("SPELLS_CHANGED")
    ns.db.units.target.range.measure = "28"
    asked = nil
    ns.Range.Update(tf)
    assert(asked == nil and tf.alpha == ns.db.units.target.range.alpha, "28 yards: no spell asked")
    ns.db.units.target.range.measure = "auto"
    CheckInteractDistance, UnitInRange = cid, uir
    UnitClass, IsPlayerSpell, C_Spell.IsSpellInRange, UnitCanAttack = cls, known, inr, canAttack
    fire("SPELLS_CHANGED")
    tf:SetAlpha(1)
end

-- 3D portraits: out of sight range (or offline) the question mark model, in
-- view the unit; the change is picked up without an event (and for polled
-- frames like the target of target, too)
do
    local tf = ns.UF.frames.target
    local tp = ns.db.units.target.portrait
    local was = { tp.enabled, tp.type }
    tp.enabled, tp.type = true, "3D"
    ns:ApplyKey("target")
    local model = tf.portrait3D
    assert(tf.portrait == model, "3D portrait in use")
    local setModel, setUnit, fileID, visible = Widget.SetModel, Widget.SetUnit, Widget.GetModelFileID, false
    function Widget:SetModel(m) self.modelSet = m; self.unitSet = nil end
    local loads = true   -- whether SetUnit finds a model
    function Widget:SetUnit(u) self.unitSet = u; self.modelFile = loads and 1234 or nil end
    function Widget:GetModelFileID() return self.modelFile end
    UnitIsVisible = function() return visible end
    ns.UF.UpdatePortrait(tf)
    assert(model.modelSet and model.modelSet:find("QuestionMark") and not model.unitSet, "unseen unit: question mark")
    visible = true
    ns.UF.CheckPortrait(tf)
    assert(model.unitSet == tf.unit, "in view: the unit's model")
    model.unitSet = "unchanged"
    ns.UF.CheckPortrait(tf)
    assert(model.unitSet == "unchanged", "no change: the model is not set again")
    local ttf = ns.UF.frames.targettarget
    if ttf and ttf.portrait == ttf.portrait3D then
        ttf.portrait3D.unitSet = nil
        visible = false
        ns.UF.CheckPortrait(ttf)
        assert(ttf.portrait3D.modelSet, "polled frame: question mark too")
    end
    -- in view, but no model comes (NPCs in dungeons): the 2D portrait stands in
    visible, loads = true, false
    ns.UF.UpdatePortrait(tf)
    assert(tf.portraitFallback and tf.portrait2D.shown and model.alpha == 0, "no model: 2D stand-in")
    model.scripts.OnModelLoaded(model)
    assert(not tf.portraitFallback and not tf.portrait2D.shown and model.alpha == 1, "model loaded late: 3D again")
    loads = true
    UnitIsVisible, Widget.SetModel, Widget.SetUnit, Widget.GetModelFileID = nil, setModel, setUnit, fileID
    tp.enabled, tp.type = was[1], was[2]
    ns:ApplyKey("target")
end

-- font outline: none / thin / thick (older profiles: true / false);
-- a font file of your own shows up in the list and is used
do
    local was = { ns.db.fontOutline, ns.db.font, ns.db.customFont }
    ns.db.fontOutline = true
    assert(ns.FontFlags() == "OUTLINE", "old profile: outline on = thin")
    ns.db.fontOutline = "THICKOUTLINE"
    assert(ns.FontFlags() == "THICKOUTLINE", "thick outline")
    ns.db.fontOutline = "NONE"
    assert(ns.FontFlags() == "", "no outline")
    ns.db.customFont = "  Interface/AddOns/LUF_Fonts/Myriad.ttf "
    ns.db.font = ns.CUSTOM_FONT
    local listed
    for _, f in ipairs(ns.FontList()) do if f[1] == ns.CUSTOM_FONT then listed = f[2] end end
    assert(listed == "Interface\\AddOns\\LUF_Fonts\\Myriad.ttf" and ns.Font() == listed, "custom font: " .. tostring(ns.Font()))
    ns.db.customFont = ""
    assert(ns.Font() ~= listed, "no custom file: back to a real font")
    ns.db.fontOutline, ns.db.font, ns.db.customFont = was[1], was[2], was[3]
end

-- numbers without the thousands separator (General page)
do
    local fs = ns.UF.frames.player.healthBar.text.center
    ns.Tags.Render(fs, "[hp]", "player")
    local with = fs.text
    ns.db.thousandsSeparator = false
    ns.Tags.Render(fs, "[hp]", "player")
    assert(with:find(",") and not fs.text:find(",") and fs.text == with:gsub(",", ""), "no separator: " .. tostring(fs.text))
    ns.db.thousandsSeparator = true
end

-- [levelcolor]: the game's difficulty for the unit (as Blizzard's target
-- frame), the level-only colour only as the fallback
do
    local fs = ns.UF.frames.player.healthBar.text.center
    local info, diffColor = C_PlayerInfo, GetDifficultyColor
    C_PlayerInfo = { GetContentDifficultyCreatureForPlayer = function() return 1 end }
    GetDifficultyColor = function(d) return d == 1 and { r = 0.25, g = 0.75, b = 0.25 } or { r = 0.5, g = 0.5, b = 0.5 } end
    ns.Tags.Render(fs, "[levelcolor]x", "player")
    assert(fs.text and fs.text:lower():find("^|cff3fbf3fx"), "level colour from the difficulty: " .. tostring(fs.text))
    C_PlayerInfo, GetDifficultyColor = info, diffColor
    ns.Tags.Render(fs, "[levelcolor]x", "player")
    assert(fs.text and fs.text:lower():find("^|cffffcc00x"), "fallback: level only: " .. tostring(fs.text))
end

-- elite border (yellow; rare: silver), below aggro and mouseover
do
    local tf = ns.UF.frames.target
    local bdb = ns.db.units.target.borders
    local cls = UnitClassification
    local hovered, mouseover, aggro = tf.hovered, bdb.mouseover, bdb.aggro
    tf.hovered, bdb.aggro = false, false
    UnitClassification = function() return "elite" end
    bdb.elite = true
    ns.Borders.Update(tf)
    local e = tf.border.edges[1]
    assert(tf.border.shown and e.vertexColor and e.vertexColor[1] == 1 and e.vertexColor[2] == 0.82, "elite: yellow border")
    UnitClassification = function() return "rare" end
    ns.Borders.Update(tf)
    assert(tf.border.shown and e.vertexColor[1] == 0.78, "rare: silver border")
    UnitClassification = function() return "normal" end
    ns.Borders.Update(tf)
    assert(not tf.border.shown, "normal mob: no border")
    UnitClassification = function() return "elite" end
    bdb.elite = false
    ns.Borders.Update(tf)
    assert(not tf.border.shown, "option off: no border")
    UnitClassification, tf.hovered, bdb.mouseover, bdb.aggro = cls, hovered, mouseover, aggro
    ns.Borders.Update(tf)
end

-- config mode without the frame names (General page)
do
    ns.db.moverLabels = false
    ns:SetLocked(false)
    local pf = ns.UF.frames.player
    assert(pf.moverOverlay and not pf.moverLabel.shown, "config mode: no frame names")
    ns:SetLocked(true)
    ns.db.moverLabels = true
    ns:SetLocked(false)
    assert(pf.moverLabel.shown, "config mode: frame names again")
    ns:SetLocked(true)
end

-- the PvP flag is on by default on player, target, focus and party (not raid)
do
    local u = ns.db.units
    assert(u.player.indicators.pvp.enabled and u.target.indicators.pvp.enabled and u.focus.indicators.pvp.enabled
        and u.party.indicators.pvp.enabled and not u.raid.indicators.pvp.enabled, "PvP flag defaults")
    assert(ns.db.migrated0179, "PvP flag migration ran")
end

-- [shortname:x] counts letters, not bytes (umlauts stay whole)
assert(ns.Tags.firstLetters("Größenwahn", 3) == "Grö" and ns.Tags.firstLetters("Abc", 10) == "Abc", "UTF-8 short names")

-- smarthealth on a dead unit shows "Dead" (lit() was defined after its first use)
do
    local fs = ns.UF.frames.player.healthBar.text.center
    ns.Tags.Render(fs, "[smarthealth]", "targettarget")
    assert(fs.text == "Dead" and #ns.Errors() == 0, "smarthealth on a dead unit: " .. tostring(fs.text))
end
end

-- fast power ticker: only texts with power tags are redrawn
do
    assert(ns.Tags.UsesPower("[pp]/[maxpp]") and ns.Tags.UsesPower("[mana]") and not ns.Tags.UsesPower("[name]"), "power tags")
    local pf = ns.UF.frames.player
    local hl, pr = pf.healthBar.text.left, pf.powerBar.text.right
    hl.text, pr.text = "untouched", "untouched"
    ns.UF.UpdatePowerTexts(pf)
    assert(hl.text == "untouched", "name text not redrawn")
    assert(pr.text ~= "untouched", "power text redrawn")
    -- the chosen font is remembered, not looked up for every string
    local list = ns.FontList
    local lookups = 0
    ns.FontList = function() lookups = lookups + 1 return list() end
    ns.db.font = "Iceland"
    for _ = 1, 10 do ns.Font() end
    assert(lookups == 1 and ns.Font():find("Iceland"), "font looked up once: " .. lookups)
    ns.db.font = "Default"
    ns.FontList = list
    print("power texts and font cache ok")
end
assert(ns.Texture():find("LizzaricksUnitFrames\\Media\\Smooth"), "default texture")
-- nothing the addon caught along the way (errors would vanish into /luf debug)
for _, e in ipairs(ns.Errors()) do print("caught: [" .. e.where .. "] " .. e.msg) end
assert(#ns.Errors() == 0, "errors caught during the run")
print("OK")
