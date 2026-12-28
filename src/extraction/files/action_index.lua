-- Общий справочник заклинаний: нужен и основному скрипту, и скриптам врагов
dofile_once( "data/scripts/gun/gun_enums.lua" )
dofile_once( "data/scripts/gun/gun_actions.lua" )

local by_id, by_level, level, normal = {}, {}, {}, {}

-- уровень 1..10: средний уровень, на котором игра выдаёт заклинание, с учётом вероятностей
local function calc( a )
	local ls, ps, s, w = {}, {}, 0, 0
	for v in string.gmatch( tostring( a.spawn_level or "" ), "[^,%s]+" ) do ls[#ls+1] = tonumber( v ) or 0 end
	for v in string.gmatch( tostring( a.spawn_probability or "" ), "[^,%s]+" ) do ps[#ps+1] = tonumber( v ) or 0 end
	for i, l in ipairs( ls ) do local p = ps[i] or 0; s, w = s + l * p, w + p end
	if w <= 0 then return nil end -- в обычной игре не встречается
	return math.max( 1, math.min( 10, math.floor( s / w + 0.5 ) ) )
end

for _, a in ipairs( actions or {} ) do
	by_id[a.id] = a
	local l = calc( a )
	if l then
		level[a.id] = l
		normal[#normal+1] = a.id
		by_level[l] = by_level[l] or {}
		table.insert( by_level[l], a )
	end
end

table.sort( normal, function( a, b ) if level[a] ~= level[b] then return level[a] < level[b] end return a < b end )

-- все заклинания, встречающиеся в обычной игре, по возрастанию уровня
function EX.all_spells() return normal end
function EX.action( id ) return by_id[id] end
function EX.spell_level( id ) return level[id] or 3 end

function EX.unlocked( a )
	return not a.spawn_requires_flag or a.spawn_requires_flag == "" or HasFlagPersistent( a.spawn_requires_flag )
end

-- случайное открытое заклинание этого уровня; если таких нет - ближайшего ниже
function EX.spell_of_level( l )
	for i = math.min( 10, l ), 1, -1 do
		local ok = {}
		for _, a in ipairs( by_level[i] or {} ) do if EX.unlocked( a ) then ok[#ok+1] = a.id end end
		if #ok > 0 then return ok[Random( 1, #ok )], i end
	end
end

function EX.new_card( id )
	return { kind = "card", id = id, uses = EX.action( id ).max_uses or -1, perm = false, frozen = false, sx = 0, sy = 0 }
end
