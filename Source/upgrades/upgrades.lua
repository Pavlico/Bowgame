import "env"
import 'CoreLibs/graphics.lua'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import "arrow"
import "hero"
import "screen"
import "scenerio"
import "elevator"
import "upgrades/generic/crescentBeams"
import "upgrades/abilities/aeonShield"
import "upgrades/abilities/bulletStorm"
import "upgrades/abilities/razorWisp"
import "upgrades/shieldUpgrades/aeonArrow"
import "upgrades/shieldUpgrades/aeonReplenish"
import "upgrades/shieldUpgrades/aeonTimeStone"
import "upgrades/shieldUpgrades/aeonGoldArrow"
import "upgrades/generic/SoulMask"
import "upgrades/generic/ElvenWindow"
import "upgrades/generic/ElvenQuiver"
import "upgrades/generic/BombShot"
import "upgrades/generic/CurvedShot"
import "upgrades/generic/RicochetArrow"
import "upgrades/generic/BirchWisp"
import "upgrades/generic/WillowWisp"
import "upgrades/generic/OakWisp"
import "upgrades/generic/Vanguard"

local gfx = playdate.graphics
local pd = playdate

class('Upgrade').extends()
function Upgrade:init()
    self.id = nil
    self.upgradeType = nil
    self.active = false
    self.lvl = nil
    self.name = nil
    self.description = nil
    self.image = nil
end

function Upgrade:apply()
end

class('UpgradeAbility').extends(gfx.sprite)
function UpgradeAbility:init()
    UpgradeAbility.super.init(self)
    self:add()
end

-- function UpgradeAbility:stopEnemies()
--     GAME_OBJECT:stopEnemiesMovement()
--     GAME_OBJECT:stopEnemiesFire()
-- end
-- function UpgradeAbility:resumeEnemies()
--     GAME_OBJECT:startEnemiesMovement()
--     GAME_OBJECT:startEnemiesFire()
-- end

class('Upgrades').extends()
function Upgrades:init()
    self.available = {
        SoulMask(false, 1),
        ElvenWindow(false, 1),
        ElvenQuiver(false, 1),
        BombShot(false, 1),
        CurvedShot(false, 1),
        RicochetArrow(false, 1),
        BirchWisp(false, 1),
        OakWisp(false, 1),
        WillowWisp(false, 1),
        Vanguard(false, 1),
        CrescentBeams(false, 1)
 
        
    }
    self.mainUpgrades = {
        BulletStorm(),
        AeonShield(),
        RazorWisp(),
    }
    self.shieldUpgrades = {
        AeonArrow(true, 1),
        AeonReplenish(true, 1),
        AeonTimeStone(true, 1),
        AeonGoldArrow(true, 1),
    }
    self.counter = 3
    self.list = {}
    self.currentMenu = {}
    self.currentMainMenu = {}
    self.activeList = {}
    self.endList = {}
    self.bonusIncome = {}
    self:generateKeyList()
    self:setRandomUpgrades()
end

function Upgrades:updateAvailableLvl(id)
    local currentLvl = self.list[id].lvlShop
    if currentLvl < (self.list[id].maxLvl or 3) then
        self.list[id].lvlShop = currentLvl + 1
        if currentLvl + 1 == 2 then
            self.list[id].description = self.list[id].descriptionLvlTwo
        end
        if currentLvl + 1 == 3 then
            self.list[id].description = self.list[id].descriptionLvlThree
        end
    else
        self:removeFromAvailableList(id)
    end
end

function Upgrades:removeFromAvailableList(id)
    for i = 1, #self.available do
        if self.available[i] ~= nil and id == self.available[i].id then
            table.remove(self.available, i)
        end
    end
end

function Upgrades:generateKeyList()
    for i = 1, #self.available do
        local upgrade = self.available[i]
        self.list[upgrade.id] = upgrade
    end
end

function Upgrades:getList()
    return self.list
end

function Upgrades:setCurrentMenuUpgrades(upgrades)
    self.currentMenu = upgrades
end

function Upgrades:getCurrentMenuUpgrades()
    return self.currentMenu
end

function Upgrades:getCurrentMenuUpgradeByColumn(column)
    return self.currentMenu[column]
end

function Upgrades:getCurrentMenuMainUpgrade(column)
    return self.mainUpgrades[column]
end

function Upgrades:getActiveList()
    return self.activeList
end

function Upgrades:updateActiveList(upgrade)
    local lvl = upgrade.lvl
    if self.activeList[upgrade.id] ~= nil and lvl < (upgrade.maxLvl or 3) then
         lvl = lvl + 1
    end
    self.activeList[upgrade.id] = upgrade
    self.activeList[upgrade.id].active = true
    self.activeList[upgrade.id].lvl = lvl
    self.activeList[upgrade.id]:apply()
end

local function getRandomNumber(max,min, ...)
    while true do
        local args = {...}
        local randNum = math.random(min,max)
        if randNum ~= args[1] and randNum ~= args[2] then
            return randNum
        end
    end
end

function Upgrades:setRandomUpgrades()
    local allUpgrades = self.available
    local count = #self.available
    local randOne = getRandomNumber(count,1,0,0)
    local randTwo = getRandomNumber(count,1,randOne,0)
    local randThree = getRandomNumber(count,1,randOne,randTwo)

    local upgrades = {}
    local seen = {}
    local replenishUpgrade = self:getById("ar")

    if replenishUpgrade then
        table.insert(upgrades, replenishUpgrade)
        seen[replenishUpgrade.id] = true
    end

    local curvedShotUpgrade = self:getById("cs")
    if curvedShotUpgrade and #upgrades < 3 then
        table.insert(upgrades, curvedShotUpgrade)
        seen[curvedShotUpgrade.id] = true
    end

    local ricochetArrowUpgrade = self:getById("ra")
    if ricochetArrowUpgrade and #upgrades < 3 then
        table.insert(upgrades, ricochetArrowUpgrade)
        seen[ricochetArrowUpgrade.id] = true
    end

    local candidates = {}
    for i = 1, #allUpgrades do
        local upgrade = allUpgrades[i]
        if not seen[upgrade.id] then
            table.insert(candidates, upgrade)
        end
    end

    while #upgrades < 3 and #candidates > 0 do
        local pickIndex = math.random(1, #candidates)
        local upgrade = candidates[pickIndex]
        table.remove(candidates, pickIndex)
        if upgrade and not seen[upgrade.id] then
            table.insert(upgrades, upgrade)
            seen[upgrade.id] = true
        end
    end

    if #upgrades < 3 then
        local fallback = {allUpgrades[randOne], allUpgrades[randTwo], allUpgrades[randThree]}
        for i = 1, #fallback do
            local upgrade = fallback[i]
            if upgrade and not seen[upgrade.id] then
                table.insert(upgrades, upgrade)
                seen[upgrade.id] = true
            end
            if #upgrades >= 3 then break end
        end
    end

    self:setCurrentMenuUpgrades(upgrades)
    return upgrades
end

function Upgrades:getMainUpgrades(column)
    return self.mainUpgrades[column]
end

function Upgrades:disableMainUpgrades()
    for i=1, #self.mainUpgrades do
        self.mainUpgrades[i]:disable()
    end
end

-- Finds any upgrade (generic, giga ability, or shield upgrade) by its id string.
function Upgrades:getById(id)
    for i = 1, #self.available do
        if self.available[i].id == id then return self.available[i] end
    end
    for i = 1, #self.mainUpgrades do
        if self.mainUpgrades[i].id == id then return self.mainUpgrades[i] end
    end
    for i = 1, #self.shieldUpgrades do
        if self.shieldUpgrades[i].id == id then return self.shieldUpgrades[i] end
    end
    return nil
end

-- DEBUG/TEST AID: instantly equips a giga ability plus any shield/generic upgrades listed in
-- config (see DEBUG_TEST_LOADOUT in game.lua), bypassing the shop grind entirely. Must be
-- called after GAME_OBJECT is assigned (main.lua's pd.start, right after `GAME_OBJECT = Game(...)`)
-- since shield-upgrade apply() methods read GAME_OBJECT.upgrades.activeList.
function Upgrades:applyTestLoadout(config)
    if not config then return end
    if config.ability then
        local ability = self:getById(config.ability)
        if ability then
            ability.active = true
            ability:apply()
            self.activeList[ability.id] = ability
        end
    end
    if config.shield then
        for id, lvl in pairs(config.shield) do
            local upgrade = self:getById(id)
            if upgrade then
                upgrade.lvl, upgrade.lvlShop = lvl, lvl
                upgrade.active = true
                upgrade:apply()
                self.activeList[id] = upgrade
            end
        end
    end
    if config.generic then
        for id, lvl in pairs(config.generic) do
            local upgrade = self:getById(id)
            if upgrade then
                upgrade.lvl, upgrade.lvlShop = lvl, lvl
                upgrade.active = true
                upgrade:apply()
                self.activeList[id] = upgrade
            end
        end
    end
end
