local DIR, KEY = "mods/extraction/files/lang/", "extraction.language"

EX.LANGS = dofile( DIR .. "list.lua" )
local by_id, dict = {}, nil
for _, l in ipairs( EX.LANGS ) do by_id[l.id] = l end
EX.on_lang = {}

function EX.game_lang()
	local s = GameTextGetTranslatedOrNot( "$current_language" )
	for _, l in ipairs( EX.LANGS ) do if l.game == s then return l.id end end
	return "en"
end

function EX.lang_choice()
	local v = ModSettingGet( KEY )
	return by_id[v] and v or "auto"
end

function EX.lang_list()
	local r, game = {}, by_id[EX.game_lang()]
	for _, l in ipairs( EX.LANGS ) do
		if l == game or not l.cjk and ( not game.cjk or l.id == "en" ) then r[#r+1] = l end
	end
	return r
end

function TR( s )
	if not dict or type( s ) ~= "string" then return s end
	return dict[s] or s
end

function TF( s, ... )
	local a = { ... }
	return ( string.gsub( TR( s ), "{(%d)}", function( i )
		local v = a[tonumber( i )]
		if v == nil then return "" end
		return tostring( TR( v ) )
	end ) )
end

local function form( n )
	local a, b = n % 10, n % 100
	local few = a >= 2 and a <= 4 and ( b < 12 or b > 14 )
	if EX.lang == "ru" then return a == 1 and b ~= 11 and 1 or few and 2 or 3
	elseif EX.lang == "pl" then return n == 1 and 1 or few and 2 or 3
	elseif EX.lang == "fr" or EX.lang == "pt" then return n < 2 and 1 or 2 end
	return n == 1 and 1 or 2
end
function EX.plural( n, forms )
	local f = {}
	for s in string.gmatch( TR( forms ), "[^|]+" ) do f[#f+1] = s end
	local s = f[math.min( #f, form( n ) )]
	if string.find( s, "#", 1, true ) then return ( string.gsub( s, "#", tostring( n ) ) ) end
	return n .. " " .. s
end

function EX.use_lang()
	local v, game = EX.lang_choice(), EX.game_lang()
	if v ~= "auto" and ( by_id[v].cjk and v ~= game or by_id[game].cjk and v ~= "en" and v ~= game ) then v = "auto" end
	EX.lang = v == "auto" and game or v
	EX.lang_cjk = by_id[EX.lang].cjk or false
	dict = EX.lang ~= "en" and dofile( DIR .. EX.lang .. ".lua" ) or nil
	for _, f in ipairs( EX.on_lang ) do f() end
end

function EX.set_lang( v )
	ModSettingSet( KEY, v ); ModSettingSetNextValue( KEY, v, false )
	EX.use_lang()
end

local print_line, print_important = GamePrint, GamePrintImportant
GamePrint = function( s, ... ) return print_line( TR( s ), ... ) end
GamePrintImportant = function( a, b, ... ) return print_important( TR( a ), TR( b ), ... ) end

EX.use_lang()
