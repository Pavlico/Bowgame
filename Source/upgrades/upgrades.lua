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
import "upgrades/arrows/meduzaArrows"
import "upgrades/supporter/callDown"
import "upgrades/supporter/heavensGrace"
import "upgrades/supporter/willowWisp"
import "upgrades/abilities/crescentBeams"
import "upgrades/abilities/aeonShield"
import "upgrades/abilities/bulletStorm"
import "upgrades/tower/sentry"
import "upgrades/tower/repairTeam"
import "upgrades/tower/vanguard"
import "upgrades/hero/elvenQuiver"
import "upgrades/hero/bookOfSpells"
import "upgrades/hero/quickeningSliver"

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

function UpgradeAbility:stopEnemies()
    GAME_OBJECT:stopEnemiesMovement()
    GAME_OBJECT:stopEnemiesFire()
end
function UpgradeAbility:resumeEnemies()
    GAME_OBJECT:startEnemiesMovement()
    GAME_OBJECT:startEnemiesFire()
end

class('Upgrades').extends()
function Upgrades:init()
    self.all = {
        BulletStorm(false, 1),
        AeonShield(false, 1),
        CrescentBeams(false, 1),
        RazorWisp(false, 1),
        MeduzaArrows(false, 1),
        CallDown(false, 1),
        RepairTeam(false, 1),
        Vanguard(false, 1),
        Sentry(false, 1),
        BookOfSpells(false, 2),
        ElvenQuiver(false, 1),
        QuickeningSliver(false, 1),
    }
    self.mainUpgrades = {
        BulletStorm(true, 1),
        AeonShield(true, 1),
        CrescentBeams(true, 1),
        RazorWisp(true, 1),
    }
    self.counter = 4
    self.list = {}
    self.currentMenu = {}
    self.currentMainMenu = {}
    self.activeList = {}
    self.endList = {}
    
    self:generateKeyList()
    self:setRandomUpgrades()
end

function Upgrades:updateAvailableLvl(id)
    local currentLvl = self.list[id].lvlShop
    if currentLvl < 3 then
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
    for i = 1, #self.all do
        if self.all[i] ~= nil and id == self.all[i].id then
            table.remove(self.all, i)
        end
    end
end

function Upgrades:generateKeyList()
    for i = 1, #self.all do
        local upgrade = self.all[i]
        self.list[upgrade.id] = upgrade
    end
end

function Upgrades:getList()
    return self.list
end

function Upgrades:setCurrentMenuUpgrades(upgrades)
    self.currentMenu = upgrades
end

function Upgrades:getCurrentMenuUpgradeByColumn(column)
    return self.currentMenu[column]
end

function Upgrades:getActiveList()
    return self.activeList
end

function Upgrades:updateActiveList(upgrade)
    local lvl = upgrade.lvl
    if self.activeList[upgrade.id] ~= nil and lvl < 3 then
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
    local allUpgrades = self.all
    local count = #self.all
    local nums = {}
    local randOne = 1 --getRandomNumber(count,1,0,0)
    local randTwo = 1--getRandomNumber(count,1,randOne,0)
    local randThree = 1--getRandomNumber(count,1,randOne,randTwo)
    local randOne = getRandomNumber(4,1,0,0)
    local randTwo = getRandomNumber(3,1,0,0)
    local randThree = getRandomNumber(4,1,0,0)
    local upgrades = {allUpgrades[randOne],allUpgrades[randTwo],allUpgrades[randThree]}
    self:setCurrentMenuUpgrades(upgrades)
    return upgrades
end

function Upgrades:getMainUpgrades(column)
    return self.mainUpgrades[column]
end
