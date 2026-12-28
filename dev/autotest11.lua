-- перки: M - сейв и моды игрока: каждый перк накладывается и снимается, сравниваем игрока до и после; Q - свойства новых перков в вылазке; V - окно перков и HUD
TT = TT or { step = 1, wait = 0 }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local SEG = h:read( "*l" ); h:close()
local steps = {}
local function add( w, f ) steps[#steps+1] = { w, f } end
local function P() return EX.profile() end
local function dm( e ) return EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ) end
local function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra and " | " .. tostring( extra ) or "" ) ) end
local function site( t ) for _, s in ipairs( EX.sites() ) do if s.t == t then return s end end end
local MULT = { "projectile", "explosion", "melee", "ice", "electricity", "radioactive", "slice", "physics_hit", "poison", "drill", "fire", "healing", "curse", "holy" }
local function snap( p )
	local r = {}
	for _, c in ipairs( EntityGetAllComponents( p ) ) do
		local t = ComponentGetTypeName( c )
		r["n " .. t] = ( r["n " .. t] or 0 ) + 1
		if t == "DamageModelComponent" then
			for _, m in ipairs( MULT ) do r["mult " .. m] = string.format( "%.4f", ComponentObjectGetValue2( c, "damage_multipliers", m ) or -1 ) end
			for _, m in ipairs( { "max_hp", "minimum_knockback_force", "blood_material", "fire_probability_of_ignition", "critical_damage_resistance", "air_needed", "wait_for_kill_flag_on_death" } ) do r["dm " .. m] = tostring( ComponentGetValue2( c, m ) ) end
		elseif t == "CharacterPlatformingComponent" or t == "KickComponent" or t == "WalletComponent" then
			for k, v in pairs( ComponentGetMembers( c ) or {} ) do if string.sub( k, 1, 1 ) ~= "m" or k == "max_force" then r[t .. "." .. k] = v end end
		elseif t == "VariableStorageComponent" then
			local n, a, b, s = ComponentGetValue2( c, "name" ), ComponentGetValue2( c, "value_int" ), ComponentGetValue2( c, "value_float" ), ComponentGetValue2( c, "value_string" )
			if ( a ~= 0 or b ~= 0 or ( s ~= "" and s ~= "0" ) ) and n:find( "gkbrkn" ) then r["var " .. n] = a .. "/" .. b .. "/" .. s end
		end
	end
	r["n VariableStorageComponent"] = nil
	r.children = #EntityGetAllChildren( p )
	return r
end
local function diff( a, b )
	local r = {}
	for k, v in pairs( a ) do if b[k] ~= v then r[#r+1] = k .. ":" .. tostring( v ) .. ">" .. tostring( b[k] ) end end
	for k, v in pairs( b ) do if a[k] == nil then r[#r+1] = k .. ":нет>" .. tostring( v ) end end
	return table.concat( r, "; " )
end
local function launch( z, perks, c )
	add( 30, function( p ) P().perks = {}; for _, id in ipairs( perks ) do table.insert( P().perks, { id = id, left = 3 } ) end; EX.sync_perks( p ); P().unlocked, P().conds = 6, { c or "", c or "" }; P().depth = 0; EX.set_gold( p, 9000 ); EX.EVENT_CHANCE, EX.KEYS.site_chance = 0, 100; log( "launch " .. tostring( EX.launch( p, z ) ) .. " " .. EX.G( "PERKS_ON" ) ) end )
	add( 220, function() end )
end
local function home() add( 5, function( p ) TT.pos = nil; if EX.state() == "raid" then EX.extract( p ) end end ); add( 200, function() EX.clear_report(); EX.S( "PANEL", "" ) end ) end

add( 100, function() log( "START " .. SEG ) end )
if SEG == "M" then
	add( 60, function( p )
		local n, mod, ids = 0, 0, {}
		for _, id in ipairs( EX.all_spells() ) do n = n + 1; if id:find( "GKBRKN" ) then mod = mod + 1 end end
		local seen, total = {}, 0
		for i = 1, 3000 do SetRandomSeed( i, 7 ); local id = EX.random_spell( 0, 6 ); if id then total = total + 1; if id:find( "GKBRKN" ) then seen[id] = ( seen[id] or 0 ) + 1 end end end
		local k, sum = 0, 0; for _, v in pairs( seen ) do k = k + 1; sum = sum + v end
		log( string.format( "ЗАКЛИНАНИЯ: всего %d, из Goki's Things %d; в 3000 находок их %d (%d разных)", n, mod, sum, k ) )
		local own, van, mods = 0, 0, {}
		for _, c in ipairs( EX.PERKS.list ) do local d = EX.perk_data( c.id ); if d then if c.own then own = own + 1 elseif d.ui_icon:sub( 1, 5 ) == "mods/" then mods[#mods+1] = c.id .. "=" .. c.price else van = van + 1 end end end
		log( "ПЕРКИ: своих " .. own .. ", обычных " .. van .. ", из модов " .. #mods .. ": " .. table.concat( mods, " " ) )
		local other = {}; for _, d in ipairs( perk_list ) do if d.ui_icon and d.ui_icon:sub( 1, 5 ) == "mods/" then local ok; for _, c in ipairs( EX.PERKS.list ) do if c.id == d.id then ok = true end end; if not ok then other[#other+1] = d.id end end end
		log( "не взяты: " .. table.concat( other, " " ) )
		log( "ПРАВКА ПОСОХОВ: эффектов " .. GameGetGameEffectCount( p, "EDIT_WANDS_EVERYWHERE" ) )
		P().perks = {}; EX.sync_perks( p ); TT.list = {}
		for _, c in ipairs( EX.PERKS.list ) do if EX.perk_data( c.id ) and not GameHasFlagRun( get_perk_picked_flag_name( c.id ) ) then TT.list[#TT.list+1] = c.id end end
	end )
	add( 10, function() TT.cycle = true end )
	add( 5, function() if TT.cycle then TT.step = TT.step - 1 end end )
elseif SEG == "Q" then
	launch( 1, {} )
	add( 5, function() check( "без перков", EX.raid_cfg().extract_time == 25 and EX.raid_cfg().danger_after == 300 ); local s = site( "vault" ); TT.pos = { s.x - 330, s.y - 14 } end )
	add( 150, function() local g = EntityGetWithTag( "ex_guard" )[1]; TT.g = g and ComponentGetValue2( dm( g ), "max_hp" ); log( "страж " .. tostring( TT.g ) ) end )
	home()
	launch( 1, { "EX_QUICK", "EX_QUIET", "EX_GUARD", "EX_PICK" } )
	add( 5, function() check( "быстрый портал и тихий шаг", EX.raid_cfg().extract_time == 12 and EX.raid_cfg().danger_after == 450 and EX.raid_cfg().hunter_after == 900 ); local s = site( "vault" ); TT.pos = { s.x - 330, s.y - 14 } end )
	add( 150, function() local g = EntityGetWithTag( "ex_guard" )[1]; local v = g and ComponentGetValue2( dm( g ), "max_hp" ) or 0; check( "слабое место", math.abs( v - TT.g * 0.65 ) < 0.01, v ); local s = site( "locked" ); TT.pos = { s.x - 40, s.y - 14 } end )
	add( 200, function( p ) P().keys = 0; local x, y = EntityGetTransform( p ); for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 300, "ex_raid_prop" ) ) do local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" ); if c and ComponentGetValue2( c, "name" ) == "locked" then EX.S( "USE", "locked:" .. e ) end end end )
	add( 20, function() check( "отмычка", EX.G( "LOCKED" ) == "open" and EX.N( "PICKED" ) == 1 ); local s = site( "exit" ); TT.pos = { s.x - 10, s.y - 14 } end )
	add( 960, function() check( "эвакуация за 12 с", EX.state() ~= "raid", EX.state() ); TT.pos = nil end )
	add( 200, function() EX.clear_report(); EX.S( "PANEL", "" ) end )
elseif SEG == "Z" then
	launch( 1, { "EX_REGEN", "EX_ESCAPE", "EX_LUCK" } )
	add( 5, function( p ) TT.god = false; EX.set_gold( p, 500 ); EX.give( p, EX.new_card( "BOMB" ) ); TT.pos = { EntityGetTransform( p ) }; ComponentSetValue2( dm( p ), "hp", ComponentGetValue2( dm( p ), "max_hp" ) * 0.5 ); TT.h0 = ComponentGetValue2( dm( p ), "hp" ); TT.gold = P().gold end )
	add( 660, function( p ) local d = ( ComponentGetValue2( dm( p ), "hp" ) - TT.h0 ) * 25; log( "живучесть: +" .. d .. " HP за 11 с (враги могли ударить)" ); ComponentSetValue2( dm( p ), "hp", ComponentGetValue2( dm( p ), "max_hp" ) * 0.15 ) end )
	add( 10, function( p ) check( "аварийный выход", EX.state() == "travel" and not EX.has_perk( "EX_ESCAPE" ) and P().gold == TT.gold, EX.state() .. " " .. P().gold ); TT.pos = nil end )
	add( 200, function( p ) check( "дома с вещами", EX.state() == "base" and P().report and P().report.escaped and #EX.carried( p ).cards == 1, EX.G( "PERKS_ON" ) ); TT.god = nil end )
	add( 60, function( p ) local c = GetGameEffectLoadTo( p, "EDIT_WANDS_EVERYWHERE", true ); ComponentSetValue2( c, "frames", -1 ) end )
	add( 60, function( p ) check( "чужая правка посохов снята", GameGetGameEffectCount( p, "EDIT_WANDS_EVERYWHERE" ) == 0 ) end )
elseif SEG == "V" then
	add( 5, function( p ) EX.set_gold( p, 1200 ); P().perks = { { id = "EX_COMPASS", left = 2 }, { id = "EXTRA_HP", left = 1 } }; EX.S( "PANEL", "perks" ) end ); add( 40, function() log( "SHOT perks" ) end ); add( 90, function() EX.S( "PANEL", "" ) end )
	launch( 1, {} ); add( 5, function() log( "SHOT nocompass" ) end ); add( 100, function() EX.S( "TIME", 320 ) end ); add( 60, function() log( "SHOT alarm" ) end ); add( 140, function() end )
	home(); launch( 2, { "EX_COMPASS" } ); add( 5, function() log( "SHOT compass" ) end ); add( 100, function() end )
end
add( 30, function() log( "DONE" ) end )
local idx, ph, base, on = 1, 0, nil, nil
local function cycle( p )
	local id = TT.list[idx]
	if not id then TT.cycle = false; return end
	ph = ph + 1
	if ph == 1 then base = snap( p ); P().perks = { { id = id, left = 3 } }; local ok, e = pcall( EX.sync_perks, p ); if not ok then log( "FAIL ошибка наложения " .. id .. ": " .. tostring( e ) ) end
	elseif ph == 6 then on = snap( p ); TT.did = diff( base, on ); P().perks = {}; local ok, e = pcall( EX.sync_perks, p ); if not ok then log( "FAIL ошибка снятия " .. id .. ": " .. tostring( e ) ) end
	elseif ph == 14 then
		local d = diff( base, snap( p ) )
		log( ( d == "" and "PASS " or "FAIL " ) .. id .. ( d ~= "" and " остаток: " .. d:sub( 1, 200 ) or "" ) )
		idx, ph = idx + 1, 0
	end
end
function TT_tick()
	local p = EX.player(); if not p then return end
	if TT.god ~= false and not TT.cycle then ComponentSetValue2( dm( p ), "hp", ComponentGetValue2( dm( p ), "max_hp" ) ) end
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	if TT.cycle then cycle( p ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]
	if s and TT.wait >= s[1] then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( s[2], p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
