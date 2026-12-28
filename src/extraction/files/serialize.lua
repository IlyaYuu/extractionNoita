-- Таблица <-> строка. Строки пишутся с длиной, поэтому экранирование не нужно.
local function ser( v, out )
	local t = type( v )
	if t == "number" then out[#out+1] = "n" .. string.format( "%.10g", v ) .. ";"
	elseif t == "string" then out[#out+1] = "s" .. #v .. ":" .. v
	elseif t == "boolean" then out[#out+1] = v and "t" or "f"
	elseif t == "table" then
		out[#out+1] = "{"
		for k, x in pairs( v ) do
			local tx = type( x )
			if tx == "number" or tx == "string" or tx == "boolean" or tx == "table" then
				ser( k, out ); ser( x, out )
			end
		end
		out[#out+1] = "}"
	else error( "serialize: " .. t ) end
end

local function de( s, p )
	local c = string.sub( s, p, p )
	if c == "n" then
		local e = assert( string.find( s, ";", p, true ), "bad number" )
		return assert( tonumber( string.sub( s, p + 1, e - 1 ) ), "bad number" ), e + 1
	elseif c == "s" then
		local e = assert( string.find( s, ":", p, true ), "bad string" )
		local n = assert( tonumber( string.sub( s, p + 1, e - 1 ) ), "bad string" )
		assert( e + n <= #s, "truncated string" )
		return string.sub( s, e + 1, e + n ), e + n + 1
	elseif c == "t" then return true, p + 1
	elseif c == "f" then return false, p + 1
	elseif c == "{" then
		local t = {}
		p = p + 1
		while string.sub( s, p, p ) ~= "}" do
			local k, v
			k, p = de( s, p )
			v, p = de( s, p )
			t[k] = v
		end
		return t, p + 1
	end
	error( "deserialize: unexpected '" .. c .. "' at " .. p )
end

function EX.serialize( v ) local out = {}; ser( v, out ); return table.concat( out ) end
function EX.deserialize( s )
	local ok, v = pcall( de, s, 1 )
	if ok then return v end
	return nil, v
end
