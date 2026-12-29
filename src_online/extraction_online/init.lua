local EXT, ME = "mods/extraction/files/", "mods/extraction_online/files/"

local broken = {}
local function patch( file, from, to )
	local s = ModTextFileGetContent( EXT .. file )
	local a, b = string.find( s or "", from, 1, true )
	if not a or string.find( s, from, b + 1, true ) then broken[#broken+1] = file .. ": " .. from; return end
	ModTextFileSetContent( EXT .. file, string.sub( s, 1, a - 1 ) .. to .. string.sub( s, b + 1 ) )
end

local function connect()
	patch( "profile.lua", 'local KEY = "extraction.profile"', 'local KEY = "extraction_online.profile"' )
	if ModSettingGet( "extraction_online.profile" ) == nil then
		local solo = ModSettingGet( "extraction.profile" )
		if type( solo ) == "string" and solo ~= "" then
			ModSettingSet( "extraction_online.profile", solo ); ModSettingSetNextValue( "extraction_online.profile", solo, false )
			ModSettingSet( "extraction_online.copied", true )
		end
	end
	patch( "profile.lua", 'EntityGetIsAlive( e ) and not EntityHasTag( e, "ex_base" )', 'EntityGetIsAlive( e ) and EX.net_own( e ) and not EntityHasTag( e, "ex_base" )' )
	patch( "raid.lua", "local function spawn_wave( z, cx, cy, count )", "local function spawn_wave( z, cx, cy, count )\n\tif EX.net_quiet() then return 0 end" )
	patch( "raid.lua", "EntityLoad( EX.HUNTER, x or px, y or py - 100 )", "if not EX.net_quiet() then EntityLoad( EX.HUNTER, x or px, y or py - 100 ) end" )
	if #broken > 0 then return end
	ModLuaFileAppend( "mods/quant.ew/files/api/extra_modules.lua", ME .. "net.lua" )
	ModLuaFileAppend( EXT .. "loot.lua", ME .. "loot_patch.lua" )
	ModLuaFileAppend( EXT .. "enemy_death.lua", ME .. "enemy_death_patch.lua" )
	ModLuaFileAppend( EXT .. "ui.lua", ME .. "online.lua" )
end

local ew, ext = ModIsEnabled( "quant.ew" ), ModIsEnabled( "extraction" )
if ew and ext then connect() end

function OnPlayerSpawned()
	if not ext then GamePrint( "Extraction Online: enable the Extraction mod" )
	elseif #broken > 0 then
		GamePrintImportant( "Extraction Online", "This version does not fit the installed Extraction" )
		for _, s in ipairs( broken ) do print( "[extraction_online] not found: " .. s ) end
	end
end
