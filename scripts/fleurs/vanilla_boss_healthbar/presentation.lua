local root <const> = "/interface/bossbar/styles/"
local bosses <const> = table.create(0, 10)

-- Cropped sprites use the same top-left coordinates as the full-size artwork.
local function sprite(boss, name, x, y, width, height)
  return {image = root .. boss .. "/fx_" .. name .. ".png", x = x, y = y, width = width, height = height}
end

local function sequence(boss, name, count, x, y, width, height)
  local frames = table.create(count)
  for i = 1, count do frames[i] = sprite(boss, name .. i, x, y, width, height) end
  return frames
end

-- The definitions are shared; only the two live effect slots belong to the entry.
local function paint(data, frame, alpha, shift)
  if not frame then
    data.result.fx = nil
    return
  end
  local fx = data.effects
  if not fx then
    fx = {{}}
    data.effects = fx
  end
  local slot = fx[1]
  slot.image, slot.x, slot.y = frame.image, frame.x + (shift or 0), frame.y
  slot.width, slot.height, slot.alpha = frame.width, frame.height, alpha or 1
  data.result.fx = fx
end

-- An entry first seen mid-fight has not just taken damage or changed form.
local function transition(ctx, state)
  local data = ctx.data
  if state ~= data.state then
    data.changed = data.state ~= nil and ctx.time or nil
    data.state = state
  end
  return data.changed and ctx.time - data.changed or math.huge
end

local function tag(ctx, name)
  local actor = ctx.view and ctx.view.id and world.entity(ctx.view.id)
  if actor and actor.animationGlobalTag then return actor:animationGlobalTag(name) end
end

local function active(ctx, name)
  local actor = ctx.view and ctx.view.id and world.entity(ctx.view.id)
  if actor and actor.uniqueStatusEffectActive then return actor:uniqueStatusEffectActive(name) end
end

local function blink(frames, time, interval)
  local remaining = interval - time % interval
  if remaining < 0.18 then return frames[remaining > 0.055 and remaining < 0.125 and 2 or 1] end
end

local crystalEye = sequence("erchius", "blink", 2, 154, 21, 12, 11)
local crystalHit = sprite("erchius", "hit", 130, 0, 60, 46)
function bosses.erchius(ctx, data)
  if ctx.hit > 0 then
    paint(data, crystalHit, ctx.hit)
  else
    paint(data, blink(crystalEye, ctx.time, 4.3))
  end
end

local shellWindows = {{0.95, 1}, {0.58, 0.65}, {0.15, 0.25}}
local shards = sequence("ixodoom", "shard", 4, 105, 0, 110, 52)
local carapace = sprite("ixodoom", "carapace", 105, 0, 110, 52)
local function shellFill(ctx)
  for index, window in ipairs(shellWindows) do
    if ctx.ratio > window[1] and ctx.ratio <= window[2] then
      -- The shell is a local animation state, not a global tag. Vulnerability
      -- distinguishes exposed flesh from a new shell at a stage boundary.
      if active(ctx, "vulnerability") then break end
      return index, (ctx.ratio - window[1]) / (window[2] - window[1])
    end
  end
  return 0, 0
end

function bosses.ixodoom(ctx, data, result)
  if not result.layers then
    result.layers = {{id = "shell", image = root .. "ixodoom/shield.png", fillMode = "outer"}}
  end
  local stage, amount = shellFill(ctx)
  result.fill = math.min(1, ctx.ratio / 0.95)
  result.layers[1].value = amount
  result.resetTrail = stage ~= 0 and stage ~= data.state
  local elapsed = transition(ctx, stage)
  if elapsed < 0.24 then
    local step = math.floor(elapsed / 0.06)
    if stage == 0 then
      paint(data, shards[step + 1], 1 - step * 0.19)
    else
      paint(data, shards[4 - step], 0.45 + step * 0.16)
    end
  elseif stage ~= 0 and elapsed < 0.42 then
    paint(data, carapace, elapsed < 0.33 and 0.75 or 0.35)
  else
    result.fx = nil
  end
end

local noxShield = {{id = "nox_shield", value = 1, image = root .. "nox/shield.png",
  fillMode = "left", aboveOverlay = true, instant = true}}
local expand = sequence("nox", "aegis", 3, 8, 8, 304, 50)
local burst = sequence("nox", "burst", 4, 8, 8, 304, 50)
function bosses.nox(ctx, data, result)
  local shielded = active(ctx, "cultistshield") == true
  result.layers = shielded and noxShield or nil
  if data.state == nil then data.state = false end
  local elapsed = transition(ctx, shielded)
  if elapsed < 0.24 then
    local step = math.floor(elapsed / 0.06)
    paint(data, (shielded and expand or burst)[step + 1], 1 - step * 0.17)
  else
    result.fx = nil
  end
end

local elements = {
  yellow = {fill = root .. "kluex/fill_fire.png", overlay = root .. "kluex/overlay_fire.png"},
  blue = {fill = root .. "kluex/fill_ice.png", overlay = root .. "kluex/overlay_ice.png"}
}
local runes = {
  yellow = sprite("kluex", "runes_fire", 40, 0, 240, 56),
  blue = sprite("kluex", "runes_ice", 40, 0, 240, 56),
  [0] = sprite("kluex", "runes_phase1", 40, 0, 240, 56),
  [1] = sprite("kluex", "runes_phase2", 40, 0, 240, 56)
}
local runePulse = {0.65, 1, 0.78, 0.54, 0.34}
function bosses.kluex(ctx, data, result)
  local color = tag(ctx, "colorState")
  local images = elements[color] or (ctx.phase == 1 and ctx.style.phases[1].images or ctx.style.images)
  if images ~= result.images then
    data.previous = result.images
    result.images = images
  end
  local elapsed = transition(ctx, images)
  if elapsed < 0.35 or elements[color] then
    local intensity = elapsed < 0.35 and runePulse[1 + math.floor(elapsed / 0.07)] or 0.2
    paint(data, runes[color] or runes[ctx.phase], intensity)
    if elapsed < 0.14 then
      local echo = data.echo or {}
      data.echo = echo
      echo.image, echo.alpha = data.previous.overlay, elapsed < 0.07 and 0.5 or 0.25
      result.fx[2] = echo
    else
      result.fx[2] = nil
    end
  else
    result.fx = nil
  end
end

local stages = {stage1 = 1, stage2 = 2, stage3 = 3, stage4 = 4}
local apeArt <const> = table.create(4)
for i = 1, 4 do apeArt[i] = {overlay = root .. "apeboss/overlay_phase" .. i .. ".png"} end
local monitors = sequence("apeboss", "glitch", 4, 54, 4, 212, 43)
local displacement = {2, -3, 1, -1, 2, 0}
function bosses.apeboss(ctx, data, result)
  local stage = stages[tag(ctx, "stage")] or 1
  result.images = apeArt[stage]
  local elapsed = transition(ctx, stage)
  if elapsed < 0.3 then
    local step = 1 + math.floor(elapsed / 0.05)
    paint(data, monitors[stage], 1 - step * 0.1, displacement[step])
  else
    result.fx = nil
  end
end

local dragonStages = {stage1 = 1, stage2 = 2, stage3 = 3, dead = 3}
local cracks = {
  [2] = sprite("dragonboss", "crack2", 90, 8, 140, 50),
  [3] = sprite("dragonboss", "crack3", 90, 8, 140, 50)
}
function bosses.dragonboss(ctx, data, result)
  -- Ascending HP thresholds list the most damaged variant first.
  local stage = dragonStages[tag(ctx, "stage")] or (ctx.phase == 0 and 1 or 4 - ctx.phase)
  result.images = stage == 1 and ctx.style.images or ctx.style.phases[4 - stage].images
  if stage ~= data.state then data.cracked = data.state and stage > data.state end
  local elapsed = transition(ctx, stage)
  if data.cracked and elapsed < 0.24 then
    paint(data, cracks[stage], 1 - math.floor(elapsed / 0.06) * 0.25)
  else
    result.fx = nil
  end
end

local ruinEye = sequence("ruin", "blink", 2, 134, 12, 52, 46)
local iris = sprite("ruin", "pulse", 134, 12, 52, 46)
local heartbeat = {0.45, 0.92, 0.55, 0.25, 0.6, 0.36, 0.17}
function bosses.ruin(ctx, data)
  local lid = blink(ruinEye, ctx.time, 5.1)
  local pulse = ctx.ratio <= 0.25 and heartbeat[1 + math.floor(ctx.time * 12) % 12]
  if not lid and pulse then paint(data, iris, pulse) else paint(data, lid) end
end

local alerts = sequence("dreadwing", "warning", 2, 140, 36, 40, 18)
local warningPeriod = {phase1 = 2.1, phase2 = 1.25, phase3 = 0.7}
function bosses.dreadwing(ctx, data)
  local period = warningPeriod[tag(ctx, "phase")] or (ctx.ratio < 0.4 and 0.7 or ctx.ratio < 0.8 and 1.25 or 2.1)
  local tick = ctx.time % period
  paint(data, tick < 0.12 and alerts[1] or tick >= 0.22 and tick < 0.34 and alerts[2] or nil)
end

local arcs = sequence("shockhopper", "arc", 3, 120, 0, 80, 35)
local overload = sprite("shockhopper", "overload", 120, 0, 80, 35)
local robotPhases = {phase1 = 1, phase2 = 2, phase3 = 3, phase4 = 4}
function bosses.shockhopper(ctx, data)
  local phase = robotPhases[tag(ctx, "phase")] or
      (ctx.ratio < 0.25 and 4 or ctx.ratio < 0.5 and 3 or ctx.ratio < 0.8 and 2 or 1)
  local elapsed = transition(ctx, phase)
  if phase > 1 and elapsed < 0.42 then
    local tick = math.floor(elapsed / 0.07)
    paint(data, tick % 2 == 0 and overload or arcs[1 + tick // 2])
  else
    local tick = ctx.time % (phase == 4 and 0.85 or 2.6)
    paint(data, tick < 0.21 and arcs[1 + math.floor(tick / 0.07)] or nil, 0.78)
  end
end

local flames = sequence("swansong", "flame", 4, 140, 0, 40, 45)
function bosses.swansong(ctx, data, result)
  -- Vanilla drains the first pool, recharges it and maintains this effect for
  -- the entire final attack sequence. False is authoritative even below 50%.
  local final = active(ctx, "maxhealthreduction")
  result.resetTrail = final == true and data.final ~= true
  if final == nil then final = ctx.phase == 1 end
  data.final = final
  result.images = final and ctx.style.phases[1].images or ctx.style.images
  paint(data, final and flames[1 + math.floor(ctx.time * 10) % 4] or nil)
end

BossBarPresentation(function(ctx)
  local data = ctx.data
  if not data.result then
    data.result = table.create(0, 4)
    data.update = bosses[ctx.style.vanillaBoss]
  end
  data.update(ctx, data, data.result)
  return data.result
end)
