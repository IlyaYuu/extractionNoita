-- Какие детали босса исчезают сразу после появления: Entangled Worlds продолжает их читать и пишет ошибку каждый кадр
TT.god = true
add( 400, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); EX.set_gold( p, 5000 ); EX.profile().unlocked = #EX.ZONES; EX.profile().depth = 0; for i = 1, #EX.ZONES do EX.profile().conds[i] = "" end
	local old = EntityLoad; EntityLoad = function( f, ... ) local e = old( f, ... ); if string.find( f, "ex_boss", 1, true ) then TT.e, TT.parts = e, {}; for _, c in ipairs( EntityGetAllComponents( e ) ) do TT.parts[c] = ComponentGetTypeName( c ) .. " [" .. tostring( ComponentGetTags( c ) ) .. "] включён " .. tostring( ComponentGetIsEnabled( c ) ) end; log( "босс " .. e .. " появился, деталей " .. #EntityGetAllComponents( e ) ) end; return e end end )
add( 60, function( p ) for i, z in ipairs( EX.ZONES ) do if z.arena then EX.launch( p, i ) end end end )
add( 480, function() local a = EX.zone().arena; TT.pos = { a.x + 260, a.y + 346 } end )
local function gone( when ) if not TT.parts then return log( when .. ": босса ещё нет" ) end; local now = {}; for _, c in ipairs( EntityGetAllComponents( TT.e ) ) do now[c] = true end; for c, s in pairs( TT.parts ) do if not now[c] then log( when .. ": пропала " .. c .. " " .. s ); TT.parts[c] = nil end end end
for i = 1, 5 do add( 60, function() gone( "через " .. i .. " с" ) end ) end
add( 60, function() log( "DONE" ) end )
