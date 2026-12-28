-- Итоги вылазки: что вынесли или потеряли. Лежат в профиле, поэтому доживают и до новой игры после смерти.

-- сколько чего при себе: { id заклинания = штук }, вместе с теми, что в посохах; посохи отдельно
local function pack( player )
	local r, c = { cards = {}, wands = 0, items = 0 }, EX.carried( player )
	local function add( it ) r.cards[it.id] = ( r.cards[it.id] or 0 ) + 1 end
	for _, e in ipairs( c.cards ) do local it = EX.read_item( e ); if it then add( it ) end end
	for _, e in ipairs( c.wands ) do
		local it = EX.read_item( e )
		r.wands = r.wands + 1
		for _, k in ipairs( it and it.cards or {} ) do add( k ) end
	end
	r.items = #c.items
	return r
end

function EX.note_pack( player ) EX.S( "PACK", EX.serialize( pack( player ) ) ) end

local function base( ok )
	return { ok = ok, zone = EX.N( "ZONE", 1 ), depth = EX.depth(), cond = EX.G( "COND" ), time = EX.total_time(), kills = EX.N( "KILLS" ), descents = EX.descents() }
end

-- сначала сильные
local function sort_cards( l )
	table.sort( l, function( a, b )
		local la, lb = EX.spell_level( a.id ), EX.spell_level( b.id )
		if la ~= lb then return la > lb end
		return a.id < b.id
	end )
end

-- заклинание, выданное уже при эвакуации (награда за спуски)
function EX.report_add( r, id )
	if not EX.profile().seen[id] then r.fresh[id] = true end
	for _, c in ipairs( r.cards ) do
		if c.id == id then c.n = c.n + 1; return end
	end
	r.cards[#r.cards+1] = { id = id, n = 1 }
	sort_cards( r.cards )
end

-- до EX.collect: иначе не узнать, какие заклинания новые
function EX.report_win( player )
	local r, now = base( true ), pack( player )
	local was = EX.deserialize( EX.G( "PACK" ) ) or { cards = {}, wands = 0, items = 0 }
	r.cards, r.fresh = {}, {}
	for id, n in pairs( now.cards ) do
		local d = n - ( was.cards[id] or 0 )
		if d > 0 and EX.action( id ) then
			r.cards[#r.cards+1] = { id = id, n = d }
			if not EX.profile().seen[id] then r.fresh[id] = true end
		end
	end
	sort_cards( r.cards )
	r.wands = math.max( 0, now.wands - was.wands )
	r.found = EX.get_gold( player )
	r.keys = EX.N( "KEYS" )
	r.saved = EX.N( "ALLY" ) == 1
	return r
end

function EX.report_death( buried, back )
	local r = base( false )
	r.buried, r.back = buried, back
	EX.profile().report = r
end

function EX.clear_report()
	EX.profile().report = nil
	EX.save()
end
