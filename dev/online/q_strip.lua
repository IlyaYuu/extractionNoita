TT.god = true
setup( 1000 )
local function GID( e ) for _, v in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do if ComponentGetValue2( v, "name" ) == "ew_gid_lid" then return ComponentGetValue2( v, "value_string" ) end end end
local function scripts( e ) local r = {}; for _, c in ipairs( EntityGetComponentIncludingDisabled( e, "LuaComponent" ) or {} ) do local s = ComponentGetValue2( c, "script_death" ); if s ~= "" then r[#r+1] = { c = c, s = s:match( "[^/]*$" ) } end end; return r end
local function find() for _, e in ipairs( EntityGetInRadiusWithTag( TT.s.x, TT.s.y, 800, "enemy" ) or {} ) do if GID( e ) and GID( e ) == EX.G( "NET_GUARD" ) then return e end end end
local function diag( tag ) local e = find(); local r = e and ( ( EX.net_own( e ) and "mine" or "foreign" ) .. " mark " .. tostring( EntityHasTag( e, "ex_guard" ) ) .. " seen " .. tostring( EntityHasTag( e, "ex_seen" ) ) .. " scripts " ) or "no"; if e then for _, s in ipairs( scripts( e ) ) do r = r .. s.s .. " " end end
	log( tag .. ": guard " .. r .. "| NET_GUARD=" .. EX.G( "NET_GUARD" ) .. " net.guard=" .. tostring( EX.net.guard ) .. " VAULT=" .. EX.G( "VAULT" ) .. " marked ones " .. #EntityGetWithTag( "ex_guard" ) ) end
TT.gave = 0
on( "C", 30, function( p ) EX.launch( p, 1 ) end )
add( 60, function() if ROLE == "H" then EX.net_answer( true ) end end )
until_( "raiding", 900, function() return EX.state() == "raid" end )
add( 1, function() local old = EX.drop_strong; EX.drop_strong = function( l, x, y ) local v = site( "vault" ); if l == EX.zone().vault_lvl and EX.dist( x, y, v.x, v.y ) < 120 then TT.gave = TT.gave + 1 end; return old( l, x, y ) end end )
on( "H", 5, function() local s = site( "vault" ); TT.s = s; TT.pos = { s.x - 60, s.y - 14 } end )
add( 330, function() if ROLE == "H" then diag( "host at guard" ); say( "up", 1 ) end end )
sync( "guard" )
on( "C", 5, function() local s = site( "vault" ); TT.s = s; TT.pos = { s.x - 60, s.y - 14 } end )
add( 240, function() if ROLE == "C" then diag( "client came up" ); local e = find(); check( "guard visible to client as marked", e ~= nil and EntityHasTag( e, "ex_guard" ) ); if e then EntityRemoveTag( e, "ex_guard" ); diag( "mark removed" ) end end end )
sync( "strip" )
on( "H", 5, function() local v = TT.s; local far; for _, s in ipairs( EX.sites() ) do if not far or EX.dist( s.x, s.y, v.x, v.y ) > EX.dist( far.x, far.y, v.x, v.y ) then far = s end end; log( "leaving for " .. math.floor( EX.dist( far.x, far.y, v.x, v.y ) ) ); TT.pos = { far.x, far.y - 14 } end )
add( 420, function() if ROLE == "C" then diag( "after host left" ); local e = find(); check( "tracking at client", e ~= nil and EX.net_own( e ) ) end end )
on( "C", 1, function( p )
	local e = find(); if not e then return log( "FAIL no guard" ) end
	if not TT_LATE then EntityRemoveTag( e, "ex_guard" ); for _, s in ipairs( scripts( e ) ) do if s.s == "vault_death.lua" then EntityRemoveComponent( e, s.c ) end end end
	diag( "before the kill" ); local n = 0; for _, s in ipairs( scripts( e ) ) do if s.s == "enemy_death.lua" then n = n + 1 end end; check( "enemy_death.lua is on the guard", n >= 1, n )
	EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); EntityInflictDamage( e, 50000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p )
end )
add( 420, function() if ROLE == "C" then diag( "after the kill" ); check( "vault opened for client", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ) else check( "guard counted for host from afar", EX.G( "VAULT" ) ~= "", EX.G( "VAULT" ) ) end; shot( "kill" ) end )
on( "H", 5, function() TT.pos = { TT.s.x - 60, TT.s.y - 14 } end )
add( 360, function() check( "vault open for both", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ); check( "no guards left", #EntityGetWithTag( "ex_guard" ) == 0, #EntityGetWithTag( "ex_guard" ) ); say( "vc", TT.gave ) end )
sync( "vc" )
add( 5, function() check( "exactly one reward for two", TT.gave + tonumber( heard( "vc" ) or 9 ) == 1, TT.gave .. " and " .. tostring( heard( "vc" ) ) ) end )
finish()
