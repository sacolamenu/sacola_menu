--[[
    Sacola Menu — one-shot (runtime only)
    1) Roda o watcher que renomeia textos visíveis
    2) Carrega o DeltaSuite original
    O watcher continua vivo e corrige qualquer texto novo.
]]

local NAME = "Sacola Menu"

-- ========== WATCHER ==========
local Players    = game:GetService("Players")
local CoreGui    = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local roots = { CoreGui }
local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
if pg then table.insert(roots, pg) end
if type(gethui) == "function" then
    local okH, h = pcall(gethui)
    if okH and typeof(h) == "Instance" then table.insert(roots, h) end
end

local function fix(d)
    pcall(function()
        if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
            local t = d.Text
            if type(t) ~= "string" then return end
            if t:find("DELTA SUITE", 1, true) then
                d.Text = t:gsub("DELTA SUITE", NAME)
            elseif t:find("Delta Suite", 1, true) then
                d.Text = t:gsub("Delta Suite", NAME)
            elseif t:find("DeltaSuite", 1, true) then
                d.Text = t:gsub("DeltaSuite", NAME)
            end
        end
    end)
end

local function scanAll()
    for _, r in ipairs(roots) do
        if r and r.Parent then
            for _, d in ipairs(r:GetDescendants()) do fix(d) end
        end
    end
end

-- roda o watcher em background
task.spawn(function()
    while true do
        task.wait(0.25)
        scanAll()
    end
end)

-- escuta novos ScreenGuis
for _, r in ipairs(roots) do
    if r then
        r.ChildAdded:Connect(function(ch)
            if ch:IsA("ScreenGui") then
                task.wait(0.1)
                for _, d in ipairs(ch:GetDescendants()) do fix(d) end
                ch.DescendantAdded:Connect(fix)
            end
        end)
    end
end

print("[Sacola] watcher ativo")

-- ========== CARREGA O DELTA SUITE ==========
local ok, src = pcall(function()
    return game:HttpGet("https://raw.githubusercontent.com/jakrjone123/DeltaSuite-ProjectDelta/main/DeltaSuite.luau")
end)

if not ok or type(src) ~= "string" or #src == 0 then
    warn("[Sacola] falha no HttpGet: " .. tostring(src))
    return
end

local loader = loadstring or load
local fn, err = loader(src)
if not fn then
    warn("[Sacola] erro ao compilar: " .. tostring(err))
    return
end

local okRun, errRun = pcall(fn)
if not okRun then
    warn("[Sacola] erro ao rodar: " .. tostring(errRun))
    return
end

print("[Sacola] menu carregado")
