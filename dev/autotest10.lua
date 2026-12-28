-- стражи: дерётся ли каждый. Сегменты 1-5 - зоны; игрок стоит на месте 12 с, считаем снаряды стража и потерянное здоровье
TT = TT or { n = 0, lost = 0, peak = 0, shots = 0, seen = {} }
local function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
local h = io.open( "seg.txt" ); local Z = tonumber( h:read( "*l" ) ); h:close()
local function dm( e ) return EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" ) end
local function site() for _, s in ipairs( EX.sites() ) do if s.t == "vault" then return s end end end
local kinds, dist, n_dist, near = {}, 0, 0, {}
function TT_tick()
	local p = EX.player(); if not p then return end
	TT.n = TT.n + 1
	local n, d = TT.n, dm( p )
	if n == 100 then local pr = EX.profile(); pr.unlocked, pr.conds = 6, {}; EX.set_gold( p, 9000 ); EX.EVENT_CHANCE = 0; log( "launch " .. tostring( EX.launch( p, Z ) ) ) end
	if n % 200 == 0 then log( "ÐºÐ°Ð´Ñ " .. n .. " " .. EX.state() ) end
	if n < 300 then return end
	if n == 300 then local s = site(); TT.pos = { s.x - 330, s.y - 14 } end
	if n == 420 then local s = site(); TT.pos = { s.x - 90, s.y - 8 } end
	if TT.pos then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	local lost = ComponentGetValue2( d, "max_hp" ) - ComponentGetValue2( d, "hp" )
	ComponentSetValue2( d, "hp", ComponentGetValue2( d, "max_hp" ) )
	local g = EntityGetWithTag( "ex_guard" )[1]
	if n >= 480 and g then
		if lost > 0.001 then TT.lost = TT.lost + lost; TT.peak = math.max( TT.peak, lost ) end
		local x, y = EntityGetTransform( g )
		local px, py = EntityGetTransform( p )
		dist, n_dist = dist + EX.dist( x, y, px, py ), n_dist + 1
		for _, e in ipairs( EntityGetWithTag( "projectile" ) ) do
			if not TT.seen[e] then
				TT.seen[e] = true
				local c = EntityGetFirstComponentIncludingDisabled( e, "ProjectileComponent" )
				if c and ComponentGetValue2( c, "mWhoShot" ) == g then TT.shots = TT.shots + 1; local f = EntityGetFilename( e ):match( "[^/]+$" ); kinds[f] = ( kinds[f] or 0 ) + 1 end
			end
		end
	end
	if n == 1200 then
		local r = {}; for k, v in pairs( kinds ) do r[#r+1] = k .. "x" .. v end
		log( string.format( "ЗОНА %d страж=%s: снарядов %d (%s), урон за 12 с %.0f HP, пик %.0f, средняя дистанция %.0f", Z, g and EntityGetFilename( g ):match( "[^/]+$" ) or "нет", TT.shots, table.concat( r, " " ), TT.lost * 25, TT.peak * 25, dist / math.max( 1, n_dist ) ) )
		log( "DONE" )
	end
end
