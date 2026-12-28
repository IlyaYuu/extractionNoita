-- Дописывается к enemy_death.lua. Враг есть у всех, кто рядом, и умирает у всех: убийство засчитывается каждому,
-- а добыча падает одна - у того, кто этого врага ведёт.
local own = dofile_once( "mods/quant.ew/files/resource/util_min.lua" ).do_i_own
local loot = death
-- страж узнаётся по сетевому номеру, даже если его метка потерялась при переходе к другому игроку
local function guard_fell()
	local g = GlobalsGetValue( "EX_NET_GUARD", "" )
	if g == "" or GlobalsGetValue( "EX_STATE", "" ) ~= "raid" or GlobalsGetValue( "EX_VAULT", "" ) ~= "" then return end
	for _, v in ipairs( EntityGetComponentIncludingDisabled( GetUpdatedEntityID(), "VariableStorageComponent" ) or {} ) do
		if ComponentGetValue2( v, "name" ) == "ew_gid_lid" and ComponentGetValue2( v, "value_string" ) == g then GlobalsSetValue( "EX_VAULT", "dead" ) end
	end
end
function death( ... )
	guard_fell()
	if own( GetUpdatedEntityID() ) then return loot( ... ) end
	if GlobalsGetValue( "EX_STATE", "" ) == "raid" then GlobalsSetValue( "EX_KILLS", tostring( tonumber( GlobalsGetValue( "EX_KILLS", "0" ) ) + 1 ) ) end
end
