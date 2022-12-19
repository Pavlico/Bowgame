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
import "upgrades/arrows/doubleShoot"
import "upgrades/arrows/frostArrows"
import "upgrades/arrows/meduzaArrows"
import "upgrades/arrows/spinShoot"
import "upgrades/supporter/callDown"
import "upgrades/supporter/heavensGrace"
import "upgrades/supporter/willowWisp"
import "upgrades/tower/aeonShield"
import "upgrades/tower/guard"
import "upgrades/tower/repairTeam"
import "upgrades/tower/vanguard"
import "upgrades/arrows/rainOfArrows"
import "screen"
import "scenerio"
import "elevator"
import "env"

local gfx = playdate.graphics
local pd = playdate
local allUpgrades = {
    DoubleShoot(false),
    FrostArrows(false),
    MeduzaArrows(false),
    RainOfArrows(false),
    SpinShoot(false),
    CallDown(false),
    HeavensGrace(false),
    WillowWisp(false),
    AeonShield(false),
    RepairTeam(false),
    Vanguard(false)
}
gfx.setBackgroundColor(gfx.kColorClear)
local gridview = pd.ui.gridview.new(110, 190)
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
gfx.setColor(gfx.kColorBlack)
gridview.backgroundImage = gfx.nineSlice.new("images/ui/menu", 20, 20, 60, 60)
local selectImage = gfx.nineSlice.new("images/ui/select", 15, 15, 10, 10)


gridview:setNumberOfColumns(3)
gridview:setNumberOfRows(1)
gridview:setCellPadding(5,5,5,5)
gridview:setContentInset(10,10,10,10)
local upgrades = nil
function gridview:drawCell(section, row, column, selected, x, y, width, height)
    if selected then
        selectImage:drawInRect(x, y, width, height)
    else 
        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
    local upgradeImg = gfx.image.new(upgrades[column].image)
    local size, _ = upgradeImg:getSize()
    upgradeImg:draw(x + width/2 - size/2, y+10)
    gfx.setFont(font)
    gfx.drawTextInRect(upgrades[column].name, x, y+65, width, height, nil, nil, kTextAlignment.center)
    gfx.setFont(smallfont)
    gfx.drawTextInRect(upgrades[column].description, x, y+110, width, height+30, nil, nil, kTextAlignment.center)
end



class('UpgradeMenuGrid').extends(gfx.sprite)
function UpgradeMenuGrid:init()
    self:setCenter(0,0)
    self:moveTo(10,10)
    self:setZIndex(5)
    self:setIgnoresDrawOffset(true)
    upgrades = self:setRandomUpgrades()
    self:setVisible(false)
    function showDelay()
        self:setVisible(true)
        gridview.needsDisplay = true
    end
    pd.timer.new(1000, showDelay)
    self:add()
end

function UpgradeMenuGrid:update()
    UpgradeMenuGrid.super.update(self)
    gfx.setLineWidth(5)
    if pd.buttonJustPressed(pd.kButtonUp) then
        gridview:selectPreviousRow(false)
    elseif pd.buttonJustPressed(pd.kButtonDown) then
        gridview:selectNextRow(false)
    elseif pd.buttonJustPressed(pd.kButtonLeft) then
        gridview:selectPreviousColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonRight) then
        gridview:selectNextColumn(false)
    elseif pd.buttonJustPressed(pd.kButtonA) then
        local _, _ , column = gridview:getSelection()
        printTable(column)
        self:remove()
    end
    if gridview.needsDisplay then
        local gridviewImage = gfx.image.new(380,220)
        gfx.pushContext(gridviewImage)
            gridview:drawInRect(0,0,380,220)
        gfx.popContext()
        self:setImage(gridviewImage)
    end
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

function UpgradeMenuGrid:setRandomUpgrades()
    local nums = {}
    local randOne = getRandomNumber(11,1,0,0)
    local randTwo = getRandomNumber(11,1,randOne,0)
    local randThree = getRandomNumber(11,1,randOne,randTwo)
    return {allUpgrades[randOne],allUpgrades[randTwo],allUpgrades[randThree]}
end

function UpgradeMenuGrid:activateMenu()
    self.active = true
end

function UpgradeMenuGrid:deactivateMenu()
    self.active = false
end

