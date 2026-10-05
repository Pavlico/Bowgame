import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'screen'
import 'CoreLibs/ui'
import 'CoreLibs/timer'
import "upgradeMenu"
import 'talks/talks.lua'
import 'CoreLibs/nineslice'

local gfx = playdate.graphics
local pd = playdate
local talkCloud = pd.ui.gridview.new(0, 20)
local linesOfText = {}
local font = gfx.font.new("fonts/antiquity-print-10")
local smallfont = gfx.font.new("fonts/Mini Sans-table-9-10")
talkCloud.backgroundImage = gfx.nineSlice.new("images/ui/cloud", 12, 6, 10, 6)
talkCloud:setNumberOfColumns(1)
talkCloud:setNumberOfRows(1)
talkCloud:setCellPadding(5,5,1,1)
talkCloud:setContentInset(12,8,6,8)
function talkCloud:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = 0
    gfx.setFont(smallfont)
    for _, line in pairs(linesOfText) do
        gfx.drawTextInRect(line  , x, y + yAdd, width, height, nil, nil, kTextAlignment.left)
        yAdd = yAdd + 9 
    end
end
local talkCloudReverse = pd.ui.gridview.new(0, 20)
talkCloudReverse.backgroundImage = gfx.nineSlice.new("images/ui/cloud", 12, 6, 10, 6)
talkCloudReverse:setNumberOfColumns(1)
talkCloudReverse:setNumberOfRows(1)
talkCloudReverse:setCellPadding(5,5,1,1)
talkCloudReverse:setContentInset(12,8,6,8)
function talkCloudReverse:drawCell(section, row, column, selected, x, y, width, height)
    local yAdd = 0
    gfx.setFont(smallfont)
    for _, line in pairs(linesOfText) do
        gfx.drawTextInRect(line  , x, y + yAdd, width, height, nil, nil, kTextAlignment.left)
        yAdd = yAdd + 9 
    end
end

class('TalkCloud').extends(gfx.sprite)
function TalkCloud:init(type,speach,x,y)
    TalkCloud.super.init(self)
    self.parts = {}
    self.longestLineValue = 0
    self.longestLine = ""
    self.tableWidth = 0
    linesOfText = self:splitByBreak(speach)
    self.lines = #linesOfText
    self.maxY = math.max(28, self.lines * 12 + 12)
    self.maxX = math.max(80, (self.tableWidth or 0) + 42)
    self:setSize(self.maxX, self.maxY)
    self:setCenter(0.0, 0.0)
    self:setZIndex(1000)
    self.refreshed = false
    self.tableHeight = 9
    self.tabbleHAddition = 0
    self.pos = 0
    self.covers = {}
    self.coverStart = {}
    self.once = true
    self.activeCover = 1
    self.type = type
    if type == 'hero' then
        self.x = GAME_OBJECT.hero.x + 10
        self.y = GAME_OBJECT.hero.y - 12 - self.maxY
    elseif type == 'support' then
        self.x = 30
        self.y = 330
    else 
        self.x = x
        self.y = y
    end
    
    self:moveTo(self.x, self.y)
    self:add()
    function destroy()
        self:remove()
    end
    pd.timer.new(self.lines * 1000 + 1000, destroy)
end

function TalkCloud:update()
    TalkCloud.super.update(self)
    if self.type == 'hero' then
        self:moveTo(self.x, GAME_OBJECT.hero.y - 12 - self.maxY)
    end

    -- The bubble content (background + revealed text) only changes while the
    -- typewriter-style reveal is still running. Reallocating a gfx.image and
    -- redrawing the nineslice/text into it every single frame for the whole
    -- 2-6s a bubble stays on screen caused visible stutter, even though the
    -- averaged FPS counter stayed close to target. Reuse one image and stop
    -- touching it once the reveal has finished.
    if self.once == true or self.activeCover <= self.lines then
        if self.gridviewImage == nil then
            self.gridviewImage = gfx.image.new(self.maxX, self.maxY)
        end
        gfx.pushContext(self.gridviewImage)
        talkCloud:drawInRect(0, 0, self.maxX, self.maxY)
        if self.once == true then
            self.once = false
            self:initCovers()
        end
        self:coverText()
        gfx.popContext()
        self:setImage(self.gridviewImage)
    end
end

function TalkCloud:initCovers()
    for i = 1, self.lines do
        table.insert(self.covers, 0)
    end
end

function TalkCloud:coverText()
    for i, val in ipairs(self.covers) do
        gfx.setColor(gfx.kColorWhite)
        if i == self.activeCover then
            if val > self.parts[i] then
                self.activeCover = self.activeCover + 1
            end
            if self.parts[i] >= val then
                self.covers[i] = val + 4
                gfx.fillRect(val + 12, i * 9 - 2, self.parts[i]+12 - val, 9)
            end
        elseif i < self.activeCover then
        else
            gfx.fillRect(val + 12, i * 9 - 2, self.parts[i] +12 - val, 9)
        end
    end
end

function TalkCloud:splitByBreak(sentence)
    local resultArray = {}
    self.parts = {}
    self.tableWidth = 0
    self.longestLineValue = 0
    self.longestLine = ""

    local text = tostring(sentence or "")
    local currentLine = ""
    local i = 1
    while i <= #text do
        local token = text:sub(i, i + 3)
        if token == "<br>" then
            currentLine = currentLine:gsub("^%s*(.-)%s*$", "%1")
            if currentLine ~= "" then
                table.insert(resultArray, currentLine)
                gfx.setFont(smallfont)
                local partWidth = smallfont:getTextWidth(currentLine)
                self.tableWidth = math.max(self.tableWidth, partWidth)
                if #currentLine > self.longestLineValue then
                    self.longestLineValue = #currentLine
                    self.longestLine = currentLine
                end
                table.insert(self.parts, partWidth)
            end
            currentLine = ""
            i = i + 4
        else
            currentLine = currentLine .. text:sub(i, i)
            i = i + 1
        end
    end

    currentLine = currentLine:gsub("^%s*(.-)%s*$", "%1")
    if currentLine ~= "" then
        table.insert(resultArray, currentLine)
        gfx.setFont(smallfont)
        local partWidth = smallfont:getTextWidth(currentLine)
        self.tableWidth = math.max(self.tableWidth, partWidth)
        if #currentLine > self.longestLineValue then
            self.longestLineValue = #currentLine
            self.longestLine = currentLine
        end
        table.insert(self.parts, partWidth)
    end

    if #resultArray == 0 then
        resultArray = { "" }
    end

    gfx.setFont(smallfont)
    return resultArray
end

function AddCloud(characterType, speachType)
    local speach = GetRandomString(speachType)
    return TalkCloud(characterType,speach)
end
