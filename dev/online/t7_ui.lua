TT.god = true
local fake = { st = "raid", hp = 0.2, exit = true }
add( 300, function( p ) EX.clear_report(); EX.S( "PANEL", "" ); local e = EntityCreateNew( "x" ); EntitySetTransform( e, 500, 3300 ); TT.e = e
	local old = CrossCall; TT.fake = true end )
local function call( mine, kind ) EX.net.call = { id = "z", by = mine and EX.net.me or "ffffffffffffffff", kind = kind, index = 5, depth = 8, cond = "rich", till = GameGetFrameNum() + 1200, votes = {} } end
add( 5, function()
	local list = {}; for _, l in ipairs( EX.lang_list() ) do list[#list+1] = l.id end; TT.list = list; log( "languages " .. table.concat( list, " " ) )
	for _, id in ipairs( list ) do
		EX.set_lang( id ); local bad, w = {}, 0
		local where = TR( EX.ZONES[5].name ) .. TF( ", depth {1}", 8 ) .. " - " .. TR( EX.CONDS.rich.name )
		for _, s in ipairs( { TF( "Gathering squad: {1}", where ), TF( "{1} calls you to a raid: {2}", "VeryLongPlayerNickname", where ), TF( "Ready: {1} of {2},  {3} s left,  N - cancel", 1, 4, 20 ), TF( "Y - join,  N - stay at base,  {1} s left", 20 ), TF( "You can only descend together. Missing at the portal: {1}", "VeryLongPlayerNickname" ) } ) do
			w = math.max( w, UI.tw( s ) ); if UI.tw( s ) > 500 then bad[#bad+1] = s end
		end
		for _, s in ipairs( { "at portal", "raiding", "at base", "loading" } ) do if UI.tw( s ) > 62 then bad[#bad+1] = TR( s ) .. " " .. UI.tw( s ) end end
		if id ~= "en" and TR( "at base" ) == "at base" then bad[#bad+1] = "no translation" end
		check( id, #bad == 0, "widest of all " .. w .. ( #bad > 0 and ": " .. table.concat( bad, "; " ) or "" ) )
	end
end )
for i = 1, 11 do add( 125, function() local id = TT.list[i]; if id then EX.set_lang( id ); call( i % 2 == 0, i % 3 == 0 and "down" or "raid" ); EX.net.peers["ffffffffffffffff"] = { e = TT.e, name = "VeryLongPlayerNickname" }; shot( id ) end end ) end
add( 5, function() TT.keep = true end )
local tick = TT_tick
function TT_tick() if TT.e then EX.net.peers["ffffffffffffffff"] = { e = TT.e, name = "Sapphire_Wizard" }; EX.net.beat["ffffffffffffffff"] = fake; fake.at = GameGetFrameNum(); fake.w = EX.net.world end; return tick() end
add( 60, function() log( "DONE" ) end )
