-- QA: страж пропал, не погибнув (EntityKill у владельца). Через несколько секунд ставится снова: должен быть помечен у обоих.
TT.god = true
setup( 1000 )
local function GID( e ) for _, v in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do if ComponentGetValue2( v, "name" ) == "ew_gid_lid" then return ComponentGetValue2( v, "value_string" ) end end end
local function diag( tag ) local r = {}; local p = EX.player(); local px, py = EntityGetTransform( p ); for _, e in ipairs( EntityGetInRadiusWithTag( TT.s.x, TT.s.y, 700, "enemy" ) ) do local d = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); local x, y = EntityGetTransform( e ); r[#r+1] = ( EntityGetName( e ) or "" ) .. "[" .. EntityGetFilename( e ):match( "[^/]*$" ) .. " gid " .. tostring( GID( e ) ) .. " " .. ( EX.net_own( e ) and "мой" or "чужой" ) .. ( d and string.format( " max %.0f", ComponentGetValue2( d, "max_hp" ) ) or "" ) .. ( EntityHasTag( e, "ex_guard" ) and " GUARD" or "" ) .. " d" .. math.floor( EX.dist( px, py, x, y ) ) .. "]" end
	log( tag .. " net.guard=" .. tostring( EX.net.guard ) .. " net.fresh=" .. tostring( EX.net.fresh ) .. " я " .. EX.net.me .. " раздача " .. EX.serialize( EX.net.own ) .. " враги: " .. table.concat( r, " " ) ) end
on( "C", 30, function( p ) EX.launch( p, 1 ) end )
add( 60, function() if ROLE == "H" then EX.net_answer( true ) end end )
until_( "в вылазке", 900, function() return EX.state() == "raid" end )
add( 5, function() local s = site( "vault" ); TT.s = s; TT.pos = { s.x + ( ROLE == "H" and 0 or -30 ), s.y - 14 } end )
add( 360, function() check( "страж помечен сначала", #EntityGetWithTag( "ex_guard" ) == 1, #EntityGetWithTag( "ex_guard" ) ); diag( "ДО" ) end )
sync( "del" )
add( 5, function() for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do if EX.net_own( e ) then log( "убираю стража без смерти" ); EntityKill( e ) end end end )
add( 900, function() local n = #EntityGetWithTag( "ex_guard" ); check( "страж вернулся и помечен", n == 1, n ); diag( "ПОСЛЕ" ); shot( "again" ) end )
sync( "kill" )
add( 10, function( p ) for _, e in ipairs( EntityGetInRadiusWithTag( TT.s.x, TT.s.y, 700, "enemy" ) ) do if EX.net_own( e ) and ( EntityHasTag( e, "ex_guard" ) ) then EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); EntityInflictDamage( e, 50000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p ); log( "бью" ) end end end )
add( 400, function() check( "хранилище открыто", EX.G( "VAULT" ) == "open", EX.G( "VAULT" ) ) end )
finish()
