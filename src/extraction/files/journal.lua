-- Журнал: рекорды и коллекция найденных заклинаний

function EX.stat( k, n ) local s = EX.profile().stats; s[k] = ( s[k] or 0 ) + n end

local cache -- { сколько собрано, список id }: пересчитывается, когда могло измениться

-- при удачной эвакуации, loot - вынесенное золото
function EX.raid_stats( loot )
	local s, t = EX.profile().stats, EX.total_time()
	EX.stat( "kills", EX.N( "KILLS" ) )
	s.loot = math.max( s.loot or 0, loot )
	s.fastest = math.min( s.fastest or 1e9, t )
	s.depth = math.max( s.depth or 0, EX.depth() )
	s.descents = math.max( s.descents or 0, EX.descents() )
end

local function note( it )
	local seen = EX.profile().seen
	if it.kind == "card" then seen[it.id] = true
	elseif it.kind == "wand" then for _, c in ipairs( it.cards ) do seen[c.id] = true end end
end

-- заклинание засчитывается, когда оказалось на базе: в сундуке, кармане или при себе
function EX.collect( player )
	local p, c = EX.profile(), EX.carried( player )
	for _, it in ipairs( p.stash ) do note( it ) end
	if p.pocket then note( p.pocket ) end
	for _, list in ipairs( { c.wands, c.cards } ) do
		for _, e in ipairs( list ) do local it = EX.read_item( e ); if it then note( it ) end end
	end
	cache = nil
end

-- сколько собрано и сколько всего (считаем только открытые в этой игре и уже найденные)
function EX.collection()
	if cache then return cache[1], cache[2] end
	local seen, n, list = EX.profile().seen, 0, {}
	for _, id in ipairs( EX.all_spells() ) do
		if seen[id] or EX.unlocked( EX.action( id ) ) then
			list[#list+1] = id
			if seen[id] then n = n + 1 end
		end
	end
	cache = { n, list }
	return n, list
end

function EX.prize_text( z )
	if z.gold then return TF( "{1} золота", z.gold ) elseif z.keys then return EX.plural( z.keys, "ключ", "ключа", "ключей" ) end
	return TF( "заклинание уровня {1}", z.spell )
end

function EX.claim_prize( player )
	local p = EX.profile()
	local z = EX.COLLECTION[p.prizes + 1]
	if not z or EX.collection() < z.n then return false, "Собери больше заклинаний" end
	p.prizes = p.prizes + 1
	local text = EX.prize_text( z )
	if z.gold then
		p.gold = EX.get_gold( player ) + z.gold
		EX.set_gold( player, p.gold )
	elseif z.keys then p.keys = p.keys + z.keys
	else
		SetRandomSeed( GameGetFrameNum() % 100003, p.prizes )
		local id = EX.spell_of_level( z.spell )
		if id then local it = EX.new_card( id ); EX.grant( player, it ); text = EX.item_name( it ) end
	end
	EX.save()
	return true, TF( "Награда: {1}", text )
end
