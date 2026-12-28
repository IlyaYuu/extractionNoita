-- Арена вдвоём: один босс, победа и награда
TT.god = true
local function cards( x, y, r ) local n = 0; for _, e in ipairs( EntityGetInRadiusWithTag( x, y, r or 160, "card_action" ) or {} ) do if EntityGetRootEntity( e ) == e then n = n + 1 end end; return n end
local function bosses() return EntityGetWithTag( "ex_guard" ) or {} end
add( 400, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 5000 ); EX.profile().unlocked = #EX.ZONES; EX.profile().depth = 0; EX.profile().depth_max = 0 end )
sync( "loaded", 3600 )
on( "C", 90, function( p ) for i, z in ipairs( EX.ZONES ) do if z.arena then TT.arena = i end; EX.profile().conds[i] = "" end; local ok, e = EX.launch( p, TT.arena ); log( "к боссу " .. tostring( ok ) .. " " .. tostring( e ) ) end )
add( 60, function() if ROLE == "H" then EX.net_answer( true ) end end )
add( 420, function() local a = EX.zone().arena; check( "на арене", EX.state() == "raid" and a ~= nil, EX.state() ); TT.a = a; TT.pos = { a.x + 260 + ( ROLE == "H" and 40 or 0 ), a.y + 346 } end )
add( 300, function() local b = bosses()[1]; local d = b and EntityGetFirstComponentIncludingDisabled( b, "DamageModelComponent" ); check( "босс один", #bosses() == 1, #bosses() ); say( "hp", d and math.floor( ComponentGetValue2( d, "max_hp" ) ) ); log( "босс мой: " .. tostring( b and EX.net_own( b ) ) .. " " .. ( b and pos( b ) or "" ) ); say( "bpos", b and pos( b ) ); shot( "boss" ) end )
sync( "boss" )
add( 5, function() local b = bosses()[1]; local d = b and EntityGetFirstComponentIncludingDisabled( b, "DamageModelComponent" ); check( "здоровье босса одно", d and math.abs( ( tonumber( heard( "hp" ) ) or 0 ) - ComponentGetValue2( d, "max_hp" ) ) < 2, tostring( heard( "hp" ) ) .. " и " .. tostring( d and ComponentGetValue2( d, "max_hp" ) ) .. ", где он у напарника " .. tostring( heard( "bpos" ) ) ) end )
add( 400, function() local n = #( EntityGetWithTag( "enemy" ) or {} ); say( "foes", n ); log( "врагов вокруг " .. n .. ", снарядов " .. #( EntityGetWithTag( "projectile" ) or {} ) ); shot( "fight" ) end )
sync( "kill" )
-- бьёт тот, у кого босс чужой: проверяем и урон по сети
add( 30, function( p ) for _, e in ipairs( bosses() ) do if not EX.net_own( e ) then local d = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); TT.hp = ComponentGetValue2( d, "hp" ); EntityInflictDamage( e, 10, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); say( "hit", 1 ) else local d = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); TT.hp = ComponentGetValue2( d, "hp" ) end end end )
add( 90, function() local e = bosses()[1]; if e then local d = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); log( "здоровье босса было " .. tostring( TT.hp ) .. ", стало " .. ComponentGetValue2( d, "hp" ) ) end end )
add( 30, function( p ) for _, e in ipairs( bosses() ) do if EX.net_own( e ) then local d = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); for _, t in ipairs( { "projectile", "curse", "melee" } ) do ComponentObjectSetValue2( d, "damage_multipliers", t, 1 ) end; EntityInflictDamage( e, 5000, "DAMAGE_CURSE", "test", "NORMAL", 0, 0, p ) end end end )
add( 400, function() check( "победа у обоих", EX.G( "BOSS" ) == "won", EX.G( "BOSS" ) ); check( "босса больше нет", #bosses() == 0, #bosses() ); TT.n = cards( TT.a.x + TT.a.w / 2, TT.a.y + 330, 400 ); say( "bs", TT.n ); log( "ключей " .. EX.N( "KEYS" ) .. " золота " .. EX.get_gold( EX.player() ) ); shot( "won" ) end )
sync( "bs" )
add( 5, function() check( "награда босса одна", tonumber( heard( "bs" ) ) == TT.n and TT.n >= 6 and TT.n < 12, TT.n .. " и " .. tostring( heard( "bs" ) ) ) end )
add( 5, function( p ) TT.pos = nil; EX.extract( p ) end )
add( 300, function() check( "дома, глубина открыта", EX.state() == "base" and EX.profile().depth_max == 1, EX.profile().depth_max ) end )
finish()
