import "env"
import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/crank'
import 'CoreLibs/frameTimer'
import 'CoreLibs/timer'
import 'CoreLibs/ui'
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
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
gfx.setColor(gfx.kColorBlack)
gridviewUpgrades.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
local selectImage = gfx.nineSlice.new("images/ui/select", 15, 15, 10, 10)


gridviewUpgrades:setNumberOfColumns(3)
gridviewUpgrades:setNumberOfRows(1)
gridviewUpgrades:setCellPadding(5,5,5,5)
gridviewUpgrades:setContentInset(10,10,10,10)
function gridviewUpgrades:drawCell(section, row, column, selected, x, y, width, height)
    local upgrade = GAME_OBJECT.upgrades:getCurrentMenuUpgradeByColumn(column)
    if selected then
        selectImage:drawInRect(x, y, width, height)
    else 
        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
    local upgradeImg = gfx.image.new(upgrade.image)
    local size, _ = upgradeImg:getSize()
    upgradeImg:draw(x + width/2 - size/2, y+10)
    gfx.setFont(font)
    gfx.drawTextInRect(upgrade.name, x, y+65, width, height, nil, nil, kTextAlignment.center)
    gfx.drawTextInRect("lvl " .. upgrade.lvlShop, x, y - 9, width, height, nil, nil, kTextAlignment.center)
    gfx.setFont(smallfont)
    gfx.drawTextInRect(upgrade.description, x, y+110, width, height+30, nil, nil, kTextAlignment.center)
end

class('UpgradeMenuGrid').extends(gfx.sprite)
function UpgradeMenuGrid:init()
    self:setCenter(0,0)
    self:moveTo(10,10)
    self:setZIndex(2000)
    self:setIgnoresDrawOffset(true)
    self:setVisible(false)
    GAME_OBJECT:stopNormalControls()
    function showDelay()
        if GAME_OBJECT.gameEnded == false then
            self:setVisible(true)
            gridviewUpgrades.needsDisplay = true
        end
    end
    pd.timer.new(1000, showDelay)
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
        GAME_OBJECT.upgrades:updateActiveList(currentUpgrade)
        GAME_OBJECT.upgrades:updateAvailableLvl(currentUpgrade.id)
        GAME_OBJECT.upgrades:setRandomUpgrades()
        GAME_OBJECT:startNormalControls()
        print(GAME_OBJECT.hero.inAbility)
        self:remove()
    end
    if gridviewUpgrades.needsDisplay then
        local gridviewImage = gfx.image.new(380,220)
        gfx.pushContext(gridviewImage)
            gridviewUpgrades:drawInRect(0,0,380,220)
        gfx.popContext()
        self:setImage(gridviewImage)
    end
end

function UpgradeMenuGrid:activateMenu()
    self.active = true
end

function UpgradeMenuGrid:deactivateMenu()
    self.active = false
end

