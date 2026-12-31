local E = unpack(ElvUI)

-- Lua versions of the retail C_EncodingUtil functions, needed for the !E2! format
local pcall, pairs, type = pcall, pairs, type
local error, floor, abs, frexp, ldexp, huge = error, floor, abs, frexp, ldexp, math.huge
local gsub, strbyte, strchar, strfind, strlen, strsub = gsub, strbyte, strchar, strfind, strlen, strsub
local tconcat = table.concat

do
	local characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
	local values = {}
	for i = 1, 64 do
		values[strsub(characters, i, i)] = i - 1
	end

	local function DecodeGroup(a, b, c, d)
		local value = values[a] * 262144 + values[b] * 4096 + (values[c] or 0) * 64 + (values[d] or 0)
		local x, y, z = floor(value / 65536), floor(value / 256) % 256, value % 256

		return (d ~= '' and strchar(x, y, z)) or (c ~= '' and strchar(x, y)) or strchar(x)
	end

	function E:DecodeBase64(text)
		text = gsub(gsub(text, '%s+', ''), '=+$', '')

		if text == '' or strfind(text, '[^%w+/]') or strlen(text) % 4 == 1 then return end

		return (gsub(text, '(.)(.)(.?)(.?)', DecodeGroup))
	end

	local function EncodeGroup(a, b, c)
		local value = strbyte(a) * 65536 + (strbyte(b) or 0) * 256 + (strbyte(c) or 0)
		local w, x = floor(value / 262144) + 1, floor(value / 4096) % 64 + 1
		local y, z = floor(value / 64) % 64 + 1, value % 64 + 1

		return strsub(characters, w, w)..strsub(characters, x, x)..(b ~= '' and strsub(characters, y, y) or '=')..(c ~= '' and strsub(characters, z, z) or '=')
	end

	function E:EncodeBase64(text)
		return (gsub(text, '(.)(.?)(.?)', EncodeGroup))
	end
end

do
	local BREAK = {}
	local data, pos, Read

	local function ReadBytes(length)
		local first = pos
		pos = pos + length

		if pos > strlen(data) + 1 then error('unexpected end') end

		return strsub(data, first, pos - 1)
	end

	local function ReadNumber(length)
		local number = 0
		for i = 1, length do
			number = number * 256 + strbyte(ReadBytes(1))
		end

		return number
	end

	-- sign, exponent and fraction sizes: half (5, 10), single (8, 23), double (11, 52)
	local function ReadFloat(length, exponentBits, fractionBits)
		local high = ReadNumber(length > 4 and 4 or length)
		local low = length > 4 and ReadNumber(4) or 0
		if length > 4 then fractionBits = fractionBits - 32 end

		local fractionSize, exponentSize = 2 ^ fractionBits, 2 ^ exponentBits
		local fraction = high % fractionSize
		local exponent = floor(high / fractionSize) % exponentSize
		local sign = high >= fractionSize * exponentSize and -1 or 1

		if length > 4 then
			fraction = fraction * 4294967296 + low
			fractionBits = fractionBits + 32
		end

		local bias = exponentSize / 2 - 1
		if exponent == exponentSize - 1 then
			return (fraction == 0 and sign * huge) or (huge - huge)
		elseif exponent == 0 then
			return sign * ldexp(fraction, 1 - bias - fractionBits)
		end

		return sign * ldexp(fraction + 2 ^ fractionBits, exponent - bias - fractionBits)
	end

	local function ReadString(length, major)
		if length then return ReadBytes(length) end

		local parts = {} -- unknown length, sent in chunks
		while true do
			local part = Read(major)
			if part == BREAK then
				return tconcat(parts)
			end

			parts[#parts + 1] = part
		end
	end

	local function ReadArray(length)
		local tbl, index = {}, 0
		while not length or index < length do
			local value = Read()
			if value == BREAK then
				if length then error('unexpected break') end
				break
			end

			index = index + 1
			tbl[index] = value
		end

		return tbl
	end

	local function ReadMap(length)
		local tbl, count = {}, 0
		while not length or count < length do
			local key = Read()
			if key == BREAK then
				if length then error('unexpected break') end
				break
			end

			local value = Read()
			if value == BREAK then error('unexpected break') end

			count = count + 1
			tbl[key] = value
		end

		return tbl
	end

	function Read(chunk)
		local byte = strbyte(ReadBytes(1))
		local major, info = floor(byte / 32), byte % 32

		if byte == 255 then
			return BREAK
		elseif chunk and (major ~= chunk or info == 31) then
			error('invalid chunk')
		elseif major == 7 then
			if info == 20 or info == 21 then
				return info == 21
			elseif info == 22 or info == 23 then
				return nil
			elseif info == 25 then
				return ReadFloat(2, 5, 10)
			elseif info == 26 then
				return ReadFloat(4, 8, 23)
			elseif info == 27 then
				return ReadFloat(8, 11, 52)
			end

			error('unknown value')
		end

		local length
		if info < 24 then
			length = info
		elseif info < 28 then
			length = ReadNumber(2 ^ (info - 24))
		elseif info ~= 31 or major < 2 or major == 6 then
			error('invalid length')
		end

		if major == 0 then
			return length
		elseif major == 1 then
			return -1 - length
		elseif major == 2 or major == 3 then
			return ReadString(length, major)
		elseif major == 4 then
			return ReadArray(length)
		elseif major == 5 then
			return ReadMap(length)
		end

		return Read() -- tags only describe the value after them
	end

	function E:DeserializeCBOR(text)
		data, pos = text, 1

		local success, value = pcall(Read)
		local finished = pos == strlen(text) + 1
		data = nil

		if success and finished and value ~= BREAK then
			return value
		end
	end
end

do
	local parts, Write

	local function GetBytes(number, length)
		local bytes = ''
		for _ = 1, length do
			bytes = strchar(number % 256)..bytes
			number = floor(number / 256)
		end

		return bytes
	end

	local function WriteHead(major, number)
		local info = (number < 24 and number) or (number < 256 and 24) or (number < 65536 and 25) or (number < 4294967296 and 26) or 27
		parts[#parts + 1] = strchar(major * 32 + info)

		if info > 23 then
			parts[#parts + 1] = GetBytes(number, 2 ^ (info - 24))
		end
	end

	local function WriteNumber(number)
		if number ~= number or abs(number) == huge then
			parts[#parts + 1] = '\246' -- null
		elseif number == floor(number) and abs(number) < 9007199254740992 then
			if number >= 0 then
				WriteHead(0, number)
			else
				WriteHead(1, -1 - number)
			end
		else -- double
			local fraction, exponent = frexp(abs(number))
			if exponent < -1021 then -- subnormal
				fraction, exponent = ldexp(fraction, exponent + 1074), 0
			else
				fraction, exponent = (fraction * 2 - 1) * 4503599627370496, exponent + 1022
			end

			local high = (number < 0 and 2147483648 or 0) + exponent * 1048576 + floor(fraction / 4294967296)
			parts[#parts + 1] = '\251'..GetBytes(high, 4)..GetBytes(fraction % 4294967296, 4)
		end
	end

	local function IsUTF8(text)
		text = gsub(text, '[\240-\244][\128-\191][\128-\191][\128-\191]', '')
		text = gsub(text, '[\224-\239][\128-\191][\128-\191]', '')
		text = gsub(text, '[\194-\223][\128-\191]', '')

		return not strfind(text, '[\128-\255]')
	end

	local function WriteTable(tbl)
		local count = 0
		for _ in pairs(tbl) do
			count = count + 1
		end

		local isArray = count > 0
		for i = 1, count do
			if tbl[i] == nil then
				isArray = false
				break
			end
		end

		WriteHead(isArray and 4 or 5, count)

		if isArray then
			for i = 1, count do
				Write(tbl[i])
			end
		else
			for key, value in pairs(tbl) do
				Write(key)
				Write(value)
			end
		end
	end

	function Write(value)
		local valueType = type(value)
		if valueType == 'table' then
			WriteTable(value)
		elseif valueType == 'number' then
			WriteNumber(value)
		elseif valueType == 'boolean' then
			parts[#parts + 1] = value and '\245' or '\244'
		elseif valueType == 'string' then
			WriteHead(IsUTF8(value) and 3 or 2, strlen(value))
			parts[#parts + 1] = value
		else
			parts[#parts + 1] = '\246' -- null
		end
	end

	function E:SerializeCBOR(value)
		parts = {}
		Write(value)

		local text = tconcat(parts)
		parts = nil

		return text
	end
end