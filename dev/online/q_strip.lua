-- QA: у клиента снята метка стража (net.guard и EX_NET_GUARD не трогаем), ведение переходит к нему, он убивает стража.
-- Строгий вариант (по умолчанию): после перехода снова снимаются метка И vault_death.lua - открыть хранилище может только guard_fell.
-- LATE=true: снимается только метка и только до перехода.
TT.god = true
setup( 1000 )
local function GID( e ) for _, v in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do if ComponentGetValue2( v, "name" ) == "ew_gid_lid" then return ComponentGetValue2( v, "value_string" ) end end end
local function scripts( e ) local r = {}; for _, c in ipairs( EntityGetComponentIncludingDisabled( e, "LuaComponent" ) or {} ) do local s = ComponentGetValue2( c, "script_death" ); if s ~= "" then r[#r+1] = { c = c, s = s:match( "[^/]*$" ) } end end; return r end
local function find() for _, e in ipairs( EntityGetInRadiusWithTag( TT.s.x, TT.s.y, 800, "enemy" ) or {} ) do if GID( e ) and GID( e ) == EX.G( "NET_GUARD" ) then return e end end end
local function diag( tag ) local e = find(); local r = e and ( ( EX.net_own( e ) and "мой" or "чужой" ) .. " метка " .. tostring( EntityHasTag( e, "ex_guard" ) ) .. " seen " .. tostring( EntityHasTag( e, "ex_seen" ) ) .. " скрипты " ) or "нет"; if e then for _, s in ipairs( scripts( e ) ) do r = r .. s.s .. " " end end
	log( tag .. ": страж " .. r .. "| NET_GUARD=" .. EX.G( "NET_GUARD" ) .. " net.guard=" .. tostring( EX.net.guard ) .. " VAULT=" .. EX.G( "VAULT" ) .. " помеченных " .. #EntityGetWithTag( "ex_guard" ) ) end
TT.gave = 0
on( "C", 30, function( p ) EX.launch( p, 1 ) end )
add( 60, function() if ROLE == "H" then EX.net_answer( true ) end end )
until_( "в вылазке", 900, function() return EX.state() == "raid" end )
add( 1, function() local old = EX.drop_strong; EX.drop_strong = function( l, x, y ) local v = site( "vault" ); if l == EX.zone().vault_lvl and EX.dist( x, y, v.x, v.y ) < 120 then TT.gave = TT.gave + 1 end; return old( l, x, y ) end end )
on( "H", 5, function() local s = site( "vault" ); TT.s = s; TT.pos = { s.x - 60, s.y - 14 } end )
add( 330, function() if ROLE == "H" then diag( "хост у стража" ); say( "up", 1 ) end end )
sync( "guard" )
on( "C", 5, function() local s = site( "vault" ); TT.s = s; TT.pos = { s.x - 60, s.y - 14 } end )
add( 240, function() if ROLE == "C" then diag( "клиент подошёл" ); local e = find(); check( "страж виден клиенту помеченным", e ~= nil and EntityHasTag( e, "ex_guard" ) ); if e then EntityRemoveTag( e, "ex_guard" ); diag( "метку сняли" ) end end end )
sync( "strip" )
on( "H", 5, function() local v = TT.s; local far; for _, s in ipairs( EX.sites() ) do if not far or EX.dist( s.x, s.y, v.x, v.y ) > EX.dist( far.x, far.y, v.x, v.y ) then far = s end end; log( "ухожу на " .. math.floor( EX.dist( far.x, far.y, v.x, v.y ) ) ); TT.pos = { far.x, far.y - 14 } end )
add( 420, function() if ROLE == "C" then diag( "после ухода хоста" ); local e = find(); check( "ведение у клиента", e ~= nil and EX.net_own( e ) ) end end )
on( "C", 1, function( p )
	local e = find(); if not e then return log( "FAIL стража нет" ) end
	if not TT_LATE then EntityRemoveTag( e, "ex_guard" ); for _, s in ipairs( scripts( e ) ) do if s.s == "vault_death.lua" then EntityRemoveComponent( e, s.c ) end end end
	diag( "перед убийством" ); local n = 0; for _, s in ipairs( scripts( e ) ) do if s.s == "enemy_death.lua" then n = n + 1 end end; check( "enemy_death.lua на страже есть", n >= 1, n )
	EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); EntityInflictDamage( e, 50000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p )
end )
add( 420, function() if ROLE == "C" then diag( "после убийства" ); check( "хранилище открылось у клиента", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ) else check( "хосту издалека засчитан страж", EX.G( "VAULT" ) ~= "", EX.G( "VAULT" ) ) end; shot( "kill" ) end )
on( "H", 5, function() TT.pos = { TT.s.x - 60, TT.s.y - 14 } end )
add( 360, function() check( "хранилище открыто у обоих", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ); check( "стражей не осталось", #EntityGetWithTag( "ex_guard" ) == 0, #EntityGetWithTag( "ex_guard" ) ); say( "vc", TT.gave ) end )
sync( "vc" )
add( 5, function() check( "награда ровно одна на двоих", TT.gave + tonumber( heard( "vc" ) or 9 ) == 1, TT.gave .. " и " .. tostring( heard( "vc" ) ) ) end )
finish()
