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
local primaryGridviewUpgrades = pd.ui.gridview.new(76, 70)
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
gfx.setColor(gfx.kColorBlack)

gridviewUpgrades.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
primaryGridviewUpgrades.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
local selectImage = gfx.nineSlice.new("images/ui/select", 15, 15, 10, 10)
local coinImg = gfx.image.new("images/ui/coin.png")

class('UpgradesGridFacade').extends()
function UpgradesGridFacade:init()
    function showDelay()
        if GAME_OBJECT.gameEnded == false then
            -- if GAME_OBJECT.currentLvl == 1 or  GAME_OBJECT.currentLvl == 2 then
            --     PrimaryUpgradesGrid()
            -- else
                UpgradeMenuGrid()
            -- end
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
    print(upgrade.image)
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
end

primaryGridviewUpgrades:setNumberOfColumns(4)
primaryGridviewUpgrades:setNumberOfRows(1)
primaryGridviewUpgrades:setCellPadding(5,5,5,5)
primaryGridviewUpgrades:setContentInset(20,20,10,10)
function primaryGridviewUpgrades:drawCell(section, row, column, selected, x, y, width, height)
    local imagesY = y + 110
    local upgrade = GAME_OBJECT.upgrades:getMainUpgrades(column)
    local upgradeImg = gfx.image.new(upgrade.image)
    local size, _ = upgradeImg:getSize()
    
    gfx.setLineWidth(2)
    if selected then
        gfx.drawLine(50, imagesY - 15, 330, imagesY - 15)
        selectImage:drawInRect(x, imagesY - 2, width, height)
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
        if currentUpgrade.cost[currentUpgrade.lvl] < GAME_OBJECT.currentCoins then
            GAME_OBJECT.currentCoins = GAME_OBJECT.currentCoins - currentUpgrade.cost[currentUpgrade.lvl]
            GAME_OBJECT.upgrades:updateActiveList(currentUpgrade)
            GAME_OBJECT.upgrades:updateAvailableLvl(currentUpgrade.id)
            GAME_OBJECT.upgrades:setRandomUpgrades()
            GAME_OBJECT:startLvl()
            self:remove()
        end
        
    elseif pd.buttonJustPressed(pd.kButtonB) then
        GAME_OBJECT.upgrades:setRandomUpgrades()
        GAME_OBJECT:startLvl()
        self:remove()
    end
    local ladderCrank = pd.getCrankTicks(90)
    self.crank = math.abs(self.crank) + ladderCrank
    if math.abs(self.crank) > 160 then
        self:refresh()
    end
    if gridviewUpgrades.needsDisplay or self.refreshed then
        self.refreshed = false
        local gridviewImage = gfx.image.new(380,220)
        gfx.pushContext(gridviewImage)
            gridviewUpgrades:drawInRect(0,0,380,220)
        gfx.popContext()
        self:setImage(gridviewImage)
    end
end

function UpgradeMenuGrid:refresh()
    GAME_OBJECT.upgrades:setRandomUpgrades()
    self.refreshed = true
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
            GAME_OBJECT:startLvl()
            GAME_OBJECT.pause = false
            self:remove()
        end
        
    end
    if primaryGridviewUpgrades.needsDisplay then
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
