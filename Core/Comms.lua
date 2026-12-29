-- Messages between ConvrgeForever users, on one addon channel.
--
--   CF.Comms.On(topic, fn(text, sender, channel))
--   CF.Comms.Raw(prefix, key, text, channel)       a text as it is on another addon's channel, at the same pace;
--   CF.Comms.Hear(prefix, fn(text, sender, channel))  a newer one with the same key replaces one still waiting
--   CF.Comms.Send(topic, text, channel, target)   channel = "PARTY" | "RAID" | "GUILD" | "INSTANCE_CHAT" | "WHISPER"
--
-- Long texts are cut up and put together again. Sending is spread out to stay
-- under the client's limit, and waits while the client locks addon messages
-- (encounters); anything older than a minute by then is dropped. A newer message
-- on the same topic and channel replaces one still waiting. What arrives comes
-- from another player's client: check it before using it.
--
-- On the wire: "1:<topic>:<id>:<part>:<parts>:<text>".

local _, CF = ...
local M = {}
CF.Comms = M

local PREFIX = "CVRGE"
local CHUNK, MAX_PARTS = 200, 40
local BURST, PER_SECOND = 8, 1
local STALE, PART_WAIT = 60, 30

local handlers, queue, inbox = {}, {}, {}
local tokens, filled = BURST, 0
local nextID = 0
local ticker, registered

local function Register()
    if registered then return end
    registered = true
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(PREFIX) end
end

local function Locked()
    return C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() and true or false
end

M.Locked = Locked

local function Pump()
    local now = GetTime()
    tokens = math.min(BURST, tokens + (now - filled) * PER_SECOND)
    filled = now
    while #queue > 0 do
        local q = queue[1]
        if now - q.at > STALE then
            table.remove(queue, 1)
        else
            if tokens < 1 or Locked() then return end
            tokens = tokens - 1
            q.sent = (q.sent or 0) + 1
            local result = C_ChatInfo.SendAddonMessage(q.prefix or PREFIX, q.parts[q.sent], q.channel, q.target)
            local throttled = Enum and Enum.SendAddonMessageResult and Enum.SendAddonMessageResult.AddonMessageThrottle
            if throttled and result == throttled then
                q.sent, tokens = q.sent - 1, 0
                return
            end
            if q.sent == #q.parts then table.remove(queue, 1) end
        end
    end
    if ticker then ticker:Cancel(); ticker = nil end
end

local function Queue(q)
    local placed
    for i, old in ipairs(queue) do
        if not old.sent and old.prefix == q.prefix and old.topic == q.topic and old.channel == q.channel and old.target == q.target then
            queue[i], placed = q, true
            break
        end
    end
    if not placed then queue[#queue + 1] = q end
    ticker = ticker or C_Timer.NewTicker(0.5, Pump)
    Pump()
    return true
end

function M.Send(topic, text, channel, target)
    assert(topic:match("^%w+$") and #topic <= 12, "bad topic " .. tostring(topic))
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return false end
    text = tostring(text)
    local n = math.max(1, math.ceil(#text / CHUNK))
    if n > MAX_PARTS then return false end
    Register()
    nextID = nextID % 999 + 1
    local q = { topic = topic, channel = channel, target = target, at = GetTime(), parts = {} }
    for i = 1, n do
        q.parts[i] = ("1:%s:%d:%d:%d:%s"):format(topic, nextID, i, n, text:sub((i - 1) * CHUNK + 1, i * CHUNK))
    end
    return Queue(q)
end

local others = {}         -- [prefix] = { functions }: other addons' channels
function M.Hear(prefix, fn)
    if not others[prefix] then
        others[prefix] = {}
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(prefix) end
    end
    table.insert(others[prefix], fn)
end

function M.Raw(prefix, key, text, channel)
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) or #text > 255 then return false end
    return Queue({ prefix = prefix, topic = key, channel = channel, at = GetTime(), parts = { text } })
end

function M.On(topic, fn)
    Register()
    handlers[topic] = handlers[topic] or {}
    table.insert(handlers[topic], fn)
end

local function Deliver(topic, text, sender, channel)
    for _, fn in ipairs(handlers[topic] or {}) do CF.Try("message " .. topic, fn, text, sender, channel) end
end

CF.On("CHAT_MSG_ADDON", function(prefix, msg, channel, sender)
    prefix, msg, channel, sender = CF.Plain(prefix), CF.Plain(msg), CF.Plain(channel), CF.Plain(sender)
    if others[prefix or ""] and type(msg) == "string" and type(sender) == "string" then
        for _, fn in ipairs(others[prefix]) do CF.Try("message " .. prefix, fn, msg, sender, channel) end
        return
    end
    if prefix ~= PREFIX or type(msg) ~= "string" or type(sender) ~= "string" then return end
    local topic, id, part, parts, text = msg:match("^1:(%w+):(%d+):(%d+):(%d+):(.*)$")
    if not topic or not handlers[topic] then return end
    part, parts = tonumber(part), tonumber(parts)
    if parts < 1 or parts > MAX_PARTS or part < 1 or part > parts then return end
    if parts == 1 then Deliver(topic, text, sender, channel) return end

    local now = GetTime()
    for k, b in pairs(inbox) do if now - b.at > PART_WAIT then inbox[k] = nil end end
    local key = sender .. ":" .. topic .. ":" .. id
    local b = inbox[key]
    if not b or b.parts ~= parts then b = { parts = parts, got = 0 }; inbox[key] = b end
    b.at = now
    if not b[part] then b[part] = text; b.got = b.got + 1 end
    if b.got == parts then
        inbox[key] = nil
        Deliver(topic, table.concat(b, "", 1, parts), sender, channel)
    end
end)
