-- QA: кто добивает стража: каждый по очереди бьёт стража, которого ведёт другой; и счёт убийств при спуске
TT.god = true
setup( 1000 )
sync( "go" )
on( "C", 30, function( p ) EX.launch( p, 1 ) end )
add( 60, function() if ROLE ~= "C" then EX.net_answer( true ) end end )
until_( "в вылазке", 900, function() return EX.state() == "raid" end )
sync( "in" )
local function st( t ) local g = EntityGetWithTag( "ex_guard" ); local r = {}; for _, e in ipairs( g ) do local d = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ); r[#r+1] = EntityGetFilename( e ) .. " хп " .. string.format( "%.1f/%.1f", ComponentGetValue2( d, "hp" ), ComponentGetValue2( d, "max_hp" ) ) .. ( EX.net_own( e ) and " мой" or " чужой" ) .. " " .. pos( e ) end; log( t .. ": стражей " .. #g .. " [" .. table.concat( r, "; " ) .. "] VAULT=" .. EX.G( "VAULT" ) .. " ждём " .. tostring( next( EX.net.wait ) ) ) end
add( 5, function() local s = site( "vault" ); TT.s = s; TT.pos = { s.x + ( ROLE == "H" and 0 or ROLE == "C" and -30 or 30 ), s.y - 14 } end )
TT.seen = {}
add( 1, function() TT.each = function() local g = EntityGetWithTag( "ex_guard" )[1]; local d = g and EntityGetFirstComponentIncludingDisabled( g, "DamageModelComponent" ); local k = g and ( tostring( g ) .. ( EX.net_own( g ) and " мой хп " or " чужой хп " ) .. string.format( "%.1f", ComponentGetValue2( d, "hp" ) ) .. " " .. pos( g ) ) or "нет"; local s = TT.s and ( " точка открыта " .. tostring( site( "vault" ).done ) ) or ""; k = k .. s; if k ~= TT.last and ( not TT.lf or GameGetFrameNum() - TT.lf > 20 ) then TT.last = k; TT.lf = GameGetFrameNum(); log( "  страж " .. k ) end end end )
add( 330, function() TT.each = nil; local r = {}; for a, b in pairs( EX.net.own ) do r[#r+1] = a .. "=" .. b end; log( "раздача: " .. table.concat( r, " " ) ); st( "перед" ) end )
sync( "g" )
local function hit( n ) add( 10, function( p ) for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do if not EX.net_own( e ) then EntityInflictDamage( e, n, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); log( "бью чужого на " .. n ) end end end ); add( 120, function() st( "после удара " .. n ) end ) end
hit( 1 ); hit( 50000 )
sync( "h" )
add( 5, function( p ) if EX.G( "VAULT" ) == "" then for _, e in ipairs( EntityGetWithTag( "ex_guard" ) ) do if EX.net_own( e ) then EntityInflictDamage( e, 50000, "DAMAGE_PROJECTILE", "test", "NORMAL", 0, 0, p ); log( "бью своего" ) end end end end )
add( 200, function() st( "в конце" ); check( "хранилище открылось", EX.G( "VAULT" ) == "open" ); shot( "vault" ) end )
sync( "v" )
-- спуск с толпой врагов: убийства не должны прибавиться
add( 5, function() local s = site( "exit" ); TT.s = s; TT.pos = { s.x + ( ROLE == "H" and 0 or 30 ), s.y - 14 } end )
add( 260, function() EX.S( "PROGRESS", 9 ) end )
on( "H", 5, function() for i = 1, 12 do EntityLoad( "data/entities/animals/zombie_weak.xml", TT.s.x - 120 + i * 20, TT.s.y - 20 ) end end )
add( 45, function() EX.S( "PROGRESS", 9 ); TT.each = function() if EX.net.prep and not TT.pp then TT.pp = 1; log( "prep: убийств " .. EX.N( "KILLS" ) .. ", записано уровнем " .. EX.N( "LVL_KILLS" ) .. ", состояние " .. EX.state() ); check( "уборка уровня не добавила убийств", EX.N( "KILLS" ) == EX.N( "LVL_KILLS" ) ) end; if TT.pp and EX.descents() == 1 and EX.state() == "raid" and not TT.pq then TT.pq = 1; log( "прибытие: убийств " .. EX.N( "KILLS" ) .. ", записано " .. EX.N( "LVL_KILLS" ) ) end end end )
sync( "x" )
add( 5, function() EX.S( "PROGRESS", 9 ); log( "врагов рядом " .. #EntityGetInRadiusWithTag( TT.s.x, TT.s.y, 500, "enemy" ) ) end )
on( "H", 30, function( p ) EX.descend( p ) end )
add( 40, function() if ROLE ~= "H" then EX.net_answer( true ) end; TT.pos = nil end )
until_( "спустились", 900, function() return EX.descents() == 1 and EX.state() == "raid" end )
finish()
