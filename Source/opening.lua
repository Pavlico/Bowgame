import 'CoreLibs/graphics'
import 'CoreLibs/sprites'
import 'CoreLibs/animation'
import 'CoreLibs/timer'
import 'talk'

local gfx = playdate.graphics
local pd = playdate

local openingCastleTable, _ = gfx.imagetable.new("images/background/opening-castle-table-400-240")
local openingTowerImage = gfx.image.new("images/background/opening-tower")
local openingHeroTable, _ = gfx.imagetable.new("images/hero/opening-hero-table-48-35")
local openingGameplayHeroTable, _ = gfx.imagetable.new("images/hero/heroStand")
local openingGameplayHeroAnimator = gfx.animation.loop.new(400, openingGameplayHeroTable)
local openingFireworksTable, _ = gfx.imagetable.new("images/background/opening-fireworks-table-64-64")
local openingRotorImageTable, _ = gfx.imagetable.new("images/buildings/rotor")
local openingRotorAnimator = gfx.animation.loop.new(100, openingRotorImageTable)
local openingGirlRunCapeTable, _ = gfx.imagetable.new("images/girl/girlrun-table-40-40")
local openingGirlRunHairTable, _ = gfx.imagetable.new("images/girl/girlrunhair-table-40-40")
local openingGirlIdleCapeTable, _ = gfx.imagetable.new("images/girl/idle-cape-table-40-40")
local openingGirlIdleHairTable, _ = gfx.imagetable.new("images/girl/idle-table-40-40")
local openingGirlTakeCapeTable, _ = gfx.imagetable.new("images/girl/takiecape-table-40-40")
local openingFlyMoveTable, _ = gfx.imagetable.new("images/enemies/fly/move-table-25-25")
local openingFlyDeathTable, _ = gfx.imagetable.new("images/enemies/fly/death-table-25-25")
local openingArrowImage = gfx.image.new("images/hero/arrow")
local openingHeroLoadTable, _ = gfx.imagetable.new("images/hero/arrowLoad-table-48-35")
local openingHeroChargeTable, _ = gfx.imagetable.new("images/hero/arrowCharge-table-48-35")
local openingHeroFireTable, _ = gfx.imagetable.new("images/hero/arrowFire-table-48-35")

local openingGirlRunCapeAnimator = gfx.animation.loop.new(90, openingGirlRunCapeTable)
local openingGirlRunHairAnimator = gfx.animation.loop.new(90, openingGirlRunHairTable)
local openingGirlIdleCapeAnimator = gfx.animation.loop.new(180, openingGirlIdleCapeTable)
local openingGirlIdleHairAnimator = gfx.animation.loop.new(270, openingGirlIdleHairTable)
local openingAButtonImage = gfx.image.new("images/ui/a")
local openingSkipFont = gfx.font.new("fonts/Mini Sans-table-9-10")
local DISPLAY_WIDTH, DISPLAY_HEIGHT = playdate.display.getSize()

local openingDialogueFallback = {
    { delayMs = 800, type = 'hero', text = 'How did I end up here...' },
    { delayMs = 3200, type = 'hero', text = 'Feels like everyone in the realm is celebrating the end of the war and I\'m stuck here' },
    { delayMs = 5800, type = 'hero', text = 'Geeeeeez.' },
    { delayMs = 8000, type = 'hero', text = 'Nobody\'s going to start a new war just when the first is over, right?' },
    { delayMs = 11000, type = 'lor', pointer = 'left', text = 'heeeelp...', x = 325, y = 86 },
    { delayMs = 13200, type = 'hero', text = 'Huh?' },
    { delayMs = 15600, type = 'hero', text = 'Did I hear someone?' },
    { delayMs = 18200, type = 'lor', pointer = 'left', text = 'PLEASE, SOMETHING IS CHASING ME, AAAAA...', x = 318, y = 112 },
    { delayMs = 21400, type = 'hero', text = 'What\'s going on!?' },
    { delayMs = 23800, type = 'hero', text = 'WHO ARE YOU? RELAX, LADY. THE WAR IS OVER. NOBODY IS GOING TO HURT YOU.' },
    { delayMs = 27000, type = 'lor', pointer = 'left', text = 'THERE\'S NO TIME!', x = 180, y = 212 },
    { delayMs = 29400, type = 'lor', pointer = 'left', text = 'PLEASE HELP!!!', x = 190, y = 225 },
    { delayMs = 32000, type = 'hero', text = '... at least I\'m not the only guy who is not partying' },
    { delayMs = 35000, type = 'hero', text = 'COMING!' },
}

local function normalizeSpeakerType(speakerType)
    if speakerType == 'opening' then
        return 'lor'
    end
    return speakerType
end

local function readTextFile(path)
    local file = pd.file.open(path, pd.file.kFileRead)
    if file == nil then
        return nil
    end

    local chunks = {}
    while true do
        local chunk = file:read(1024)
        if chunk == nil or chunk == '' then
            break
        end
        table.insert(chunks, chunk)
    end
    file:close()

    local text = table.concat(chunks)
    if text == '' then
        return nil
    end

    return text
end

local function extractJsonArrayByKey(jsonText, key)
    if type(jsonText) ~= 'string' or jsonText == '' then
        return nil
    end

    local keyPattern = '"' .. key .. '"'
    local keyStart = string.find(jsonText, keyPattern, 1, true)
    if keyStart == nil then
        return nil
    end

    local arrayStart = string.find(jsonText, '[', keyStart, true)
    if arrayStart == nil then
        return nil
    end

    local depth = 0
    local inString = false
    local escaped = false

    for i = arrayStart, #jsonText do
        local ch = jsonText:sub(i, i)
        if inString then
            if escaped then
                escaped = false
            elseif ch == '\\' then
                escaped = true
            elseif ch == '"' then
                inString = false
            end
        else
            if ch == '"' then
                inString = true
            elseif ch == '[' then
                depth = depth + 1
            elseif ch == ']' then
                depth = depth - 1
                if depth == 0 then
                    return jsonText:sub(arrayStart, i)
                end
            end
        end
    end

    return nil
end

local function tryDecodeJson(jsonText)
    if pd ~= nil and pd.json ~= nil and pd.json.decode ~= nil then
        return pd.json.decode(jsonText)
    end
    return nil
end

local function decodeJsonString(raw)
    if raw == nil then
        return ''
    end

    local s = raw
    s = s:gsub('\\"', '"')
    s = s:gsub('\\/', '/')
    s = s:gsub('\\n', '\n')
    s = s:gsub('\\r', '\r')
    s = s:gsub('\\t', '\t')
    s = s:gsub('\\\\', '\\')
    return s
end

local function parseOpeningSequenceWithoutJsonDecoder(rawJson)
    local arrayText = extractJsonArrayByKey(rawJson, 'openingSequence')
    if arrayText == nil then
        return nil
    end

    local sequence = {}
    for objectBody in arrayText:gmatch('{(.-)}') do
        local delayMs = tonumber(objectBody:match('"delayMs"%s*:%s*(%-?%d+)'))
        local speakerType = objectBody:match('"type"%s*:%s*"(.-)"')
        local text = objectBody:match('"text"%s*:%s*"(.-)"')
        local x = tonumber(objectBody:match('"x"%s*:%s*(%-?%d+)'))
        local y = tonumber(objectBody:match('"y"%s*:%s*(%-?%d+)'))
        local pointer = objectBody:match('"pointer"%s*:%s*"(.-)"')
        local pointerDirection = objectBody:match('"pointerDirection"%s*:%s*"(.-)"')
        local keepPrevious = objectBody:match('"keepPrevious"%s*:%s*true') ~= nil
        local allowOverlap = objectBody:match('"allowOverlap"%s*:%s*true') ~= nil

        if delayMs ~= nil and speakerType ~= nil and text ~= nil then
            local entry = {
                delayMs = delayMs,
                type = normalizeSpeakerType(speakerType),
                text = decodeJsonString(text),
            }
            if x ~= nil then
                entry.x = x
            end
            if y ~= nil then
                entry.y = y
            end
            if pointer ~= nil then
                entry.pointer = pointer
            end
            if pointerDirection ~= nil then
                entry.pointerDirection = pointerDirection
            end
            if keepPrevious then
                entry.keepPrevious = true
            end
            if allowOverlap then
                entry.allowOverlap = true
            end
            table.insert(sequence, entry)
        end
    end

    if #sequence == 0 then
        return nil
    end

    return sequence
end

local function loadOpeningDialogueSequence()
    local jsonPaths = {
        'talks/talks.json',
        'Source/talks/talks.json',
        'talks.json',
    }

    local rawJson = nil
    for _, path in ipairs(jsonPaths) do
        rawJson = readTextFile(path)
        if rawJson ~= nil then
            break
        end
    end

    if rawJson == nil then
        return openingDialogueFallback
    end

    local decoded = tryDecodeJson(rawJson)
    if decoded ~= nil and type(decoded.openingSequence) == 'table' then
        return decoded.openingSequence
    end

    -- If talks.json contains unsupported JSON elsewhere, still salvage openingSequence.
    local openingSequenceArrayJson = extractJsonArrayByKey(rawJson, 'openingSequence')
    if openingSequenceArrayJson ~= nil then
        local wrapped = '{"openingSequence":' .. openingSequenceArrayJson .. '}'
        local partial = tryDecodeJson(wrapped)
        if partial ~= nil and type(partial.openingSequence) == 'table' then
            return partial.openingSequence
        end
    end

    local parsedWithoutDecoder = parseOpeningSequenceWithoutJsonDecoder(rawJson)
    if parsedWithoutDecoder ~= nil then
        return parsedWithoutDecoder
    end

    return openingDialogueFallback
end

local function parseOpeningScene2SequenceWithoutJsonDecoder(rawJson)
    local arrayText = extractJsonArrayByKey(rawJson, 'openingScene2Sequence')
    if arrayText == nil then
        return nil
    end

    local sequence = {}
    for objectBody in arrayText:gmatch('{(.-)}') do
        local delayMs = tonumber(objectBody:match('"delayMs"%s*:%s*(%-?%d+)'))
        local speakerType = objectBody:match('"type"%s*:%s*"(.-)"')
        local text = objectBody:match('"text"%s*:%s*"(.-)"')
        local key = objectBody:match('"key"%s*:%s*"(.-)"')
        local pointer = objectBody:match('"pointer"%s*:%s*"(.-)"')
        local fixedWidthText = objectBody:match('"fixedWidthText"%s*:%s*"(.-)"')
        local event = objectBody:match('"event"%s*:%s*"(.-)"')
        local group = objectBody:match('"group"%s*:%s*"(.-)"')
        local cloudOffsetY = tonumber(objectBody:match('"cloudOffsetY"%s*:%s*(%-?%d+)'))

        if delayMs ~= nil and speakerType ~= nil and text ~= nil then
            local entry = {
                delayMs = delayMs,
                type = speakerType,
                text = decodeJsonString(text),
                group = group,
                cloudOffsetY = cloudOffsetY,
            }
            if pointer ~= nil then
                entry.pointer = pointer
            end
            if key ~= nil then
                entry.key = decodeJsonString(key)
            end
            if fixedWidthText ~= nil then
                entry.fixedWidthText = decodeJsonString(fixedWidthText)
            end
            if event ~= nil then
                entry.event = decodeJsonString(event)
            end
            table.insert(sequence, entry)
        end
    end

    if #sequence == 0 then
        return nil
    end

    return sequence
end

local function loadOpeningScene2DialogueSequence()
    local jsonPaths = {
        'talks/talks.json',
        'Source/talks/talks.json',
        'talks.json',
    }

    local rawJson = nil
    for _, path in ipairs(jsonPaths) do
        rawJson = readTextFile(path)
        if rawJson ~= nil then
            break
        end
    end

    if rawJson == nil then
        return {}
    end

    local decoded = tryDecodeJson(rawJson)
    if decoded ~= nil and type(decoded.openingScene2Sequence) == 'table' then
        return decoded.openingScene2Sequence
    end

    local openingScene2ArrayJson = extractJsonArrayByKey(rawJson, 'openingScene2Sequence')
    if openingScene2ArrayJson ~= nil then
        local wrapped = '{"openingScene2Sequence":' .. openingScene2ArrayJson .. '}'
        local partial = tryDecodeJson(wrapped)
        if partial ~= nil and type(partial.openingScene2Sequence) == 'table' then
            return partial.openingScene2Sequence
        end
    end

    local parsedWithoutDecoder = parseOpeningScene2SequenceWithoutJsonDecoder(rawJson)
    if parsedWithoutDecoder ~= nil then
        return parsedWithoutDecoder
    end

    return {}
end

class('OpeningHero').extends(gfx.sprite)
function OpeningHero:init()
    OpeningHero.super.init(self)
    self.animationTimer = nil
    self:setCenter(0, 0)
    self:moveTo(130, 162)
    self:setZIndex(5)
    self:setImage(openingHeroTable[1])
    self:add()
    self:startLoopFrames(1, 2, 1000)
end

function OpeningHero:stopAnimationTimer()
    if self.animationTimer ~= nil then
        self.animationTimer:remove()
        self.animationTimer = nil
    end
end

function OpeningHero:setFrame(frame)
    local image = openingHeroTable and openingHeroTable[frame] or nil
    if image ~= nil then
        self:setImage(image)
    end
end

function OpeningHero:startLoopFrames(startFrame, endFrame, stepMs)
    self:stopAnimationTimer()
    local frame = startFrame
    local function advance()
        if self.removed then
            return
        end
        self:setFrame(frame)
        frame = frame + 1
        if frame > endFrame then
            frame = startFrame
        end
        self.animationTimer = pd.timer.new(stepMs, advance)
    end
    advance()
end

function OpeningHero:playFramesOnce(startFrame, endFrame, stepMs, onDone)
    self:stopAnimationTimer()
    local frame = startFrame
    local function advance()
        if self.removed then
            return
        end
        self:setFrame(frame)
        if frame >= endFrame then
            if onDone ~= nil then
                onDone()
            end
            return
        end
        frame = frame + 1
        self.animationTimer = pd.timer.new(stepMs, advance)
    end
    advance()
end

function OpeningHero:update()
    OpeningHero.super.update(self)
end

class('OpeningFirework').extends(gfx.sprite)
function OpeningFirework:init(x, y, startFrame, endFrame, frameStepMs, onBurstCallback)
    OpeningFirework.super.init(self)
    self.startFrame = startFrame
    self.endFrame = endFrame
    self.frame = startFrame
    self.frameStepMs = frameStepMs or 50
    self.longFrameStepMs = self.frameStepMs * 2
    self.onBurstCallback = onBurstCallback
    self.burstFrame = startFrame + 3
    self.burstTriggered = false
    self.animationTimer = nil
    self:setCenter(0, 0)
    self:moveTo(x, y)
    self:setZIndex(20)
    self:setImage(openingFireworksTable[self.startFrame])
    self:add()

    local function advanceFrame()
        if self.animationTimer ~= nil then
            self.animationTimer:remove()
            self.animationTimer = nil
        end

        self.frame = self.frame + 1
        if self.frame > self.endFrame then
            self:setImage(nil)
            self:remove()
            return
        end

        self:tick()

        local nextDelay = self.frame >= self.startFrame + 4 and self.frame <= self.startFrame + 5 and self.longFrameStepMs or self.frameStepMs
        self.animationTimer = pd.timer.new(nextDelay, advanceFrame)
    end

    self.frame = self.startFrame
    self:tick()
    self.animationTimer = pd.timer.new(self.frameStepMs, advanceFrame)
end

function OpeningFirework:update()
    OpeningFirework.super.update(self)
end

function OpeningFirework:tick()
    self:setImage(openingFireworksTable[self.frame])

    if not self.burstTriggered and self.frame >= self.startFrame + 4 and self.onBurstCallback ~= nil then
        self.burstTriggered = true
        self.onBurstCallback(self.x, self.y)
    end
end

class('OpeningSceneElevatorLine').extends(gfx.sprite)
function OpeningSceneElevatorLine:init()
    OpeningSceneElevatorLine.super.init(self)
    self:setBounds(0, 0, 60, 740)
    self:moveTo(59, 390)
    self:setZIndex(5)
    self:add()
end

class('OpeningGirl').extends(gfx.sprite)
function OpeningGirl:init(startX, groundY, stopX, options)
    OpeningGirl.super.init(self)
    options = options or {}
    self:setZIndex(100)
    self:moveTo(startX, groundY)
    self:add()

    self.stopX = stopX or 200
    self.behindHeroOffsetX = -10
        self.behindHeroOffsetY = -3
    self.runSpeedCape = 1.92
    self.runSpeedHair = self.runSpeedCape
    self.idleBrakeDistance = 8
    self.idleBrakeMinStep = 0.2
    self.idleBrakeStepStart = 1.4
    self.idleBrakeRemaining = 0
    self.timerRefs = {}
    self.mirroredCache = {}
    self.currentLoop = openingGirlRunCapeAnimator
    self.idleCapeLoopFrame = 3
    self.idleCapeLoopTick = 0
    self.idleCapeLoopEvery = 6
    self.autoCapeOffEnabled = options.autoCapeOffEnabled ~= false
    self.autoRunAfterCape = options.autoRunAfterCape ~= false
    self.state = 'running_cape'

    if openingGirlRunCapeTable ~= nil then
        self:setImage(openingGirlRunCapeTable[1])
    end
end

function OpeningGirl:getMirroredImage(image)
    if image == nil then
        return nil
    end

    local cached = self.mirroredCache[image]
    if cached ~= nil then
        return cached
    end

    local width, height = image:getSize()
    local mirrored = gfx.image.new(width, height)
    gfx.pushContext(mirrored)
    image:draw(0, 0, gfx.kImageFlippedX)
    gfx.popContext()
    self.mirroredCache[image] = mirrored
    return mirrored
end

function OpeningGirl:addTimer(timer)
    table.insert(self.timerRefs, timer)
    return timer
end

function OpeningGirl:scheduleIdleCapePause()
    self.state = 'idle_cape'
    self.idleBrakeRemaining = self.idleBrakeDistance

    -- idle-cape uses a staged sequence: frames 1-2 once, then loop 3-4 only.
    self.currentLoop = nil
    if openingGirlIdleCapeTable ~= nil and #openingGirlIdleCapeTable >= 2 then
        self:setImage(openingGirlIdleCapeTable[1])
        self:addTimer(pd.timer.new(180, function()
            if self.removed or self.state ~= 'idle_cape' then
                return
            end
            self:setImage(openingGirlIdleCapeTable[2])
            self:addTimer(pd.timer.new(180, function()
                if self.removed or self.state ~= 'idle_cape' then
                    return
                end
                self.state = 'idle_cape_loop_34'
                self.idleCapeLoopFrame = 3
                self.idleCapeLoopTick = 0
                self:setImage(openingGirlIdleCapeTable[3])
            end))
        end))
    elseif openingGirlIdleCapeTable ~= nil and #openingGirlIdleCapeTable >= 1 then
        self:setImage(openingGirlIdleCapeTable[1])
    end

    self:addTimer(pd.timer.new(5000, function()
        if self.removed then
            return
        end
        if self.autoCapeOffEnabled then
            self:startTakeCape()
        end
    end))
end

function OpeningGirl:startTakeCape()
    self.state = 'taking_cape'
    self.currentLoop = nil

    local frame = 1
    local endFrame = openingGirlTakeCapeTable and #openingGirlTakeCapeTable or 0
    if endFrame == 0 then
        self:beginRunHairAfterDelay()
        return
    end

    local function nextFrame()
        if self.removed then
            return
        end
        self:setImage(openingGirlTakeCapeTable[frame])
        if frame >= endFrame then
            self:beginRunHairAfterDelay()
            return
        end
        frame = frame + 1
        self:addTimer(pd.timer.new(110, nextFrame))
    end

    nextFrame()
end

function OpeningGirl:beginRunHairAfterDelay()
    self.state = 'post_cape_pause'
    -- The scene starts the run to the elevator itself once the conversation ends.
    if self.autoRunAfterCape == false then
        return
    end
    self:addTimer(pd.timer.new(2000, function()
        if self.removed then
            return
        end
        self:startRunningToElevator()
    end))
end

function OpeningGirl:startRunningToElevator()
    self.state = 'running_hair_to_elevator'
    self.currentLoop = openingGirlRunHairAnimator
end

function OpeningGirl:getElevatorMeetPoint()
    local scene = OPENING_SCENE
    if scene ~= nil and scene.hero ~= nil then
        return scene.hero.x + self.behindHeroOffsetX, scene.hero.y + self.behindHeroOffsetY
    end
    return self.x, self.y
end

function OpeningGirl:update()
    OpeningGirl.super.update(self)

    if self.state == 'idle_cape' or self.state == 'idle_cape_loop_34' then
        if self.idleBrakeRemaining > 0 then
            local brakeRatio = self.idleBrakeRemaining / self.idleBrakeDistance
            local brakeStep = self.idleBrakeMinStep + (self.idleBrakeStepStart - self.idleBrakeMinStep) * brakeRatio
            if brakeStep > self.idleBrakeRemaining then
                brakeStep = self.idleBrakeRemaining
            end
            self.idleBrakeRemaining = self.idleBrakeRemaining - brakeStep
            self:moveTo(self.x - brakeStep, self.y)
        end
    end

    if self.currentLoop ~= nil then
        local currentImage = self.currentLoop:image()
        if self.state == 'idle_hair_on_elevator' and currentImage ~= nil then
            self:setImage(self:getMirroredImage(currentImage))
        else
            self:setImage(currentImage)
        end
    end

    if self.state == 'running_cape' then
        local nextX = self.x - self.runSpeedCape
        if nextX <= self.stopX then
            nextX = self.stopX
            self:moveTo(nextX, self.y)
            self:scheduleIdleCapePause()
            return
        end
        self:moveTo(nextX, self.y)
        return
    end

    if self.state == 'running_hair_to_elevator' then
        local targetX, targetY = self:getElevatorMeetPoint()
        local nextX = self.x - self.runSpeedHair
        if nextX <= targetX then
            nextX = targetX
            self.state = 'idle_hair_on_elevator'
            -- Static pose on the elevator: no idle animation.
            self.currentLoop = nil
            if openingGirlIdleHairTable ~= nil and openingGirlIdleHairTable[1] ~= nil then
                self:setImage(self:getMirroredImage(openingGirlIdleHairTable[1]))
            end
            self:setZIndex(101)
        end

        -- Keep ground-running flat; don't shift Y while she runs without cape.
        self:moveTo(nextX, self.y)
        return
    end

    if self.state == 'idle_cape_loop_34' then
        if openingGirlIdleCapeTable ~= nil and #openingGirlIdleCapeTable >= 4 then
            self.idleCapeLoopTick = self.idleCapeLoopTick + 1
            if self.idleCapeLoopTick >= self.idleCapeLoopEvery then
                self.idleCapeLoopTick = 0
                if self.idleCapeLoopFrame == 3 then
                    self.idleCapeLoopFrame = 4
                else
                    self.idleCapeLoopFrame = 3
                end
                self:setImage(openingGirlIdleCapeTable[self.idleCapeLoopFrame])
            end
        end
        return
    end

    if self.state == 'idle_hair_on_elevator' then
        local targetX, targetY = self:getElevatorMeetPoint()
        self:moveTo(targetX, targetY)
    end
end

function OpeningGirl:stopAllTimers()
    for _, timer in ipairs(self.timerRefs or {}) do
        if timer ~= nil then
            timer:remove()
        end
    end
    self.timerRefs = {}
end

class('OpeningScene2Fly').extends(gfx.sprite)
function OpeningScene2Fly:init(x, y, targetX)
    OpeningScene2Fly.super.init(self)
    self.state = 'moving'
    self.speed = 1.15
    self.targetX = targetX or 200
    self.deathFrame = 1
    self.deathTick = 0
    self.deathTickEvery = 4
    self:setZIndex(120)
    self:moveTo(x, y)
    if openingFlyMoveTable ~= nil then
        self:setImage(openingFlyMoveTable[1])
    end
    self:add()
end

function OpeningScene2Fly:update()
    OpeningScene2Fly.super.update(self)
    if self.state == 'moving' then
        if openingFlyMoveTable ~= nil and #openingFlyMoveTable > 0 then
            self.moveTick = (self.moveTick or 0) + 1
            if self.moveTick >= 3 then
                self.moveTick = 0
                self.moveFrame = (self.moveFrame or 1) + 1
                if self.moveFrame > #openingFlyMoveTable then
                    self.moveFrame = 1
                end
                self:setImage(openingFlyMoveTable[self.moveFrame])
            end
        end

        local nextX = self.x - self.speed
        if nextX <= self.targetX then
            nextX = self.targetX
        end
        self:moveTo(nextX, self.y)
        return
    end

    if self.state == 'dying' and openingFlyDeathTable ~= nil and #openingFlyDeathTable > 0 then
        self.deathTick = self.deathTick + 1
        if self.deathTick >= self.deathTickEvery then
            self.deathTick = 0
            self.deathFrame = self.deathFrame + 1
            if self.deathFrame > #openingFlyDeathTable then
                self:remove()
                self.state = 'dead'
                return
            end
            self:setImage(openingFlyDeathTable[self.deathFrame])
        end
    end
end

function OpeningScene2Fly:die()
    if self.state ~= 'moving' then
        return
    end
    self.state = 'dying'
    self.deathFrame = 1
    self.deathTick = 0
    if openingFlyDeathTable ~= nil and #openingFlyDeathTable > 0 then
        self:setImage(openingFlyDeathTable[1])
    end
end

class('OpeningScene2Arrow').extends(gfx.sprite)
function OpeningScene2Arrow:init(x, y, target, onHit)
    OpeningScene2Arrow.super.init(self)
    self.target = target
    self.onHit = onHit
    self.speed = 8.8
    self.startX = x
    self:setZIndex(130)
    self:moveTo(x, y)
    self:setImage(openingArrowImage)
    self:add()
end

function OpeningScene2Arrow:update()
    OpeningScene2Arrow.super.update(self)
    if self.target == nil or self.target.removed then
        self:remove()
        return
    end

    local nextX = self.x + self.speed
    self:moveTo(nextX, self.y)

    if nextX >= self.target.x then
        if self.onHit ~= nil then
            self.onHit(self.target)
        end
        self:remove()
    end
end

function OpeningSceneElevatorLine:draw()
    gfx.setColor(gfx.kColorWhite)
    gfx.setLineWidth(1)
    local topY = 0
    local bottomY = 0
    if OPENING_SCENE ~= nil and OPENING_SCENE.elevatorY ~= nil then
        bottomY = math.max(0, math.floor(OPENING_SCENE.elevatorY - 40))
    end
    gfx.drawLine(0, topY, 0, bottomY)
end

class('OpeningScene').extends()
function OpeningScene:init(startGameCallback)
    OPENING_SCENE = self
    self.startGameCallback = startGameCallback or function() end
    self.skipConfirmArmed = false
    self.skipInputEnabled = false
    self.skipInputTimer = pd.timer.new(500, function()
        self.skipInputEnabled = true
        self.skipInputTimer = nil
    end)

    self.bg = gfx.sprite.new()
    local castleImage = openingCastleTable and openingCastleTable[1] or gfx.image.new("images/background/opening-castle")
    self.bg:setImage(castleImage)
    self.bg:setCenter(0, 0)
    -- self.bg:moveTo(200, 120)
    self.bg:setZIndex(1)
    self.bg:add()

    self.castleFlashTimer = nil
    self.castleAnimTimer = nil
    self:setCastleFrame(1)

    self.tower = gfx.sprite.new()
    self.tower:setImage(openingTowerImage)
    self.tower:setCenter(0, 0)
    self.tower:moveTo(100, 180)
    self.tower:setZIndex(10)
    self.tower:add()

    self.hero = OpeningHero()
    self.fireworks = {}
    self.nextFireworkTimer = nil
    self.fireworksStopped = false
    self.dialogueTimers = {}
    self.dialogueClouds = {}
    self.activeDialogueCloudByType = {}
    self.blackoutTimer = nil
    self.blackoutStarted = false
    self.helpLoopStarted = false
    self.wellAnimationPlayed = false

    local function addDialogueCloud(type, text, x, y, keepPrevious, pointerDirection)
        local speakerType = normalizeSpeakerType(type or 'lor')
        if keepPrevious ~= true then
            local previousCloud = self.activeDialogueCloudByType[speakerType]
            if previousCloud ~= nil then
                previousCloud:remove()
                self.activeDialogueCloudByType[speakerType] = nil
            end
        end

        local resolvedPointerDirection = pointerDirection or 'right'
        if speakerType == 'lor' and pointerDirection == nil then
            resolvedPointerDirection = 'left'
        end

        local cloud = TalkCloud(speakerType, text, x, y, {
            pointerDirection = resolvedPointerDirection,
        })
        table.insert(self.dialogueClouds, cloud)
        self.activeDialogueCloudByType[speakerType] = cloud
        return cloud
    end

    local function scheduleDialogue(delayMs, callback)
        local timer = pd.timer.new(delayMs, function()
            if self.finished == true then
                return
            end
            callback()
        end)
        table.insert(self.dialogueTimers, timer)
    end

    local function spawnRandomFirework()
        if self.fireworksStopped == true then
            return
        end
        local launchPoints = {150, 200, 260}
        local x = launchPoints[math.random(1, #launchPoints)]
        local y = math.random(0, 30)
        local groups = {
            {1, 7},
            {8, 14},
            {15, 22},
        }
        local chosen = groups[math.random(1, #groups)]
        local frameForX = {
            [150] = 2,
            [200] = 3,
            [260] = 4,
        }

        local firework = OpeningFirework(x, y, chosen[1], chosen[2], 60, function()
            self:setCastleFrame(frameForX[x] or 1)
        end)
        table.insert(self.fireworks, firework)
    end

    local function scheduleRandomFirework()
        if self.finished == true or self.fireworksStopped == true then
            return
        end
        spawnRandomFirework()
        local nextDelay = math.random(1200, 3500)
        self.nextFireworkTimer = pd.timer.new(nextDelay, function()
            scheduleRandomFirework()
        end)
    end

    scheduleRandomFirework()

    -- Opening conversation sequence loaded from JSON.
    local openingSequence = loadOpeningDialogueSequence()
    for _, entry in ipairs(openingSequence) do
        local delayMs = tonumber(entry.delayMs) or 0
        local speakerType = normalizeSpeakerType(entry.type or 'lor')
        local text = tostring(entry.text or '')
        local x = tonumber(entry.x)
        local y = tonumber(entry.y)
        local keepPrevious = entry.keepPrevious == true or entry.allowOverlap == true
        local pointerDirection = entry.pointerDirection or entry.pointer
        scheduleDialogue(delayMs, function()
            addDialogueCloud(speakerType, text, x, y, keepPrevious, pointerDirection)

            local textLower = text:lower()
            if self.helpLoopStarted ~= true and textLower:find("heeeelp", 1, true) ~= nil then
                self.helpLoopStarted = true
                if self.hero ~= nil then
                    self.hero:startLoopFrames(3, 5, 120)
                end
            end

            if self.wellAnimationPlayed ~= true and textLower:find("well...", 1, true) ~= nil and textLower:find("not partying", 1, true) ~= nil then
                self.wellAnimationPlayed = true
                if self.hero ~= nil then
                    self.hero:playFramesOnce(6, 8, 140, function()
                        if self.hero ~= nil then
                            self.hero:setFrame(8)
                        end
                    end)
                end
            end

            if self.blackoutStarted ~= true and text == "COMING! HANG ON!" then
                local startBlackoutTimer = pd.timer.new(2000, function()
                    if self.finished ~= true then
                        self:startBlackoutTransition()
                    end
                end)
                table.insert(self.dialogueTimers, startBlackoutTimer)
            end
        end)
    end

    -- Keep the intro on screen for two minutes before transitioning to the actual game.
    pd.timer.new(120000, function()
        self:finish()
    end)
end

function OpeningScene:applyCastleFrame(frameIndex)
    if self.bg == nil then
        return
    end

    local image = openingCastleTable and openingCastleTable[frameIndex] or nil
    if image == nil then
        image = gfx.image.new("images/background/opening-castle")
    end
    self.bg:setImage(image)
end

function OpeningScene:stopCastleAnimationTimers()
    if self.castleFlashTimer ~= nil then
        self.castleFlashTimer:remove()
        self.castleFlashTimer = nil
    end
    if self.castleAnimTimer ~= nil then
        self.castleAnimTimer:remove()
        self.castleAnimTimer = nil
    end
end

function OpeningScene:startCastleLoop(startFrame, endFrame, stepMs)
    self:stopCastleAnimationTimers()
    local frame = startFrame
    local function advance()
        if self.finished == true then
            return
        end
        self:applyCastleFrame(frame)
        frame = frame + 1
        if frame > endFrame then
            frame = startFrame
        end
        self.castleAnimTimer = pd.timer.new(stepMs, advance)
    end
    advance()
end

function OpeningScene:playCastleRangeOnce(startFrame, endFrame, stepMs)
    self:stopCastleAnimationTimers()
    local frame = startFrame
    local function advance()
        if self.finished == true then
            return
        end
        self:applyCastleFrame(frame)
        if frame >= endFrame then
            self:setCastleFrame(1)
            return
        end
        frame = frame + 1
        self.castleAnimTimer = pd.timer.new(stepMs, advance)
    end
    advance()
end

function OpeningScene:stopFireworks()
    self.fireworksStopped = true
    if self.nextFireworkTimer ~= nil then
        self.nextFireworkTimer:remove()
        self.nextFireworkTimer = nil
    end

    for _, firework in ipairs(self.fireworks or {}) do
        if firework ~= nil then
            if firework.animationTimer ~= nil then
                firework.animationTimer:remove()
            end
            firework:remove()
        end
    end
    self.fireworks = {}
end

function OpeningScene:startBlackoutTransition()
    if self.blackoutStarted == true or self.finished == true then
        return
    end
    self.blackoutStarted = true
    self:stopFireworks()
    self:stopCastleAnimationTimers()

    self.blackoutTimer = pd.timer.new(900, 0, DISPLAY_HEIGHT, pd.easingFunctions.linear)
    self.blackoutTimer.timerEndedCallback = function()
        if self.finished ~= true then
            self:finish()
        end
    end
end

function OpeningScene:update()
    if self.finished == true then
        return
    end

    if self.skipInputEnabled and pd.buttonJustPressed(pd.kButtonA) then
        if self.skipConfirmArmed == true then
            self:finish()
            return
        end
        self.skipConfirmArmed = true
    end

    if self.skipConfirmArmed == true then
        self:drawSkipHint()
    end

    if self.blackoutTimer ~= nil then
        gfx.setColor(gfx.kColorBlack)
        local blackoutHeight = math.floor(self.blackoutTimer.value or 0)
        gfx.fillRect(0, 0, DISPLAY_WIDTH, blackoutHeight)
    end
end

function OpeningScene:drawSkipHint()
    local skipText = "skip"
    gfx.setFont(openingSkipFont)
    local textW = openingSkipFont and openingSkipFont:getTextWidth(skipText) or 20
    local textH = openingSkipFont and openingSkipFont:getHeight() or 10
    local iconW, iconH = 10, 10
    if openingAButtonImage ~= nil then
        iconW, iconH = openingAButtonImage:getSize()
    end

    local padding = 8
    local gap = 4
    local contentW = iconW + gap + textW
    local contentH = math.max(iconH, textH)
    local radius = math.max(46, contentW + padding)

    gfx.setColor(gfx.kColorWhite)
    gfx.fillCircleAtPoint(400, 0, radius)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawCircleAtPoint(400, 0, radius)

    local contentX = 400 - contentW - padding
    local contentY = padding + ((radius - padding - contentH) // 2)

    local iconX = contentX
    local iconY = contentY + (contentH - iconH) // 2
    if openingAButtonImage ~= nil then
        openingAButtonImage:draw(iconX + 25, iconY - 20)
    else
        gfx.drawText("A", iconX, iconY)
    end

    local textX = iconX + iconW + gap - 5
    local textY = contentY + (contentH - textH) // 2
    gfx.drawText(skipText, textX, textY)
end

function OpeningScene:setCastleFrame(frameIndex)
    self:applyCastleFrame(frameIndex)
    self:stopCastleAnimationTimers()

    if frameIndex ~= 1 then
        self.castleFlashTimer = pd.timer.new(600, function()
            if self.bg ~= nil then
                self:applyCastleFrame(1)
            end
        end)
    end
end

function OpeningScene:finish()
    if self.finished == true then
        return
    end
    self.finished = true
    if self.skipInputTimer ~= nil then
        self.skipInputTimer:remove()
        self.skipInputTimer = nil
    end
    if OPENING_SCENE == self then
        OPENING_SCENE = nil
    end

    self:stopCastleAnimationTimers()

    if self.nextFireworkTimer ~= nil then
        self.nextFireworkTimer:remove()
        self.nextFireworkTimer = nil
    end

    for _, timer in ipairs(self.dialogueTimers or {}) do
        if timer ~= nil then
            timer:remove()
        end
    end
    self.dialogueTimers = {}

    for _, cloud in ipairs(self.dialogueClouds or {}) do
        if cloud ~= nil then
            cloud:remove()
        end
    end
    self.dialogueClouds = {}
    self.activeDialogueCloudByType = {}

    if self.cloud ~= nil then
        self.cloud:remove()
        self.cloud = nil
    end

    if self.hero ~= nil then
        self.hero:stopAnimationTimer()
        self.hero:remove()
        self.hero = nil
    end

    for _, firework in ipairs(self.fireworks or {}) do
        if firework ~= nil then
            if firework.animationTimer ~= nil then
                firework.animationTimer:remove()
            end
            firework:remove()
        end
    end
    self.fireworks = {}

    if self.tower ~= nil then
        self.tower:remove()
        self.tower = nil
    end

    if self.bg ~= nil then
        self.bg:remove()
        self.bg = nil
    end

    if self.startGameCallback ~= nil then
        self.startGameCallback()
    end
end

class('OpeningScene2').extends()
function OpeningScene2:init(startGameCallback)
    OPENING_SCENE = self
    self.startGameCallback = startGameCallback or function() end
    self.finished = false
    self.skipConfirmArmed = false
    self.skipInputEnabled = false
    self.skipInputTimer = pd.timer.new(500, function()
        if self.finished ~= true then
            self.skipInputEnabled = true
        end
        self.skipInputTimer = nil
    end)
    self.finishTimer = nil
    self.dialogueTimers = {}
    self.dialogueClouds = {}
    self.activeGirlCloud = nil
    self.activeHeroCloud = nil
    self.activeHeroCloudFollowsHero = false
    self.activeHeroText = nil
    self.activeHeroCloudMode = nil
    self.flyEnemy = nil
    self.heroShotArrow = nil
    self.flyThreatStarted = false
    self.flyThreatQueued = false
    self.flyThreatResolved = false
    self.flyInterceptTriggered = false
    self.flyVisibleLineTriggered = false
    self.heroShotFired = false
    self.elevatorIntercepting = false
    self.elevatorInterceptTargetY = nil
    self.elevatorInterceptLowerOffset = 7
    self.heroShootAnimating = false
    self.heroChargeAnimating = false
    self.heroChargeFrame = 1
    self.finalElevatorDialogueStarted = false
    self.levelStartArmed = false
    self.openingScene2LineByKey = {}

    -- Match the initial in-level camera framing (ladder at start position ~240 => offsetY -160).
    gfx.setDrawOffset(0, -160)

    self.bg = gfx.sprite.new()
    local levelBackground = gfx.image.new("images/background/background")
    self.bg:setSize(playdate.display.getSize())
    self.bg:setImage(levelBackground)
    self.bg:setCenter(0, 0)
    self.bg:moveTo(0, -240)
    self.bg:setZIndex(-32768)
    self.bg:add()

    self.rotor = gfx.sprite.new()
    self.rotor:setImage(openingRotorAnimator:image())
    self.rotor:moveTo(15, 15)
    self.rotor:setZIndex(5)
    self.rotor:add()

    self.line = OpeningSceneElevatorLine()

    self.elevator = gfx.sprite.new()
    local elevatorImage = gfx.image.new("images/buildings/ladder.png")
    self.elevator:setImage(elevatorImage)
    self.elevator:setZIndex(5)
    self.elevator:add()

    self.hero = gfx.sprite.new()
    local heroImage = openingGameplayHeroTable and openingGameplayHeroTable[1] or gfx.image.new("images/hero/opening-hero-table-48-35")
    self.hero:setImage(heroImage)
    self.hero:setZIndex(100)
    self.hero:add()

    self.elevatorX = 30
    self.elevatorStartY = 50
    self.elevatorMaxDownY = GROUND_LEVEL_Y - 30
    self.elevatorTargetY = self.elevatorMaxDownY
    self.elevatorOffscreenY = 40
    self.elevatorY = self.elevatorStartY
    self.elevatorSpeed = 1.014
    self.elevatorUpSpeed = 1.35 * 0.5
    self.heroYOffset = 10
    self.elevatorAscending = false
    self.elevatorOffscreenReached = false
    self.elevatorHold = false
    self.elevatorVelocity = 0
    self.elevator:moveTo(self.elevatorX, self.elevatorY)
    self.hero:moveTo(self.elevatorX, self.elevatorY + self.heroYOffset)

    self.girl = nil

    local function scheduleDialogue(delayMs, callback)
        local timer = pd.timer.new(delayMs, function()
            if self.finished == true then
                return
            end
            callback()
        end)
        table.insert(self.dialogueTimers, timer)
    end

    scheduleDialogue(3000, function()
        if self.girl == nil then
            self.girl = OpeningGirl(440, 370, 200, { autoCapeOffEnabled = false, autoRunAfterCape = false })
        end
    end)

    local openingScene2Sequence = loadOpeningScene2DialogueSequence()
    self.talkGroups = {}
    for _, entry in ipairs(openingScene2Sequence) do
        if type(entry.key) == 'string' and type(entry.text) == 'string' then
            self.openingScene2LineByKey[entry.key] = entry.text
        end
        if type(entry.group) == 'string' then
            self.talkGroups[entry.group] = self.talkGroups[entry.group] or {}
            table.insert(self.talkGroups[entry.group], entry)
        end
    end

    for _, entry in ipairs(openingScene2Sequence) do
        local delayMs = tonumber(entry.delayMs) or 0
        local speakerType = tostring(entry.type or 'girl')
        local text = tostring(entry.text or '')
        local event = entry.event
        local key = entry.key
        local pointerDirection = entry.pointerDirection or entry.pointer or 'right'
        local fixedWidthText = entry.fixedWidthText

        -- Entries with a key are lookup-only lines used by scripted events.
        -- They live in talks.json with the same object shape, but are not part
        -- of the timed auto-play sequence.
        -- Entries with a group are played by playTalkGroup when their scene event happens.
        if key ~= nil or entry.group ~= nil then
            goto continue_opening_scene2_sequence
        end

        scheduleDialogue(delayMs, function()
            if speakerType == 'girl' then
                if self.girl == nil then
                    return
                end
                if self.activeGirlCloud ~= nil then
                    self.activeGirlCloud:remove()
                    self.activeGirlCloud = nil
                end
                local girlX = self.girl.x + 4
                if self.girl.state == 'running_cape' or self.girl.state == 'running_hair_to_elevator' then
                    girlX = girlX - 20
                end
                local girlY = self.girl.y - 37
                local cloud = TalkCloud('lor', text, girlX, girlY, {
                    pointerDirection = pointerDirection,
                    fixedWidthText = fixedWidthText,
                })
                self.activeGirlCloud = cloud
                table.insert(self.dialogueClouds, cloud)
            else
                if self.activeHeroCloud ~= nil then
                    self.activeHeroCloud:remove()
                    self.activeHeroCloud = nil
                end
                local heroX = (self.hero and self.hero.x) or 150
                local heroY = (self.hero and self.hero.y) or 162
                local cloud = TalkCloud('lor', text, heroX + 10, heroY - 40, {
                    pointerDirection = 'right',
                })
                self.activeHeroCloud = cloud
                table.insert(self.dialogueClouds, cloud)
            end

            if text == 'STOP!' or event == 'startFlyThreat' then
                if self.flyThreatStarted ~= true and self.flyThreatQueued ~= true then
                    self.flyThreatQueued = true
                    local delayedStart = pd.timer.new(3000, function()
                        self.flyThreatQueued = false
                        if self.finished ~= true and self.flyThreatStarted ~= true then
                            self:startFlyThreatSequence()
                        end
                    end)
                    table.insert(self.dialogueTimers, delayedStart)
                end
            end
        end)

        ::continue_opening_scene2_sequence::
    end
end

function OpeningScene2:getLine(key)
    if self.openingScene2LineByKey ~= nil then
        local value = self.openingScene2LineByKey[key]
        if type(value) == 'string' then
            return value
        end
    end
    return ''
end

-- During the post-fly conversation every cloud (hero or girl) points right at Adora.
function OpeningScene2:getAdoraCloudPosition(cloudHeight)
    return self.girl.x + 4, self.girl.y - 9 - cloudHeight
end

function OpeningScene2:spawnGirlCloud(text, fixedWidthText)
    if self.girl == nil then
        return
    end
    if self.activeGirlCloud ~= nil then
        self.activeGirlCloud:remove()
        self.activeGirlCloud = nil
    end
    if self.adoraConversationActive == true then
        local cloud = TalkCloud('lor', text, 0, 0, {
            pointerDirection = 'right',
            pointerVertical = 'down',
            fixedWidthText = fixedWidthText,
        })
        cloud:moveTo(self:getAdoraCloudPosition(cloud.maxY))
        self.activeGirlCloud = cloud
        table.insert(self.dialogueClouds, cloud)
        return
    end
    local isElevatorPhase = self.girl ~= nil and self.girl.state == 'idle_hair_on_elevator'
    local pointerDirection = 'left'
    local pointerVertical = 'down'
    local cloudX = self.girl.x - 100
    local cloudY = self.girl.y - 37
    local isGirlRunning = self.girl.state == 'running_cape' or self.girl.state == 'running_hair_to_elevator'
    if isGirlRunning then
        cloudX = cloudX - 20
    end

    if isElevatorPhase then
        cloudY = cloudY + 7
        pointerDirection = 'right'
        pointerVertical = 'down'
        cloudX = self.girl.x + 24
    end

    local cloud = TalkCloud('lor', text, cloudX, cloudY, {
        pointerDirection = pointerDirection,
        pointerVertical = pointerVertical,
        fixedWidthText = fixedWidthText,
    })
    self.activeGirlCloud = cloud
    table.insert(self.dialogueClouds, cloud)
end

function OpeningScene2:spawnHeroCloud(text, followHero)
    if self.activeHeroCloud ~= nil then
        self.activeHeroCloud:remove()
        self.activeHeroCloud = nil
    end
    self.activeHeroCloudFollowsHero = followHero == true

    local heroX = (self.hero and self.hero.x) or 150
    local heroY = (self.hero and self.hero.y) or 162
    local cloudY = heroY - 40
    local isElevatorPhase = self.activeHeroCloudFollowsHero ~= true
        and self.girl ~= nil and self.girl.state == 'idle_hair_on_elevator'
    local cloudX = heroX + 10
    local pointerDirection = 'right'
    local pointerVertical = 'down'
    if isElevatorPhase then
        pointerDirection = 'right'
        pointerVertical = 'up'
        if self.activeGirlCloud ~= nil then
            cloudX = self.activeGirlCloud.x + 10
            cloudY = self.activeGirlCloud.y + (self.activeGirlCloud.maxY or 28) + 8 + (self.heroCloudOffsetY or 0)
        end
    end
    local cloud = TalkCloud('lor', text, cloudX, cloudY, {
        pointerDirection = pointerDirection,
        pointerVertical = pointerVertical,
        -- In the elevator scene the text sits 4px lower while the cloud stays put.
        textOffsetY = isElevatorPhase and 4 or 0,
    })
    self.activeHeroCloud = cloud
    self.activeHeroText = text
    self.activeHeroCloudMode = isElevatorPhase and 'elevator' or 'normal'
    table.insert(self.dialogueClouds, cloud)
end

function OpeningScene2:startHeroChargeAnimation()
    if self.hero == nil or self.heroChargeAnimating then
        return
    end
    self.heroChargeAnimating = true
    self.heroChargeFrame = 1

    local function tickChargeLoop()
        if self.hero == nil or self.heroChargeAnimating ~= true then
            return
        end
        if openingHeroChargeTable ~= nil and #openingHeroChargeTable > 0 then
            self.hero:setImage(openingHeroChargeTable[self.heroChargeFrame])
            self.heroChargeFrame = self.heroChargeFrame + 1
            if self.heroChargeFrame > #openingHeroChargeTable then
                self.heroChargeFrame = 1
            end
        end
        local t = pd.timer.new(100, tickChargeLoop)
        table.insert(self.dialogueTimers, t)
    end

    local loadFrame = 1
    local function tickLoadOnce()
        if self.hero == nil or self.heroChargeAnimating ~= true then
            return
        end
        if openingHeroLoadTable ~= nil and #openingHeroLoadTable > 0 then
            self.hero:setImage(openingHeroLoadTable[loadFrame])
        end

        if openingHeroLoadTable == nil or loadFrame >= #openingHeroLoadTable then
            self.heroChargeFrame = 1
            tickChargeLoop()
            return
        end

        loadFrame = loadFrame + 1
        local t = pd.timer.new(30, tickLoadOnce)
        table.insert(self.dialogueTimers, t)
    end

    tickLoadOnce()
end

function OpeningScene2:stopHeroChargeAnimation()
    self.heroChargeAnimating = false
    if self.hero ~= nil and openingGameplayHeroTable ~= nil then
        self.hero:setImage(openingGameplayHeroTable[1])
    end
end

function OpeningScene2:startFlyThreatSequence()
    if self.flyThreatStarted or self.girl == nil then
        return
    end
    self.flyThreatStarted = true

    local spawnX = DISPLAY_WIDTH + 20
    local spawnY = self.hero.y
    self.flyEnemy = OpeningScene2Fly(spawnX, spawnY, self.girl.x + 8)
    self.flyVisibleLineTriggered = false

    self:playTalkGroup('flyThreat')
end

function OpeningScene2:playHeroShootAnimation(onFire)
    if self.hero == nil then
        if onFire ~= nil then
            onFire()
        end
        return
    end
    if self.heroShootAnimating then
        return
    end
    self.heroShootAnimating = true
    self:stopHeroChargeAnimation()

    local fireFrame = 1

    local function playFireFrames()
        if self.hero == nil then
            self.heroShootAnimating = false
            return
        end

        if openingHeroFireTable ~= nil and #openingHeroFireTable > 0 then
            self.hero:setImage(openingHeroFireTable[fireFrame])
        end

        if fireFrame == 1 and onFire ~= nil then
            onFire()
        end

        if openingHeroFireTable == nil or fireFrame >= #openingHeroFireTable then
            if openingGameplayHeroTable ~= nil then
                self.hero:setImage(openingGameplayHeroTable[1])
            end
            self.heroShootAnimating = false
            return
        end

        fireFrame = fireFrame + 1
        local t = pd.timer.new(80, playFireFrames)
        table.insert(self.dialogueTimers, t)
    end

    playFireFrames()
end

function OpeningScene2:heroFireCutsceneArrow()
    if self.hero == nil or self.flyEnemy == nil or self.heroShotFired then
        return
    end
    self.heroShotFired = true
    if self.heroShotArrow ~= nil then
        self.heroShotArrow:remove()
        self.heroShotArrow = nil
    end

    self:playHeroShootAnimation(function()
        if self.hero == nil or self.flyEnemy == nil then
            return
        end
        local arrowY = self.hero.y - 8
        self.heroShotArrow = OpeningScene2Arrow(self.hero.x + 20, arrowY, self.flyEnemy, function(target)
            if target ~= nil then
                target:die()
            end
            self.flyEnemy = nil
            self.flyThreatResolved = true
            self.elevatorIntercepting = false
            self.elevatorInterceptTargetY = nil
            self.elevatorAscending = false
            self.elevatorOffscreenReached = false
            self.elevatorHold = true
            self:stopHeroChargeAnimation()
            self:startPostFlyConversation()
        end)
    end)
end

-- Scripted events a talks.json entry can trigger through its "event" field.
function OpeningScene2:runTalkEvent(eventName)
    local girl = self.girl
    if eventName == 'takeCape' then
        if girl ~= nil then
            girl:startTakeCape()
        end
    elseif eventName == 'elevatorToAdora' then
        -- Elevator drops to Adora's level the moment this event fires.
        self.elevatorHold = false
        if girl ~= nil then
            self.elevatorTargetY = girl.y - self.heroYOffset - girl.behindHeroOffsetY
        end
    elseif eventName == 'girlRunsToElevator' then
        self.adoraConversationActive = false
        if girl ~= nil and girl.removed ~= true then
            girl:startRunningToElevator()
        end
    elseif eventName == 'startLevel' then
        self.levelStartArmed = true
    end
end

-- Plays the openingScene2Sequence entries tagged with "group" in order. Each entry's
-- delayMs is the wait after the previous entry of the group (after the trigger for the first).
function OpeningScene2:playTalkGroup(groupName)
    local entries = self.talkGroups[groupName] or {}
    local index = 1
    local function scheduleNext()
        local entry = entries[index]
        if entry == nil then
            return
        end
        index = index + 1
        local timer = pd.timer.new(math.max(1, tonumber(entry.delayMs) or 0), function()
            if self.finished == true then
                return
            end
            if entry.event ~= nil then
                self:runTalkEvent(entry.event)
            end
            local text = tostring(entry.text or '')
            if text ~= '' then
                self.heroCloudOffsetY = tonumber(entry.cloudOffsetY) or 0
                if entry.type == 'girl' then
                    -- The hero's "HUH" reaction stays up alongside the girl's shouts.
                    if self.activeHeroCloud ~= nil and self.activeHeroCloudFollowsHero ~= true then
                        self.activeHeroCloud:remove()
                        self.activeHeroCloud = nil
                    end
                    self:spawnGirlCloud(text, entry.fixedWidthText)
                else
                    if self.activeGirlCloud ~= nil then
                        self.activeGirlCloud:remove()
                    end
                    self:spawnHeroCloud(text)
                end
            end
            scheduleNext()
        end)
        table.insert(self.dialogueTimers, timer)
    end
    scheduleNext()
end

function OpeningScene2:startPostFlyConversation()
    self.adoraConversationActive = true
    self:playTalkGroup('postFly')
end

function OpeningScene2:startElevatorConversation()
    self:playTalkGroup('elevator')
end

function OpeningScene2:update()
    if self.finished == true then
        return
    end

    self.rotor:setImage(openingRotorAnimator:image())
    if self.hero ~= nil and self.heroChargeAnimating ~= true and self.heroShootAnimating ~= true
        and openingGameplayHeroAnimator ~= nil then
        self.hero:setImage(openingGameplayHeroAnimator:image())
    end

    if self.skipInputEnabled and pd.buttonJustPressed(pd.kButtonA) then
        if self.skipConfirmArmed == true then
            -- Cover the screen (drawn last every frame in main.lua) before and during game setup.
            BLACKOUT_UNTIL = math.huge
            self:finish()
            BLACKOUT_UNTIL = pd.getCurrentTimeMilliseconds() + 1000
            return
        end
        self.skipConfirmArmed = true
    end

    if self.skipConfirmArmed == true then
        local offsetX, offsetY = gfx.getDrawOffset()
        gfx.setDrawOffset(0, 0)
        self:drawSkipHint()
        gfx.setDrawOffset(offsetX, offsetY)
    end

    if self.adoraConversationActive == true and self.girl ~= nil then
        if self.activeGirlCloud ~= nil then
            self.activeGirlCloud:moveTo(self:getAdoraCloudPosition(self.activeGirlCloud.maxY))
        end
    elseif self.activeGirlCloud ~= nil and self.girl ~= nil then
        local girlCloudX = self.girl.x - 100
        local girlCloudY = self.girl.y - 37
        if self.girl.state == 'running_cape' or self.girl.state == 'running_hair_to_elevator' then
            girlCloudX = girlCloudX - 20
        end
        if self.girl.state == 'idle_hair_on_elevator' then
            girlCloudX = self.girl.x + 24
            girlCloudY = girlCloudY + 7
        end
        self.activeGirlCloud:moveTo(girlCloudX, girlCloudY)
    end
    if self.activeHeroCloud ~= nil and self.activeHeroCloud.removed == true then
        self.activeHeroCloud = nil
    end
    if self.activeHeroCloud ~= nil and self.hero ~= nil then
        local isElevatorPhase = self.activeHeroCloudFollowsHero ~= true
            and self.girl ~= nil and self.girl.state == 'idle_hair_on_elevator'
        local desiredMode = isElevatorPhase and 'elevator' or 'normal'
        if self.activeHeroText ~= nil and self.activeHeroCloudMode ~= desiredMode then
            self:spawnHeroCloud(self.activeHeroText)
        end

        if isElevatorPhase and self.activeGirlCloud ~= nil then
            local heroCloudX = self.activeGirlCloud.x + 10
            local heroCloudY = self.activeGirlCloud.y + (self.activeGirlCloud.maxY or 28) + 8 + (self.heroCloudOffsetY or 0)
            self.activeHeroCloud:moveTo(heroCloudX, heroCloudY)
        else
            local heroCloudY = self.hero.y - 12 - (self.activeHeroCloud.maxY or 28)
            self.activeHeroCloud:moveTo(self.hero.x + 10, heroCloudY)
        end
    end

    if self.flyThreatStarted and self.flyEnemy ~= nil and self.flyVisibleLineTriggered ~= true then
        if self.flyEnemy.x <= DISPLAY_WIDTH - 5 then
            self.flyVisibleLineTriggered = true
            self:spawnHeroCloud(self:getLine('huh'), true)
        end
    end

    if self.elevatorAscending ~= true and self.elevatorAscendScheduled ~= true and self.girl ~= nil
        and self.girl.state == 'idle_hair_on_elevator' and self.elevatorY >= self.elevatorTargetY then
        self.elevatorAscendScheduled = true
        table.insert(self.dialogueTimers, pd.timer.new(2000, function()
            if self.finished ~= true then
                self.elevatorAscending = true
            end
        end))
    end

    if self.flyThreatStarted and not self.flyThreatResolved and not self.flyInterceptTriggered and self.flyEnemy ~= nil and self.girl ~= nil then
        local xDistance = self.flyEnemy.x - self.girl.x
        if xDistance <= 100 then
            self.flyInterceptTriggered = true
            self.elevatorIntercepting = true
            self.elevatorInterceptTargetY = math.min(
                self.flyEnemy.y - self.heroYOffset + self.elevatorInterceptLowerOffset,
                self.elevatorMaxDownY
            )
            self:startHeroChargeAnimation()
        end
    end

    if self.finalElevatorDialogueStarted ~= true and self.girl ~= nil and self.girl.state == 'idle_hair_on_elevator' then
        self.finalElevatorDialogueStarted = true
        self:startElevatorConversation()
    end

    if self.elevatorAscending == true then
        if self.elevatorOffscreenReached ~= true then
            self:stepElevator(self.elevatorOffscreenY, self.elevatorUpSpeed, false)
            if self.elevatorY <= self.elevatorOffscreenY then
                self.elevatorY = self.elevatorOffscreenY
                self.elevatorOffscreenReached = true
            end
        end
        self:applyElevatorPosition()
        if self.girl ~= nil and self.girl.state == 'idle_hair_on_elevator' then
            self.girl:moveTo(self.hero.x - 8, self.hero.y - 3)
        end

        if self.elevatorOffscreenReached == true and self.levelStartArmed == true then
            self:finish()
            return
        end
    elseif self.elevatorIntercepting == true and self.elevatorInterceptTargetY ~= nil then
        if self.flyEnemy ~= nil then
            self.elevatorInterceptTargetY = math.min(
                self.flyEnemy.y - self.heroYOffset + self.elevatorInterceptLowerOffset,
                self.elevatorMaxDownY
            )
        end

        self:stepElevator(self.elevatorInterceptTargetY, self.elevatorSpeed, true)
        self:applyElevatorPosition()

        if math.abs(self.elevatorY - self.elevatorInterceptTargetY) <= 0.1 then
            self:heroFireCutsceneArrow()
        end
    else
        if self.elevatorHold ~= true then
            self:stepElevator(self.elevatorTargetY, self.elevatorSpeed, true)
        end
        self:applyElevatorPosition()
    end
end

-- Eases the elevator toward targetY: accelerates smoothly and, when decelerate is
-- true, brakes so it settles on the target instead of stopping abruptly.
function OpeningScene2:stepElevator(targetY, maxSpeed, decelerate)
    local accel = 0.04
    local distance = targetY - self.elevatorY
    if math.abs(distance) < 0.05 and math.abs(self.elevatorVelocity) < 0.1 then
        self.elevatorY = targetY
        self.elevatorVelocity = 0
        return
    end
    local direction = distance >= 0 and 1 or -1
    local desiredSpeed = maxSpeed
    if decelerate then
        desiredSpeed = math.min(maxSpeed, math.sqrt(2 * accel * math.abs(distance)))
    end
    local desiredVelocity = direction * desiredSpeed
    local delta = desiredVelocity - self.elevatorVelocity
    if delta > accel then
        delta = accel
    elseif delta < -accel then
        delta = -accel
    end
    self.elevatorVelocity = self.elevatorVelocity + delta
    self.elevatorY = self.elevatorY + self.elevatorVelocity
    if (direction > 0 and self.elevatorY > targetY) or (direction < 0 and self.elevatorY < targetY) then
        if decelerate then
            self.elevatorY = targetY
            self.elevatorVelocity = 0
        end
    end
end

function OpeningScene2:applyElevatorPosition()
    -- Round once so the elevator and hero always move by the same whole pixels.
    local y = math.floor(self.elevatorY + 0.5)
    self.elevator:moveTo(self.elevatorX, y)
    self.hero:moveTo(self.elevatorX, y + self.heroYOffset)
end

function OpeningScene2:drawSkipHint()
    local skipText = "skip"
    gfx.setFont(openingSkipFont)
    local textW = openingSkipFont and openingSkipFont:getTextWidth(skipText) or 20
    local textH = openingSkipFont and openingSkipFont:getHeight() or 10
    local iconW, iconH = 10, 10
    if openingAButtonImage ~= nil then
        iconW, iconH = openingAButtonImage:getSize()
    end

    local padding = 8
    local gap = 4
    local contentW = iconW + gap + textW
    local contentH = math.max(iconH, textH)
    local radius = math.max(46, contentW + padding)

    gfx.setColor(gfx.kColorWhite)
    gfx.fillCircleAtPoint(400, 0, radius)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawCircleAtPoint(400, 0, radius)

    local contentX = 400 - contentW - padding
    local contentY = padding + ((radius - padding - contentH) // 2)

    local iconX = contentX
    local iconY = contentY + (contentH - iconH) // 2
    if openingAButtonImage ~= nil then
        openingAButtonImage:draw(iconX + 25, iconY - 20)
    else
        gfx.drawText("A", iconX, iconY)
    end

    local textX = iconX + iconW + gap - 5
    local textY = contentY + (contentH - textH) // 2
    gfx.drawText(skipText, textX, textY)
end

function OpeningScene2:finish()
    if self.finished == true then
        return
    end
    self.finished = true
    if self.skipInputTimer ~= nil then
        self.skipInputTimer:remove()
        self.skipInputTimer = nil
    end

    if OPENING_SCENE == self then
        OPENING_SCENE = nil
    end

    if self.finishTimer ~= nil then
        self.finishTimer:remove()
        self.finishTimer = nil
    end

    for _, timer in ipairs(self.dialogueTimers or {}) do
        if timer ~= nil then
            timer:remove()
        end
    end
    self.dialogueTimers = {}

    for _, cloud in ipairs(self.dialogueClouds or {}) do
        if cloud ~= nil then
            cloud:remove()
        end
    end
    self.dialogueClouds = {}
    self.activeGirlCloud = nil
    self.activeHeroCloud = nil

    if self.hero ~= nil then
        self.hero:remove()
        self.hero = nil
    end
    if self.girl ~= nil then
        self.girl:stopAllTimers()
        self.girl:remove()
        self.girl = nil
    end
    if self.flyEnemy ~= nil then
        self.flyEnemy:remove()
        self.flyEnemy = nil
    end
    if self.heroShotArrow ~= nil then
        self.heroShotArrow:remove()
        self.heroShotArrow = nil
    end
    if self.elevator ~= nil then
        self.elevator:remove()
        self.elevator = nil
    end
    if self.line ~= nil then
        self.line:remove()
        self.line = nil
    end
    if self.rotor ~= nil then
        self.rotor:remove()
        self.rotor = nil
    end
    if self.tower ~= nil then
        self.tower:remove()
        self.tower = nil
    end
    if self.bg ~= nil then
        self.bg:remove()
        self.bg = nil
    end

    if self.startGameCallback ~= nil then
        self.startGameCallback()
    end
end
