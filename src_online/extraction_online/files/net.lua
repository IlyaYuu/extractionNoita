local ew_api = dofile_once( "mods/quant.ew/files/api/ew_api.lua" )
local polymorph = dofile_once( "mods/quant.ew/files/system/polymorph/polymorph.lua" )
local base64 = dofile_once( "mods/quant.ew/files/resource/base64.lua" )
local rpc = ew_api.new_rpc_namespace( "ex_online" )
local module, inbox = {}, {}

local function receive( s ) inbox[#inbox+1] = { ctx.rpc_peer_id, s } end
rpc.opts_reliable()
function rpc.msg( s ) receive( s ) end
function rpc.beat( s ) receive( s ) end

util.add_cross_call( "ex_net_send", function( s ) rpc.msg( s ) end )
util.add_cross_call( "ex_net_beat", function( s ) rpc.beat( s ) end )
util.add_cross_call( "ex_net_poll", function()
	local m = table.remove( inbox, 1 )
	if m then return m[1], m[2] end
end )
util.add_cross_call( "ex_net_info", function()
	if not ctx.ready or net.connect_failed then return end
	local r = {}
	for id, d in pairs( ctx.players ) do
		if not d.dc and d.entity and EntityGetIsAlive( d.entity ) then r[#r+1] = id .. "\t" .. d.entity .. "\t" .. string.gsub( d.name or "?", "[\t\n]", " " ) end
	end
	return ctx.my_id, ctx.host_id, table.concat( r, "\n" ), tostring( ctx.proxy_opt.game_mode ), ctx.proxy_opt.share_gold and "1" or "0"
end )
util.add_cross_call( "ex_net_clean", function()
	for _, e in ipairs( EntityGetWithTag( "ew_des" ) or {} ) do
		if EntityGetRootEntity( e ) == e and not EntityHasTag( e, "ew_peer" ) then EntityKill( e ) end
	end
end )
local first_num = nil
local function world_number( n )
	first_num = first_num or ctx.proxy_opt.world_num or 0
	ctx.proxy_opt.world_num = ( first_num + n ) % 60000
end
util.add_cross_call( "ex_net_reset", function( n ) world_number( n ); net.proxy_send( "reset_world", "" ) end )
util.add_cross_call( "ex_net_number", world_number )
function module.on_local_player_spawn() world_number( tonumber( GlobalsGetValue( "EX_NET_WORLD", "0" ) ) or 0 ) end

util.add_cross_call( "ex_net_reread", function() ewext.set_bypass_cache( ModSettingGet( "quant.ew.cache" ) or false ) end )

local function died()
	local e = ctx.my_player.entity
	local dm = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" )
	if dm then
		ComponentSetValue2( dm, "hp", ComponentGetValue2( dm, "max_hp" ) )
		ComponentSetValue2( dm, "mFireFramesLeft", 0 )
		ComponentSetValue2( dm, "mFireProbability", 0 )
		ComponentSetValue2( dm, "air_in_lungs", ComponentGetValue2( dm, "air_in_lungs_max" ) )
	end
	GlobalsSetValue( "EX_NET_DIED", "1" )
end

local function check_death()
	if ctx.run_ended or not ctx.my_player or not ctx.my_player.entity or ctx.my_player.currently_polymorphed then return end
	local hp, _, has = util.get_ent_health( ctx.my_player.entity )
	if has and hp <= 0 then died() end
end
module.on_world_update_host = check_death
module.on_world_update_client = check_death

local function real_body( ent )
	for _, child in ipairs( EntityGetAllChildren( ent ) or {} ) do
		local c = EntityGetFirstComponentIncludingDisabled( child, "GameEffectComponent" )
		if c and string.sub( ComponentGetValue2( c, "effect" ), 1, 9 ) == "POLYMORPH" then
			local data = ComponentGetValue2( c, "mSerializedData" )
			if data and #data > 0 then
				local x, y = EntityGetTransform( ent )
				local body = util.deserialize_entity( base64.decode( data ), x, y )
				GameSetCameraFree( true )
				np.SetPlayerEntity( body )
				async( function() wait( 1 ); GameSetCameraFree( false ) end )
				EntityKill( ent )
				return body
			end
		end
	end
end
util.add_cross_call( "ex_net_unpoly", function()
	if not ctx.my_player or not ctx.my_player.currently_polymorphed or GameHasFlagRun( "ew_flag_notplayer_active" ) then return end
	local body = real_body( ctx.my_player.entity )
	if body then polymorph.switch_entity( body ) end
end )
if ctx.cap.health and ctx.cap.health.on_poly_death then
	local old = ctx.cap.health.on_poly_death
	ctx.cap.health.on_poly_death = function()
		if GameHasFlagRun( "ew_flag_notplayer_active" ) then return old() end
		local body = real_body( ctx.my_player.entity )
		if not body then return old() end
		polymorph.switch_entity( body )
		async( function() wait( 1 ); died() end )
	end
end

function module.on_new_entity( list )
	local k = tonumber( GlobalsGetValue( "EX_NET_HPMUL", "1" ) ) or 1
	local st = GlobalsGetValue( "EX_STATE", "" )
	if k <= 1 or st ~= "raid" and not ( st == "travel" and GlobalsGetValue( "EX_NEXT", "" ) == "raid" ) then return end
	for _, e in ipairs( list ) do
		if EntityHasTag( e, "enemy" ) and not EntityHasTag( e, "ew_des" ) and not EntityHasTag( e, "ew_no_enemy_sync" ) and not EntityHasTag( e, "ex_guard" ) and EntityGetRootEntity( e ) == e then
			local dm = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" )
			if dm then
				ComponentSetValue2( dm, "max_hp", ComponentGetValue2( dm, "max_hp" ) * k )
				ComponentSetValue2( dm, "hp", ComponentGetValue2( dm, "hp" ) * k )
			end
		end
	end
end

return module
