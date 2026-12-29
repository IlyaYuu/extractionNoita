TT = TT or { step = 1, wait = 0, god = true }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end
local function P() return EX.profile() end
local GONE = "NO_SUCH_SPELL"
local function gone() return { kind = "card", id = GONE, uses = -1, perm = false, frozen = false, sx = 0, sy = 0 } end
local count; function count( l, id ) local n = 0; for _, it in ipairs( l or {} ) do if it.id == id then n = n + 1 end; n = n + count( it.cards, id ) end; return n end
local function wands( l ) local n = 0; for _, it in ipairs( l or {} ) do if it.kind == "wand" then n = n + 1 end end; return n end
local function bag( p, id ) for _, e in ipairs( EX.carried( p ).cards ) do local it = EX.read_item( e ); if it.id == id then return { k = "bag", e = e, it = it } end end end
local function loot_wand( n, p ) local e = EntityLoad( "data/entities/items/wand_level_0" .. n .. ".xml", 300, 3370 ); if p then GamePickUpInventoryItem( p, e, false ) end; return e end

add( 120, function( p ) log( "START " .. SEG .. " " .. EX.state() ); P().report = nil; P().unlocked, P().conds = 1, { "" }; EX.COND_CHANCE, EX.EVENT_CHANCE, EX.KEYS.site_chance = 0, 0, 0; EX.set_gold( p, 5000 ) end )
if SEG == "L" then
	add( 30, function( p )
		local e = loot_wand( 3 ); local w = EX.read_item( e ); EntityKill( e ); w.cards = { EX.new_card( "BOMB" ), gone() }
		P().stash = { w }
		local ok, why = EX.move( p, { k = "stash", it = w }, { k = "wand" } )
		check( "wand from a disabled mod is not issued", not ok and why == "Item from a disabled mod", why )
		check( "it is intact in the stash", P().stash[1] == w and #w.cards == 2 and count( P().stash, GONE ) == 1, count( P().stash, GONE ) )
		check( "and the reward does not lose it", EX.give( p, w ) == false )
		local f = { kind = "potion", mats = { no_such_liquid = 500 }, barrel = 1000 }; P().stash[2] = f
		ok, why = EX.move( p, { k = "stash", it = f }, { k = "item" } ); check( "flask with foreign liquid is intact", not ok and P().stash[2] == f and f.mats.no_such_liquid == 500, why )
		P().stash = { EX.new_card( "LIGHT_BULLET" ), gone() }
		ok, why = EX.build_blueprint( p, EX.carried( p ).wands[1], { "LIGHT_BULLET", GONE } )
		local now = { EX.read_item( EX.carried( p ).wands[1] ) }; check( "blueprint assembled without the foreign spell", ok and count( now, "LIGHT_BULLET" ) == 1 and count( now, GONE ) == 0, why ); check( "foreign spell of the blueprint stayed in the stash", count( P().stash, GONE ) == 1, count( P().stash, GONE ) )
	end )
	add( 30, function( p )
		local c = EX.carried( p ); for _, l in ipairs( { c.wands, c.items, c.cards } ) do for _, e in ipairs( l ) do EX.remove_carried( p, e ) end end
		TT.w = loot_wand( 4, p ); EX.give( p, EX.new_card( "NUKE" ) )
		P().stash = {}; for i = 1, EX.stash_size() do P().stash[i] = EX.new_card( "BOMB" ) end
		loot_wand( 2 )
	end )
	add( 30, function( p )
		local it = EX.read_item( TT.w ); TT.loose = 0; for _, c in ipairs( it.cards ) do if not c.perm then TT.loose = TT.loose + 1 end end; TT.perm = #it.cards - TT.loose
		check( "wand insured", EX.insure( p, TT.w ) )
		check( "raid", EX.launch( p, 1 ) ); check( "item from floor with a full stash", #P().stash == EX.stash_size() + 1 and wands( P().stash ) == 1, #P().stash .. " out of " .. EX.stash_size() )
	end )
	add( 300, function( p )
		check( "raiding", EX.state() == "raid" )
		check( "into pocket", EX.move( p, bag( p, "NUKE" ), { k = "pocket" } ) )
		EX.on_death( p )
		local g = P().grave and P().grave.items
		check( "hidden in pocket and died at once: not duplicated", count( g, "NUKE" ) == 0 and P().pocket and P().pocket.id == "NUKE", count( g, "NUKE" ) )
		local s = P().stash[#P().stash]
		check( "insurance returned the wand without ordinary spells", wands( P().stash ) == 2 and s.kind == "wand" and #s.cards == TT.perm and not s.ins, wands( P().stash ) )
		check( "its spells in the grave", #( g or {} ) == TT.loose and wands( g ) == 0, #( g or {} ) .. " out of " .. TT.loose )
	end )
	add( 90, function( p )
		local bomb = P().stash[1]
		check( "occupied pocket swaps with stash", EX.move( p, { k = "stash", it = bomb }, { k = "pocket" } ) and P().pocket == bomb and count( P().stash, "NUKE" ) == 1 )
		for _, it in ipairs( P().stash ) do if it.id == "NUKE" then EX.move( p, { k = "stash", it = it }, { k = "pocket" } ); break end end
		check( "from pocket", EX.move( p, { k = "pocket", it = P().pocket }, { k = "bag" } ) )
		EX.on_death( p )
		check( "took from pocket and died at once: not lost", count( P().grave.items, "NUKE" ) == 1 and P().pocket == nil, count( P().grave.items, "NUKE" ) )
	end )
	add( 90, function( p ) P().perks = { { id = "EX_LUCK", left = 2 } }; TT.deaths, TT.stash = P().deaths, #P().stash; TT.god, TT.dead = false, 0; EntityInflictDamage( p, 1000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0 ) end )
else
	add( 30, function( p ) P().stash = {}; P().grave = { zone = 1, items = { gone(), EX.new_card( "BOMB" ) } }; check( "raid", EX.launch( p, 1 ) ) end )
	add( 300, function() for _, s in ipairs( EX.sites() ) do if s.t == "grave" then TT.pos = { s.x - 40, s.y - 14 } end end; check( "grave in zone", TT.pos ~= nil ) end )
	add( 200, function() local n = 0; for _, e in ipairs( EntityGetInRadiusWithTag( TT.pos[1], TT.pos[2], 250, "ex_seen" ) ) do local it = EX.read_item( e ); if it and it.id == "BOMB" then n = n + 1 end end
		check( "ordinary item lies at the grave", n == 1, n ); check( "item from a disabled mod went to the stash", count( P().stash, GONE ) == 1, count( P().stash, GONE ) ); check( "grave is empty", P().grave == nil ); log( "DONE" ) end )
end

function TT_tick()
	if TT.dead then
		TT.dead = TT.dead + 1
		if TT.dead == 60 then
			check( "death counted", P().deaths == TT.deaths + 1 and not P().in_raid and #P().perks == 0, P().deaths )
			check( "after death: grave and stash intact", count( P().grave and P().grave.items, "NUKE" ) == 1 and #P().stash == TT.stash, #P().stash ); log( "DONE" )
		end
		return
	end
	local p = EX.player(); if not p then return end
	if TT.god then local d = EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ); ComponentSetValue2( d, "hp", ComponentGetValue2( d, "max_hp" ) ) end
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( s[2], p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
