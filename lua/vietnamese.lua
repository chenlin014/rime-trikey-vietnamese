local M = {}

M.tonal_letters = {
	["a"] = {"á", "à", "ả", "ã", "ạ"},
	["ă"] = {"ắ", "ằ", "ẳ", "ẵ", "ặ"},
	["â"] = {"ấ", "ầ", "ẩ", "ẫ", "ậ"},
	["e"] = {"é", "è", "ẻ", "ẽ", "ẹ"},
	["ê"] = {"ế", "ề", "ể", "ễ", "ệ"},
	["i"] = {"í", "ì", "ỉ", "ĩ", "ị"},
	["o"] = {"ó", "ò", "ỏ", "õ", "ọ"},
	["ô"] = {"ố", "ồ", "ổ", "ỗ", "ộ"},
	["ơ"] = {"ớ", "ờ", "ở", "ỡ", "ợ"},
	["u"] = {"ú", "ù", "ủ", "ũ", "ụ"},
	["ư"] = {"ứ", "ừ", "ử", "ữ", "ự"},
	["y"] = {"ý", "ỳ", "ỷ", "ỹ", "ỵ"}
}

M.diacritical_letters = "ăâêôơư"

M.lower2upper = {
	["a"] = "A",
	["b"] = "B",
	["c"] = "C",
	["d"] = "D",
	["e"] = "E",
	["f"] = "F",
	["g"] = "G",
	["h"] = "H",
	["i"] = "I",
	["j"] = "J",
	["k"] = "K",
	["l"] = "L",
	["m"] = "M",
	["n"] = "N",
	["o"] = "O",
	["p"] = "P",
	["q"] = "Q",
	["r"] = "R",
	["s"] = "S",
	["t"] = "T",
	["u"] = "U",
	["v"] = "V",
	["w"] = "W",
	["x"] = "X",
	["y"] = "Y",
	["z"] = "Z",
	["a"] = "A",
	["á"] = "Á",
	["à"] = "À",
	["ả"] = "Ả",
	["ã"] = "Ã",
	["ạ"] = "Ạ",
	["ă"] = "Ă",
	["ắ"] = "Ắ",
	["ằ"] = "Ằ",
	["ẳ"] = "Ẳ",
	["ẵ"] = "Ẵ",
	["ặ"] = "Ặ",
	["â"] = "Â",
	["ấ"] = "Ấ",
	["ầ"] = "Ầ",
	["ẩ"] = "Ẩ",
	["ẫ"] = "Ẫ",
	["ậ"] = "Ậ",
	["e"] = "E",
	["é"] = "É",
	["è"] = "È",
	["ẻ"] = "Ẻ",
	["ẽ"] = "Ẽ",
	["ẹ"] = "Ẹ",
	["ê"] = "Ê",
	["ế"] = "Ế",
	["ề"] = "Ề",
	["ể"] = "Ể",
	["ễ"] = "Ễ",
	["ệ"] = "Ệ",
	["i"] = "I",
	["í"] = "Í",
	["ì"] = "Ì",
	["ỉ"] = "Ỉ",
	["ĩ"] = "Ĩ",
	["ị"] = "Ị",
	["o"] = "O",
	["ó"] = "Ó",
	["ò"] = "Ò",
	["ỏ"] = "Ỏ",
	["õ"] = "Õ",
	["ọ"] = "Ọ",
	["ô"] = "Ô",
	["ố"] = "Ố",
	["ồ"] = "Ồ",
	["ổ"] = "Ổ",
	["ỗ"] = "Ỗ",
	["ộ"] = "Ộ",
	["ơ"] = "Ơ",
	["ớ"] = "Ớ",
	["ờ"] = "Ờ",
	["ở"] = "Ở",
	["ỡ"] = "Ỡ",
	["ợ"] = "Ợ",
	["u"] = "U",
	["ú"] = "Ú",
	["ù"] = "Ù",
	["ủ"] = "Ủ",
	["ũ"] = "Ũ",
	["ụ"] = "Ụ",
	["ư"] = "Ư",
	["ứ"] = "Ứ",
	["ừ"] = "Ừ",
	["ử"] = "Ử",
	["ữ"] = "Ữ",
	["ự"] = "Ự",
	["y"] = "Y",
	["ý"] = "Ý",
	["ỳ"] = "Ỳ",
	["ỷ"] = "Ỷ",
	["ỹ"] = "Ỹ",
	["ỵ"] = "Ỵ",
	["đ"] = "Đ"
}

function M.make_syllable(onset, rime, tone)
	if onset == "c" and (rime:find("^[iye]") or rime:find("^ê")) then
		onset = "k"
	end
	if onset:find("g$") and (rime:find("^[iye]") or rime:find("^ê")) then
		onset = onset:gsub("g", "gh")
	end
	if onset == "gi" and rime:find("^i") then
		onset = "g"
	end
	if onset == "qu" and rime:find("^u") then
		onset = "q"
	end
	if onset == "" and rime:find("^iê") then
		rime = rime:gsub("^i", "y")
	end

	if tone == 0 then return onset .. rime end
	if rime == "" then return onset end

	local nucleus = rime:gsub("[mngptch]", "")

	if utf8.len(nucleus) == 1 then
		return onset .. rime:gsub(nucleus, M.tonal_letters[nucleus][tone])
	end

	local last_dl = nil
	for _, code in utf8.codes(nucleus) do
		local char = utf8.char(code)
		if M.diacritical_letters:find(char) then
			last_dl = char
		end
	end
	if last_dl then
		return onset .. rime:gsub(last_dl, M.tonal_letters[last_dl][tone])
	end

	if nucleus == "oo" then
		return onset .. "o" .. rime:sub(2):gsub(
			"o", M.tonal_letters["o"][tone]
		)
	end

	if nucleus == rime then
		return onset .. rime:gsub(
			nucleus:sub(-2,-2),
			M.tonal_letters[nucleus:sub(-2,-2)][tone]
		)
	end

	return onset .. rime:gsub(
		nucleus:sub(-1, -1),
		M.tonal_letters[nucleus:sub(-1,-1)][tone]
	)
end

return M
