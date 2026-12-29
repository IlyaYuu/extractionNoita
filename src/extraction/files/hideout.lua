local H = EX.HIDE

local function data()
	local p = EX.profile()
	p.hide = p.hide or {}
	local h = p.hide
	h.lv, h.tank = h.lv or {}, h.tank or {}
	h.forge = h.forge or { ready = 0, prog = 0 }
	h.scribe = h.scribe or { ready = {} }
	h.mine = h.mine or { gold = 0, n = 0 }
	return h
end
EX.hide_data = data

function EX.hide_level( id )
	local h = EX.profile().hide
	return h and h.lv and h.lv[id] or 0
end

local function quest( key, d ) if EX.quest_event then EX.quest_event( key, 1, d ) end end

function EX.hide_cost( id )
	local l = EX.hide_level( id ) + 1
	local s = H.spells[l]
	if not s then return nil end
	return { gold = H.mods[id].price[l], n = s.n, lvl = s.lvl }
end

function EX.hide_spells( player, id )
	local c, r = EX.hide_cost( id ), {}
	if not c then return r end
	for _, s in ipairs( EX.spell_pool( player, true ) ) do
		local l = EX.spell_level( s.it.id )
		if l >= c.lvl then r[#r+1] = { s = s, v = EX.item_value( s.it ), l = l, k = #r } end
	end
	table.sort( r, function( a, b )
		if a.v ~= b.v then return a.v < b.v end
		if a.l ~= b.l then return a.l < b.l end
		return a.k < b.k
	end )
	local out = {}
	for i = 1, math.min( c.n, #r ) do out[i] = r[i].s end
	return out
end

function EX.hide_build( player, id )
	if not H.mods[id] then return false, "There is no such module" end
	local c = EX.hide_cost( id )
	if not c then return false, "This is the highest level" end
	if EX.get_gold( player ) < c.gold then return false, "Not enough gold" end
	local list = EX.hide_spells( player, id )
	if #list < c.n then return false, TF( "Spells of level {1}+ needed: {2}, you have {3}", c.lvl, c.n, #list ) end
	for _, s in ipairs( list ) do EX.pool_remove( player, s ) end
	EX.pay( player, c.gold )
	local h = data()
	h.lv[id] = ( h.lv[id] or 0 ) + 1
	quest( "build", { id = id, level = h.lv[id] } )
	EX.save()
	return true, TF( "{1}: level {2}", H.mods[id].name, h.lv[id] )
end

function EX.mat_name( m )
	local t = CellFactory_GetType( m )
	if not t or t < 0 then return m, false end
	if H.names[m] and ( EX.lang == "ru" or EX.lang ~= EX.game_lang() ) then return TR( H.names[m] ), true end
	local s = GameTextGetTranslatedOrNot( CellFactory_GetUIName( t ) or "" )
	return s ~= "" and s or m, true
end

function EX.mat_color( m )
	local c = H.colors[m]
	if c then return c end
	local a, b, d = 7, 13, 29
	for i = 1, #m do
		local v = string.byte( m, i )
		a, b, d = ( a * 31 + v ) % 251, ( b * 37 + v ) % 241, ( d * 41 + v ) % 239
	end
	return { 0.3 + 0.7 * a / 251, 0.3 + 0.7 * b / 241, 0.3 + 0.7 * d / 239 }
end

function EX.hide_tank_cap() return H.tank[EX.hide_level( "alchemy" )] or 0 end

local function kinds( tank )
	local n = 0
	for _ in pairs( tank ) do n = n + 1 end
	return n
end

function EX.hide_room( m )
	local tank = data().tank
	if not tank[m] and kinds( tank ) >= H.kinds then return 0 end
	return math.max( 0, EX.hide_tank_cap() - ( tank[m] or 0 ) )
end

local function pour_in( m, n )
	n = math.min( math.floor( n ), EX.hide_room( m ) )
	if n > 0 then
		local tank = data().tank
		tank[m] = ( tank[m] or 0 ) + n
		return n
	end
	return 0
end

local function sorted( t )
	local r = {}
	for k in pairs( t ) do r[#r+1] = k end
	table.sort( r )
	return r
end

local function drain_one( player, src )
	local it = src.it
	if src.e then
		if not EntityGetIsAlive( src.e ) or EntityGetRootEntity( src.e ) ~= player then return nil end
		it = EX.read_item( src.e )
	else
		local found = false
		for _, v in ipairs( EX.profile().stash ) do if v == it then found = true end end
		if not found then return nil end
	end
	if not it or it.kind ~= "potion" then return nil end
	local moved, rest, any = {}, {}, false
	for _, m in ipairs( sorted( it.mats ) ) do
		local n = it.mats[m]
		local k = pour_in( m, n )
		if k > 0 then moved[m], any = k, true end
		if n - k >= 1 then rest[m] = n - k end
	end
	if not any then return nil end
	if src.e then
		RemoveMaterialInventoryMaterial( src.e )
		for m, n in pairs( rest ) do AddMaterialInventoryMaterial( src.e, m, n ) end
	else it.mats = rest end
	return moved
end

local function has_liquid( it ) return it and it.kind == "potion" and next( it.mats ) ~= nil end

local function why_full( it )
	local tank = data().tank
	for m in pairs( it.mats ) do
		if not tank[m] and kinds( tank ) >= H.kinds then return TF( "The tank already holds {1} liquids, bottle something", H.kinds ) end
	end
	return "No room in the tank for this liquid"
end

local function moved_text( moved )
	local t = {}
	for _, m in ipairs( sorted( moved ) ) do t[#t+1] = EX.mat_name( m ) .. " " .. moved[m] end
	return TF( "In the tank: {1}", table.concat( t, ", " ) )
end

function EX.hide_drain( player, src )
	if EX.hide_level( "alchemy" ) < 1 then return false, "Build the laboratory first" end
	local it = src.it or src.e and EX.read_item( src.e )
	if not has_liquid( it ) then return false, "The flask is empty" end
	local moved = drain_one( player, src )
	if not moved then return false, why_full( it ) end
	EX.refresh( player )
	EX.save()
	return true, moved_text( moved )
end

function EX.hide_flasks( player )
	local r = {}
	for _, e in ipairs( EX.carried( player ).items ) do
		local it = EX.read_item( e )
		if has_liquid( it ) then r[#r+1] = { e = e, it = it, bag = true } end
	end
	for _, it in ipairs( EX.profile().stash ) do
		if has_liquid( it ) then r[#r+1] = { it = it } end
	end
	return r
end

function EX.hide_precious( it )
	for m in pairs( it.mats ) do if string.sub( m, 1, 13 ) == "magic_liquid_" then return true end end
	return false
end

function EX.hide_drain_all( player )
	if EX.hide_level( "alchemy" ) < 1 then return false, "Build the laboratory first" end
	local n = 0
	for _, f in ipairs( EX.hide_flasks( player ) ) do
		if not EX.hide_precious( f.it ) and drain_one( player, f.bag and { e = f.e } or { it = f.it } ) then n = n + 1 end
	end
	if n == 0 then return false, "Nothing to pour, or the tank is full" end
	EX.refresh( player )
	EX.save()
	return true, TF( "Flasks poured: {1}", n )
end

local function new_flask( m, n ) return { kind = "potion", mats = { [m] = n }, barrel = H.flask } end

local function take( tank, m, n )
	tank[m] = tank[m] - n
	if tank[m] <= 0 then tank[m] = nil end
end

local function stash_room() return #EX.profile().stash < EX.stash_size() end

function EX.hide_recipe( id )
	for _, r in ipairs( H.recipes ) do if r.id == id then return r end end
end

function EX.hide_brew_why( player, r )
	if EX.hide_level( "alchemy" ) < r.level then return TF( "Needs a level {1} laboratory", r.level ) end
	local tank = data().tank
	for _, m in ipairs( sorted( r.need ) ) do
		if ( tank[m] or 0 ) < r.need[m] then return TF( "Not enough liquid: {1} {2} of {3}", EX.mat_name( m ), ( tank[m] or 0 ), r.need[m] ) end
	end
	local _, known = EX.mat_name( r.out )
	if not known then return "This game has no such liquid" end
	if EX.get_gold( player ) < r.gold then return "Not enough gold" end
	if not stash_room() then return "The stash is full" end
	return false
end

function EX.hide_brew( player, id )
	local r = EX.hide_recipe( id )
	if not r then return false, "There is no such recipe" end
	local why = EX.hide_brew_why( player, r )
	if why then return false, why end
	EX.pay( player, r.gold )
	local tank = data().tank
	for m, n in pairs( r.need ) do take( tank, m, n ) end
	local p = EX.profile()
	p.stash[#p.stash+1] = new_flask( r.out, r.amount or H.flask )
	quest( "brew", { id = r.id } )
	EX.save()
	return true, TF( "{1}: flask is in the stash", r.name )
end

function EX.hide_bottle( player, m )
	if EX.hide_level( "alchemy" ) < 1 then return false, "Build the laboratory first" end
	local tank = data().tank
	if not tank[m] then return false, "This liquid is not in the tank" end
	local name, known = EX.mat_name( m )
	if not known then return false, "The mod with this liquid is off" end
	if not stash_room() then return false, "The stash is full" end
	local ok, err = EX.pay( player, H.bottle_price )
	if not ok then return false, err end
	local n = math.min( H.flask, tank[m] )
	take( tank, m, n )
	local p = EX.profile()
	p.stash[#p.stash+1] = new_flask( m, n )
	EX.save()
	return true, TF( "{1} {2}: flask is in the stash", name, n )
end

function EX.hide_raid( r )
	local out = {}
	if ( r.time or 0 ) < H.min_time then return out end
	local shifts = 1 + ( r.descents or 0 )
	local p, h = EX.profile(), data()
	SetRandomSeed( ( GameGetFrameNum() + ( p.raids or 0 ) * 7919 ) % 100003, ( p.raids or 0 ) + 211 )

	local l = EX.hide_level( "forge" )
	if l > 0 then
		local f, need, cap, made = h.forge, H.forge.shifts[l], H.forge.cap[l], 0
		f.prog = f.prog + shifts
		while f.prog >= need and f.ready < cap do f.prog, f.ready, made = f.prog - need, f.ready + 1, made + 1 end
		if f.ready >= cap then f.prog = 0 end
		if made > 0 then out[#out+1] = TF( "Forge: {1}", ( made == 1 and "a key is ready" or TF( "keys ready: {1}", made ) ) )
		elseif f.ready >= cap then out[#out+1] = "Forge: the shelf is full, take the keys" end
	end

	l = EX.hide_level( "scribe" )
	if l > 0 then
		local s, made = h.scribe, 0
		for _ = 1, shifts do
			if #s.ready >= H.scribe.cap[l] then break end
			local id = EX.spell_of_level( H.scribe.lvl[l] )
			if id then s.ready[#s.ready+1] = id; made = made + 1 end
		end
		if made > 0 then out[#out+1] = TF( "Scriptorium: {1}", ( made == 1 and "a spell is ready" or TF( "spells ready: {1}", made ) ) )
		elseif #s.ready >= H.scribe.cap[l] then out[#out+1] = "Scriptorium: take the spells" end
	end

	l = EX.hide_level( "mine" )
	if l > 0 then
		local m = h.mine
		local k = math.max( 0, math.min( shifts, H.mine.cap - m.n ) )
		if k > 0 then
			local g = math.floor( H.mine.gold[l] * EX.at( EX.ORDERS.zone_mul, r.zone or 1 ) * k )
			m.gold, m.n = m.gold + g, m.n + k
			out[#out+1] = TF( "Mine: +{1} gold waiting", g )
		else out[#out+1] = "Mine: the store is full, take the gold" end
	end

	l = EX.hide_level( "alchemy" )
	if l > 0 then
		local got, any = {}, false
		for _ = 1, shifts do
			local m = H.alchemy.list[Random( 1, #H.alchemy.list )]
			local k = pour_in( m, H.alchemy.add[l] )
			if k > 0 then got[m], any = ( got[m] or 0 ) + k, true end
		end
		if any then
			for _, m in ipairs( sorted( got ) ) do out[#out+1] = TF( "Laboratory: {1} +{2}", EX.mat_name( m ), got[m] ) end
		else out[#out+1] = "Laboratory: the tank is full" end
	end

	EX.save()
	return out
end

function EX.hide_waiting( id )
	local h = EX.profile().hide
	if not h then return false end
	if id == "forge" then return h.forge ~= nil and h.forge.ready > 0 end
	if id == "scribe" then return h.scribe ~= nil and #h.scribe.ready > 0 end
	if id == "mine" then return h.mine ~= nil and h.mine.gold > 0 end
	return false
end

function EX.hide_ready()
	return EX.hide_waiting( "forge" ) or EX.hide_waiting( "scribe" ) or EX.hide_waiting( "mine" )
end

function EX.hide_collect( player, id )
	if not EX.hide_waiting( id ) then return false, "Nothing is ready yet" end
	local p, h, note = EX.profile(), data(), nil
	if id == "forge" then
		p.keys = ( p.keys or 0 ) + h.forge.ready
		note = TF( "Keys received: {1}", h.forge.ready )
		h.forge.ready = 0
	elseif id == "mine" then
		p.gold = EX.get_gold( player ) + h.mine.gold
		EX.set_gold( player, p.gold )
		note = TF( "Gold received: {1}", h.mine.gold )
		h.mine.gold, h.mine.n = 0, 0
	else
		local list, n = h.scribe.ready, 0
		while #list > 0 and stash_room() do
			local sid = table.remove( list, 1 )
			p.stash[#p.stash+1] = EX.action( sid ) and EX.new_card( sid ) or { kind = "card", id = sid, uses = -1, perm = false, frozen = false, sx = 0, sy = 0 }
			n = n + 1
		end
		if n == 0 then return false, "The stash is full, make some room" end
		EX.sort_stash()
		note = #list > 0 and "The stash is full: the rest waits in the scriptorium" or TF( "Spells moved to the stash: {1}", n )
	end
	EX.save()
	return true, note
end

function EX.hide_reroll( player, zone )
	local p, z = EX.profile(), EX.ZONES[zone]
	if EX.hide_level( "lookout" ) < 1 then return false, "Build the scout post first" end
	if not z or z.arena or zone > ( p.unlocked or 1 ) then return false, "This zone can't be scouted" end
	if not p.conds then EX.refresh_board() end
	local ok, err = EX.pay( player, H.reroll_price )
	if not ok then return false, err end
	local old = p.conds[zone] or ""
	SetRandomSeed( GameGetFrameNum() % 100003, ( p.raids or 0 ) * 13 + zone )
	local new = old
	for _ = 1, 40 do
		new = Random( 1, 100 ) <= EX.COND_CHANCE and EX.COND_LIST[Random( 1, #EX.COND_LIST )] or ""
		if new ~= old then break end
	end
	if new == old then
		new = EX.COND_LIST[1]
		if new == old then new = EX.COND_LIST[2] end
	end
	p.conds[zone] = new
	EX.save()
	local c = EX.CONDS[new]
	return true, TR( z.name ) .. ": " .. TR( c and c.name or "no condition" )
end

local DIR = "mods/extraction/files/"
local function mark_of( e )
	for _, c in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do
		if ComponentGetValue2( c, "name" ) == "ex_hide_mod" then return c end
	end
end

local function hint( e, id, level, ready )
	EX.set_hint( e, level == 0 and TF( "[E] Build: {1}", H.mods[id].name ) or TF( ready and "[E] {1}: collect" or "[E] {1}", H.mods[id].name ) )
end

local function spawn( id, level, ready )
	local m = H.mods[id]
	local e = EntityLoad( DIR .. "entities/hide_module.xml", m.x, H.floor_y )
	EntityAddComponent2( e, "VariableStorageComponent", { name = "ex_hide_mod", value_string = id, value_int = level, value_bool = ready } )

	local sp = EntityGetFirstComponentIncludingDisabled( e, "SpriteComponent" )
	ComponentSetValue2( sp, "image_file", DIR .. "hm_" .. id .. "_" .. level .. ".png" )
	EntityRefreshSprite( e, sp )

	local dim = level == 0 and 0.35 or 1
	EntityAddComponent2( e, "LightComponent", {
		r = math.floor( m.color[1] * dim ), g = math.floor( m.color[2] * dim ), b = math.floor( m.color[3] * dim ),
		radius = level == 0 and 50 or 60 + level * 18, offset_y = -26, fade_out_time = 0.5,
	} )

	local ic = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" )
	ComponentSetValue2( ic, "name", "hide_" .. id )
	hint( e, id, level, ready )

	if ready then
		EntityAddComponent2( e, "SpriteComponent", { image_file = DIR .. "hide_ready.png", offset_x = 4, offset_y = 40 + level * 13, z_index = 1.1, emissive = true } )
		EntityAddComponent2( e, "SpriteOffsetAnimatorComponent", { sprite_id = 1, x_amount = 0, x_phase = 0, x_phase_offset = 0, x_speed = 0, y_amount = 2, y_speed = 3 } )
	end
	return e
end

function EX.hide_props()
	if not DoesWorldExistAt( -450, 3300, -70, 3395 ) then return end
	local have, shop, decor = {}, false, false
	for _, e in ipairs( EntityGetInRadiusWithTag( -256, 3370, 300, "ex_hide" ) ) do
		if EntityGetName( e ) == "ex_hide_workshop" then
			if shop then EntityKill( e ) end
			shop = true
		elseif EntityHasTag( e, "ex_hide_decor" ) then
			if decor then EntityKill( e ) end
			decor = true
		else
			local c = mark_of( e )
			local id = c and ComponentGetValue2( c, "value_string" )
			if id and H.mods[id] and not have[id] and ComponentGetValue2( c, "value_int" ) == EX.hide_level( id ) and ComponentGetValue2( c, "value_bool" ) == EX.hide_waiting( id ) then
				have[id] = true
				hint( e, id, EX.hide_level( id ), EX.hide_waiting( id ) )
			else EntityKill( e ) end
		end
	end
	for _, id in ipairs( H.order ) do
		if not have[id] then spawn( id, EX.hide_level( id ), EX.hide_waiting( id ) ) end
	end
	if not decor then EntityLoad( DIR .. "entities/hide_decor.xml", -256, H.floor_y ) end
	if not shop then EntityLoad( DIR .. "entities/hide_workshop.xml", -256, 3380 ) end
end
