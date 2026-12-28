-- Язык режима. Исходные надписи в коде русские, они же служат ключами словарей files/lang/<язык>.lua.
-- TR( s ) переводит готовую надпись; TF( "Глубина {1}", n ) подставляет значения. Через TR проходит и весь текст, который рисует
-- ui_kit.lua, и сообщения GamePrint, поэтому обёртка нужна только там, где надпись склеивается с чем-то ещё.
local DIR, KEY = "mods/extraction/files/lang/", "extraction.language"

-- game - как язык называет себя в самой игре
EX.LANGS = {
	{ id = "en", name = "English", game = "English" },
	{ id = "ru", name = "Русский", game = "русский" },
	{ id = "de", name = "Deutsch", game = "Deutsch" },
	{ id = "fr", name = "Français", game = "Français" },
	{ id = "es", name = "Español", game = "Español" },
	{ id = "it", name = "Italiano", game = "Italiano" },
	{ id = "pt", name = "Português", game = "Português (Brasil)" },
	{ id = "pl", name = "Polski", game = "Polska" },
	{ id = "zh", name = "简体中文", game = "简体中文", cjk = true },
	{ id = "ja", name = "日本語", game = "日本語", cjk = true },
	{ id = "ko", name = "한국어", game = "한국어", cjk = true },
}
local by_id, dict, spare = {}, nil, nil
for _, l in ipairs( EX.LANGS ) do by_id[l.id] = l end
EX.on_lang = {} -- что пересчитать при смене языка

function EX.game_lang()
	local s = GameTextGetTranslatedOrNot( "$current_language" )
	for _, l in ipairs( EX.LANGS ) do if l.game == s then return l.id end end
	return "en"
end

-- "auto" или язык, выбранный на базе
function EX.lang_choice()
	local v = ModSettingGet( KEY )
	return by_id[v] and v or "auto"
end

-- Иероглифы есть только в шрифте той игры, что запущена на этом языке, поэтому лишнее не предлагаем
function EX.lang_list()
	local r, game = {}, by_id[EX.game_lang()]
	for _, l in ipairs( EX.LANGS ) do
		if l == game or not l.cjk and ( not game.cjk or l.id == "en" ) then r[#r+1] = l end
	end
	return r
end

function TR( s )
	if not dict or type( s ) ~= "string" then return s end
	return dict[s] or spare and spare[s] or s
end

function TF( s, ... )
	local a = { ... }
	return ( string.gsub( TR( s ), "{(%d)}", function( i )
		local v = a[tonumber( i )]
		if v == nil then return "" end
		return tostring( TR( v ) )
	end ) )
end

-- число со словом: 1 ключ, 2 ключа, 5 ключей. В словаре формы записаны через |, знак # - место числа, если оно не впереди
local function form( n )
	local a, b = n % 10, n % 100
	local few = a >= 2 and a <= 4 and ( b < 12 or b > 14 )
	if EX.lang == "ru" then return a == 1 and b ~= 11 and 1 or few and 2 or 3
	elseif EX.lang == "pl" then return n == 1 and 1 or few and 2 or 3
	elseif EX.lang == "fr" or EX.lang == "pt" then return n < 2 and 1 or 2 end
	return n == 1 and 1 or 2
end
function EX.plural( n, one, few, many )
	local f = {}
	for s in string.gmatch( TR( one .. "|" .. few .. "|" .. many ), "[^|]+" ) do f[#f+1] = s end
	local s = f[math.min( #f, form( n ) )]
	if string.find( s, "#", 1, true ) then return ( string.gsub( s, "#", tostring( n ) ) ) end
	return n .. " " .. s
end

function EX.use_lang()
	local v, game = EX.lang_choice(), EX.game_lang()
	if v ~= "auto" and ( by_id[v].cjk and v ~= game or by_id[game].cjk and v ~= "en" and v ~= game ) then v = "auto" end
	EX.lang = v == "auto" and game or v
	EX.lang_cjk = by_id[EX.lang].cjk or false
	dict, spare = nil, nil
	if EX.lang ~= "ru" then
		dict = dofile( DIR .. EX.lang .. ".lua" ) or {}
		if EX.lang ~= "en" then spare = dofile( DIR .. "en.lua" ) end
	end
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
