-- Matcha VM Autofarm Script
-- Left click (punch) + spam Z, X, C + target Zombies folder

print("Autofarm Started - Remo")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Keycodes (Windows Virtual Key codes used by Matcha keypress)
local VK_Z = 0x5A
local VK_X = 0x58
local VK_C = 0x43

-- Config
local ATTACK_RANGE = 20       -- Max distance to target a zombie
local LOOP_DELAY = 0.1        -- Seconds between each farm cycle
local KEY_HOLD_TIME = 0.05    -- How long to hold each key

-- Utility: Get character root part
local function getRoot()
    local char = localPlayer.Character
    if char then
        return char:FindFirstChild("HumanoidRootPart")
    end
end

-- Utility: Get all zombies in workspace.Zombies
local function getZombies()
    local zombieFolder = workspace:FindFirstChild("Zombies")
    if not zombieFolder then return {} end

    local zombies = {}
    for _, zombie in ipairs(zombieFolder:GetChildren()) do
        local humanoid = zombie:FindFirstChildOfClass("Humanoid")
        local root = zombie:FindFirstChild("HumanoidRootPart")
        if humanoid and humanoid.Health > 0 and root then
            table.insert(zombies, zombie)
        end
    end
    return zombies
end

-- Utility: Get nearest zombie within range
local function getNearestZombie()
    local root = getRoot()
    if not root then return nil end

    local zombies = getZombies()
    local nearest = nil
    local nearestDist = math.huge

    for _, zombie in ipairs(zombies) do
        local zRoot = zombie:FindFirstChild("HumanoidRootPart")
        if zRoot then
            local dist = (root.Position - zRoot.Position).Magnitude
            if dist < nearestDist and dist <= ATTACK_RANGE then
                nearestDist = dist
                nearest = zombie
            end
        end
    end

    return nearest
end

-- Aim camera at a zombie's HumanoidRootPart using WorldToScreen
local function aimAtZombie(zombie)
    local zRoot = zombie:FindFirstChild("HumanoidRootPart")
    if not zRoot then return end

    local screenPos, onScreen = WorldToScreen(zRoot.Position)
    if onScreen then
        mousemoveabs(math.floor(screenPos.X), math.floor(screenPos.Y))
    end
end

-- Press and release a key
local function tapKey(keycode)
    keypress(keycode)
    task.wait(KEY_HOLD_TIME)
    keyrelease(keycode)
end

-- Main farm loop
local farming = true

notify("Autofarm Started", "Matcha Autofarm", 3)

task.spawn(function()
    while farming do
        if not isrbxactive() then
            task.wait(LOOP_DELAY)
            continue
        end

        local zombie = getNearestZombie()

        if zombie then
            -- Aim at zombie
            aimAtZombie(zombie)

            -- Left click (punch)
            mouse1click()

            task.wait(0.05)

            -- Spam Z, X, C abilities
            tapKey(VK_Z)
            task.wait(0.05)
            tapKey(VK_X)
            task.wait(0.05)
            tapKey(VK_C)
        end

        task.wait(LOOP_DELAY)
    end
end)

-- Optional: stop farming with a keybind (e.g. END key, VK = 0x23)
task.spawn(function()
    while true do
        if iskeypressed(0x23) then -- END key
            farming = false
            notify("Autofarm Stopped", "Matcha Autofarm", 3)
            break
        end
        task.wait(0.1)
    end
end)
