import "env"
import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'CoreLibs/ui'
import 'CoreLibs/nineslice'
import "arrow"
import "hero"

import "screen"
import "scenerio"
import "elevator"
import "env"

local gfx = playdate.graphics
local pd = playdate
gfx.setBackgroundColor(gfx.kColorClear)
local gridviewUpgrades = pd.ui.gridview.new(110, 190)
local primaryGridviewUpgrades = pd.ui.gridview.new(100, 70)
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
gfx.setColor(gfx.kColorBlack)

gridviewUpgrades.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
primaryGridviewUpgrades.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
local selectImage = gfx.nineSlice.new("images/ui/select", 15, 15, 10, 10)
local coinImg = gfx.image.new("images/ui/coin.png")
local aImg = gfx.image.new("images/ui/a.png")
local bImg = gfx.image.new("images/ui/b.png")
local crankImg = gfx.image.new("images/ui/crank.png")

local rerollImageTable, result = gfx.imagetable.new("images/ui/reroll")
local rerollAnimation = gfx.animation.loop.new(50, rerollImageTable)

rerollAnimation.shouldLoop = false


class('UpgradesGridFacade').extends()
function UpgradesGridFacade:init(forcePrimaryMenu)
    local forcePrimary = forcePrimaryMenu == true
    function showDelay()
        if GAME_OBJECT.gameEnded == false then
            if forcePrimary or GAME_OBJECT.currentLvl == 2 or GAME_OBJECT.currentLvl == 13 then
                PrimaryUpgradesGrid()
            else
                UpgradeMenuGrid()
            end
        end
    end
    pd.timer.new(500, showDelay)
end

gridviewUpgrades:setNumberOfColumns(3)
gridviewUpgrades:setNumberOfRows(1)
gridviewUpgrades:setCellPadding(5,5,5,5)
gridviewUpgrades:setContentInset(10,10,10,10)

function gridviewUpgrades:drawCell(section, row, column, selected, x, y, width, height)
    local upgrade = GAME_OBJECT.upgrades:getCurrentMenuUpgradeByColumn(column)
    y = y + 3
    if selected then
        selectImage:drawInRect(x, y - 10, width, height)
    else 
        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
    local upgradeImg = gfx.image.new(upgrade.image)
    local size, _ = upgradeImg:getSize()
    upgradeImg:draw(x + width/2 - size/2, y+10)
    gfx.setFont(font)
    gfx.drawTextInRect(upgrade.name, x, y+65, width, height, nil, nil, kTextAlignment.center)
    gfx.drawTextInRect("lvl " .. upgrade.lvlShop, x, y - 9, width, height, nil, nil, kTextAlignment.center)
    coinImg:draw(x + 53, y+85)
    gfx.drawTextInRect("" .. upgrade.cost[upgrade.lvlShop], x - 8, y+82, width, height+30, nil, nil, kTextAlignment.center)
    gfx.setFont(smallfont)
    gfx.drawTextInRect(upgrade.description, x, y+110, width, height+30, nil, nil, kTextAlignment.center)
    aImg:draw(260, 185)
    gfx.drawTextInRect('buy', 290, 197, 50,10)
    bImg:draw(140, 185)
    gfx.drawTextInRect('exit', 170, 197, 50,10)
    crankImg:draw(20, 185)
    gfx.drawTextInRect('reroll', 50, 197, 80,10)
    if GAME_OBJECT.freeReroll > 0 then
        gfx.drawTextInRect('Free!', 88, 197, 80,10)
    else 
        gfx.drawTextInRect(tostring(GAME_OBJECT.reRollCost), 88, 197, 80,10)
        coinImg:draw(95, 192)
    end
end

primaryGridviewUpgrades:setNumberOfColumns(3)
primaryGridviewUpgrades:setNumberOfRows(1)
primaryGridviewUpgrades:setCellPadding(5,5,5,5)
primaryGridviewUpgrades:setContentInset(20,20,10,10)
function primaryGridviewUpgrades:drawCell(section, row, column, selected, x, y, width, height)
    local imagesY = y + 110
    local upgrade = GAME_OBJECT.upgrades:getMainUpgrades(column)
    local upgradeImg = gfx.image.new(upgrade.image)
    local size, _ = upgradeImg:getSize()
    local selectorWidth = height
    local selectorX = x + (width - selectorWidth) / 2

    gfx.setLineWidth(2)
    if selected then
        gfx.drawLine(50, imagesY - 15, 330, imagesY - 15)
        selectImage:drawInRect(selectorX, imagesY - 2, selectorWidth, height)
        upgradeImg:draw(x - 1 + width/2 - size/2, imagesY + 8)
        gfx.drawTextInRect(upgrade.name, 40, 35, 300, 100, nil, nil, kTextAlignment.center)
        gfx.setFont(smallfont)
        gfx.drawTextInRect(upgrade.description, 40, 60, 300, 100, nil, nil, kTextAlignment.center)
        if upgrade.active then
            local imageGray = gfx.image.new("images/upgrades/blank.png")
            imageGray = imageGray:fadedImage(0.5, playdate.graphics.image.kDitherTypeBayer2x2)
            imageGray:draw(x - 1 + width/2 - size/2, imagesY + 8)
        end
    else 
        gfx.setImageDrawMode(gfx.kDrawModeCopy)
        upgradeImg:draw(x - 1 + width/2 - size/2, imagesY + 10)
        if upgrade.active then
            local imageGray = gfx.image.new("images/upgrades/blank.png")
            imageGray = imageGray:fadedImage(0.5, playdate.graphics.image.kDitherTypeBayer2x2)
            imageGray:draw(x - 1 + width/2 - size/2, imagesY + 10)
        end
    end
    
end

class('UpgradeMenuGrid').extends(gfx.sprite)
function UpgradeMenuGrid:init()
    self:setCenter(0,0)
    self:moveTo(10,10)
    self:setZIndex(2000)
    self:setIgnoresDrawOffset(true)
    self:setVisible(true)
    self.crank = 0
    GAME_OBJECT.pause = true
    gridviewUpgrades.needsDisplay = true
    self.refreshed = true
    self.upgradesCover = {}
    self:add()
end

function UpgradeMenuGrid:update()
    UpgradeMenuGrid.super.update(self)
    gfx.setLineWidth(5)
    if GAME_OBJECT.gameEnded == true then
        self:remove()
    end
    if pd.buttonJustPressed(pd.kButtonUp) then
        gridviewUpgrades:selectPreviousRow(false)
    elseif pd.buttonJustPressed(pd.kButtonDown) then
        gridviewUpgrades:selectNextRow(false)
    elseif pd.buttonJustPressed(pd.kButtonLeft) then
        gridviewUpgrades:selectPreviousColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonRight) then
        gridviewUpgrades:selectNextColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonA) then
        local _, _ , column = gridviewUpgrades:getSelection()
        local currentUpgrade = GAME_OBJECT.upgrades:getCurrentMenuUpgradeByColumn(column)
        if currentUpgrade.cost[currentUpgrade.lvl] <= GAME_OBJECT.currentCoins and self.upgradesCover[column] == nil then
            GAME_OBJECT.currentCoins = GAME_OBJECT.currentCoins - currentUpgrade.cost[currentUpgrade.lvlShop]
            GAME_OBJECT.upgrades:updateActiveList(currentUpgrade)
            GAME_OBJECT.upgrades:updateAvailableLvl(currentUpgrade.id)
            self.upgradesCover[column] = CoverUpgrade(column)
        end
        

        
    elseif pd.buttonJustPressed(pd.kButtonB) then
        GAME_OBJECT.upgrades:setRandomUpgrades()
        GAME_OBJECT:startLvl()
        for k,v in pairs(self.upgradesCover) do
            v:remove()
        end
        self:remove()
    end
    local ladderCrank = pd.getCrankTicks(360)
    self.crank = math.abs(self.crank) + ladderCrank
    if math.abs(self.crank) > 360 then
        self:refresh()
    end
    if gridviewUpgrades.needsDisplay or self.refreshed then
        self.refreshed = false
        gridviewUpgrades.needsDisplay = false
        local gridviewImage = gfx.image.new(380,220)
        gfx.pushContext(gridviewImage)
            gridviewUpgrades:drawInRect(0,0,380,220)
        gfx.popContext()
        self:setImage(gridviewImage)
    end
end

function UpgradeMenuGrid:refresh()
    if GAME_OBJECT.currentCoins > GAME_OBJECT.reRollCost - 1 or GAME_OBJECT.freeReroll > 0 then
        for k,v in pairs(self.upgradesCover) do
            v:remove()
        end
        self.upgradesCover = {}
        if GAME_OBJECT.freeReroll > 0 then
            GAME_OBJECT.freeReroll = GAME_OBJECT.freeReroll - 1
        else
            GAME_OBJECT.currentCoins = GAME_OBJECT.currentCoins - GAME_OBJECT.reRollCost
        end
        GAME_OBJECT.upgrades:setRandomUpgrades()
        self.refreshed = true
        Reroll(80,63)
        Reroll(200,63)
        Reroll(320,63)
    end
    self.crank = 0
end

function UpgradeMenuGrid:activateMenu()
    self.active = true
end

function UpgradeMenuGrid:deactivateMenu()
    self.active = false
end

class('PrimaryUpgradesGrid').extends(gfx.sprite)
function PrimaryUpgradesGrid:init()
    self:setCenter(0,0)
    self:moveTo(10,10)
    self:setZIndex(2000)
    self:setIgnoresDrawOffset(true)
    self:setVisible(false)
    GAME_OBJECT.pause = true
    if GAME_OBJECT.gameEnded == false then
        self:setVisible(true)
    end
    primaryGridviewUpgrades.needsDisplay = true
    self:add()
end

function PrimaryUpgradesGrid:update()
    PrimaryUpgradesGrid.super.update(self)
    gfx.setLineWidth(5)
    if GAME_OBJECT.gameEnded == true then
        self:remove()
    end
    if pd.buttonJustPressed(pd.kButtonUp) then
        primaryGridviewUpgrades:selectPreviousRow(false)
    elseif pd.buttonJustPressed(pd.kButtonDown) then
        primaryGridviewUpgrades:selectNextRow(false)
    elseif pd.buttonJustPressed(pd.kButtonLeft) then
        primaryGridviewUpgrades:selectPreviousColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonRight) then
        primaryGridviewUpgrades:selectNextColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonA) then
        local _, _ , column = primaryGridviewUpgrades:getSelection()
        local currentUpgrade = GAME_OBJECT.upgrades:getCurrentMenuMainUpgrade(column)
        if currentUpgrade.active == false then
            currentUpgrade.active = true
            currentUpgrade:apply()
            -- Shield upgrades (Aeon Arrow/Device/Replenish/Time Stone) look up the equipped
            -- giga ability through activeList, so it must be registered here too.
            GAME_OBJECT.upgrades.activeList[currentUpgrade.id] = currentUpgrade
            GAME_OBJECT:startLvl()
            GAME_OBJECT.pause = false
            self:remove()
        end
        
    end
    if primaryGridviewUpgrades.needsDisplay then
        primaryGridviewUpgrades.needsDisplay = false
        local gridviewImage = gfx.image.new(380,220)
        gfx.pushContext(gridviewImage)
            primaryGridviewUpgrades:drawInRect(0,0,380,220)
        gfx.popContext()
        self:setImage(gridviewImage)
    end
end

function PrimaryUpgradesGrid:activateMenu()
    UpgradeMenuGrid()
end

function PrimaryUpgradesGrid:deactivateMenu()
    self.active = false
end

class('Reroll').extends(gfx.sprite)
function Reroll:init(x, y)
    Reroll.super.init(self)
    rerollAnimation.frame = 1
    self:setImage(rerollAnimation:image())
    self:moveTo(x, y)
    self:setIgnoresDrawOffset(true)
    self:setZIndex(2001)
    local function remove()
        self:remove()
    end
    pd.timer.new(350, remove)
    self:add()
end

function Reroll:update()
    Reroll.super.update(self)
    self:setImage(rerollAnimation:image())
end

class('CoverUpgrade').extends(gfx.sprite)
function CoverUpgrade:init(column)
    CoverUpgrade.super.init(self)
    local coverUpgradeImageTable, result = gfx.imagetable.new("images/ui/coverUpgrade")
    self.coverUpgradeAnimation = gfx.animation.loop.new(50, coverUpgradeImageTable)
    self.coverUpgradeAnimation.shouldLoop = false
    self.coverUpgradeAnimation.frame = 1
    self:setImage(self.coverUpgradeAnimation:image())
    local xMove = column * 120 - 40
    self:moveTo(xMove,113)
    self:setIgnoresDrawOffset(true)
    self:setZIndex(2002)
    self:add()
end

function CoverUpgrade:update()
    CoverUpgrade.super.update(self)
    self:setImage(self.coverUpgradeAnimation:image())
end
