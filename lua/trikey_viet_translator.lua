local casing = require("common/casing")
local viet = require("vietnamese")
local config = require("trikey_viet_config")

local maps = {}
maps.key_position = {}
maps.key2onset = {}
maps.key2group = {}
maps.key2tone = {}
maps.rime_maps = config.rime_maps
for i, key in ipairs(config.keyboard) do
	maps.key_position[key] = i
	maps.key2onset[key] = config.onset_map[i]
	maps.key2group[key] = config.group_map[i]
	maps.key2tone[key]  = config.tone_map[i]
end

local lower2upper = viet.lower2upper

for l, u in pairs(casing.shift_up_map) do
	lower2upper[l] = u
end

upper2lower = {}
for l, u in pairs(lower2upper) do
	upper2lower[u] = l
end

local cap_type = {
	no_caps = 0,
	head_cap = 1,
	all_caps = 2
}

local make_syllable = viet.make_syllable

local function decode_syllable(code, maps)
	local keys = {}
	keys[1] = string.sub(code,1,1)
	keys[2] = string.sub(code,2,2)
	keys[3] = string.sub(code,3,3)

	local onset = maps.key2onset[keys[1]] or ""

	local rime_map = maps.rime_maps[maps.key2group[keys[3]] or ""] or {}

	local tone = maps.key2tone[keys[3]] or 0

	local rime = rime_map[maps.key_position[keys[2]]] or ""

	return make_syllable(onset, rime, tone)
end

local function capitalization_state(text)
	local head = text:sub(1,1)
	local head_state
	if head:match("[A-Z]") or upper2lower[head] then
		head_state = cap_type.head_cap
	else
		head_state = cap_type.no_caps
	end

	for i=2, #text do
		local char = text:sub(i,i)
		if (not char:match("[A-Z]")) and (not upper2lower[char]) then
			return head_state
		end
	end

	if head_state == cap_type.head_cap then
		return cap_type.all_caps
	else
		return cap_type.no_caps
	end
end

local function capitalize(text)
	local offset = utf8.offset(text, 2)
	local head = text:sub(1,offset-1)
	head = lower2upper[head] or head:upper()
	return head .. text:sub(offset)
end

local function divide_string(s, n)
	local slices = {}
	local len = #s
	for i = 1, len, n do
		table.insert(slices, s:sub(i, i+n-1))
	end
	return slices
end

local T={}

function T.init(env)
end

function T.fini(env)
end

function T.func(input, seg, env)
	local context = env.engine.context

	local codes = divide_string(input, 3)
	local text = ""

	for _, code in ipairs(codes) do
		local capitalization = capitalization_state(code)
		code = casing.to_lower(code, upper2lower)

		local success, syllable = pcall(decode_syllable, code, maps)
		if not success then break end

		if capitalization == cap_type.head_cap then
			syllable = capitalize(syllable)
		elseif capitalization == cap_type.all_caps then
			syllable = casing.to_upper(syllable, lower2upper)
		end

		text = text.." "..syllable
	end

	if text == "" then return end
	text = text:gsub("^ ", "")

	local cand = Candidate("vietnamese", seg.start, seg._end, text, " ")
	yield(cand)
end

return T
