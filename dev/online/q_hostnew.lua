FIRST = TT_LATE and "vault" or "cache"
TT.god = true
local function count() local n = 0; for _ in pairs( EX.net.peers ) do n = n + 1 end; return n end
local function brief( p ) return EX.state() .. " world " .. EX.net.world .. " link " .. tostring( EX.net.on ) .. " " .. money( p ) end
local function keys( t ) local r = {}; for k, v in pairs( t ) do r[#r+1] = k .. "=" .. tostring( v ) end; return table.concat( r, " " ) end
local function bag( p ) local c = EX.carried( p ); return #c.wands .. "/" .. #c.items .. "/" .. #c.cards end
local function goto_( t, dx ) add( 5, function() local s = site( t ); TT.s = s; TT.pos = { s.x + ( dx or 0 ), s.y - 14 } end ) end
if ROLE ~= "R" then
	setup( 1000 )
	on( "H", 30, function( p ) EX.launch( p, 1 ) end )
	add( 60, function() if ROLE == "C" then EX.net_answer( true ) end end )
	until_( "raiding", 900, function() return EX.state() == "raid" end )
	add( 60, function( p ) EX.set_gold( p, 77 ) end )
	sync( "in" )
	FIRST = TT_LATE and "vault" or "cache"
	on( "C", 5, function( p ) local s = site( FIRST ); TT.c = s; TT.pos = { s.x, s.y - 14 } end )
	add( 330, function( p ) if ROLE == "C" and TT_LATE then for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do if EX.net_own( e ) then EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); EntityInflictDamage( e, 50000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p ) end end end end )
	on( "H", 1, function( p ) if TT_LATE then for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do if EX.net_own( e ) then EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); EntityInflictDamage( e, 50000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p ) end end end end )
	add( 400, function( p ) if ROLE == "C" then TT.n1 = cards( TT.c.x, TT.c.y ); log( "opened with host: cards " .. TT.n1 .. " distribution " .. keys( EX.net.own ) ); say( "n1", TT.n1 ); TT.bag = bag( p ) end end )
	sync( "opened" )
	if ROLE == "H" then add( 60, function() log( "QUIT" ) end ); add( 1e9, function() end ) end
	until_( "host is gone", 1500, function() return count() == 1 end )
	add( 60, function( p ) log( "without host: " .. brief( p ) .. " with me " .. bag( p ) ); shot( "nohost" ) end )
	goto_( TT_LATE and "cache" or "vault" )
	add( 300, function() TT.v = TT.s; log( "vault without host: cards " .. cards( TT.v.x, TT.v.y ) .. " guards " .. #EntityGetWithTag( "ex_guard" ) .. " waiting " .. keys( EX.net.wait ) ) end )
	until_( "host returned", 3000, function() return heard( "hostup" ) ~= nil end )
	add( 420, function( p ) log( "host in new game: " .. brief( p ) .. " with me " .. bag( p ) .. " guards " .. #EntityGetWithTag( "ex_guard" ) .. " waiting " .. keys( EX.net.wait ) .. " distribution " .. keys( EX.net.own ) )
		local g = #EntityGetWithTag( "ex_guard" ); if TT_LATE then local n = cards( TT.v.x, TT.v.y ); check( "cache opened without host, issued after return", n >= EX.LOOT.cache_spells, n ); check( "no new guard after an opened vault", g == 0, g ) else check( "guard issued after host returned, one", g == 1, g ) end; check( "client lost nothing", EX.state() == "raid" and EX.get_gold( p ) >= 77 and bag( p ) == TT.bag, EX.state() .. " " .. EX.get_gold( p ) .. " " .. TT.bag .. "->" .. bag( p ) ); TT.pos = nil; say( "seen", 1 ) end )
	until_( "host went through the points", 3000, function() return heard( "gone" ) ~= nil end )
	goto_( FIRST, -30 )
	add( 240, function( p ) local n = cards( TT.s.x, TT.s.y ); log( "AFTER: " .. brief( p ) .. " cards at cache " .. n .. " distribution " .. keys( EX.net.own ) ); check( "cache not issued a second time (to client)", n == TT.n1, TT.n1 .. " -> " .. n ); check( "client base gold intact", EX.profile().gold >= 1000 - EX.ZONES[1].fee, EX.profile().gold ); shot( "after" ) end )
else
	add( 200, function( p ) log( "AGAIN: " .. brief( p ) .. " distribution " .. keys( EX.net.own ) ); EX.clear_report(); EX.S( "PANEL", "" ); say( "hostup", 1 ) end )
	until_( "client saw", 3000, function() return heard( "seen" ) ~= nil end )
	add( 30, function( p ) local ok, e = EX.launch( p, 1 ); log( "inviting " .. tostring( ok ) .. " " .. tostring( e ) ) end )
	until_( "host in raid following", 900, function() return EX.state() == "raid" end )
	goto_( TT_LATE and "vault" or "cache", 30 )
	add( 300, function( p ) local n = cards( TT.s.x, TT.s.y ); log( brief( p ) .. " cards at cache " .. n .. " distribution " .. keys( EX.net.own ) ); check( "cache not issued a second time (to host)", n == tonumber( heard( "n1", "C" ) ), tostring( heard( "n1", "C" ) ) .. " -> " .. n ); shot( "rcache" ) end )
	goto_( TT_LATE and "cache" or "vault", 30 )
	add( 300, function() local n = #EntityGetWithTag( "ex_guard" ); check( "host has guards", n == ( TT_LATE and 0 or 1 ), n ); TT.pos = nil; say( "gone", 1 ) end )
end
TT.gave = 0
sync( "z0" )
add( 1, function() local old = EX.drop_strong; EX.drop_strong = function( l, x, y ) local v = site( "vault" ); if l == EX.zone().vault_lvl and EX.dist( x, y, v.x, v.y ) < 120 then TT.gave = TT.gave + 1 end; return old( l, x, y ) end end )
goto_( "vault", ROLE == "C" and -30 or 30 )
add( 600, function() local n = #EntityGetWithTag( "ex_guard" ); check( "before finishing off guards", n == ( TT_LATE and 0 or 1 ), n .. " VAULT=" .. EX.G( "VAULT" ) ) end )
sync( "z1" )
add( 10, function( p ) for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do if EX.net_own( e ) then log( "hitting guard" ); EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); EntityInflictDamage( e, 50000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p ) end end end )
add( 480, function() check( "vault open at the end", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ); check( "no guards left", #EntityGetWithTag( "ex_guard" ) == 0, #EntityGetWithTag( "ex_guard" ) ); say( "vcz", TT.gave ); log( "reward is here " .. TT.gave ); TT.pos = nil end )
sync( "z2" )
if not TT_LATE then add( 5, function() check( "one guard reward for two", TT.gave + tonumber( heard( "vcz" ) or 9 ) == 1, TT.gave .. " and " .. tostring( heard( "vcz" ) ) ) end ) end
finish()
