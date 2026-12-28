local DIR = "mods/extraction/files/"

ModMagicNumbersFileAdd( DIR .. "magic_numbers.xml" )
-- вместо ванильных сцен (гора, дерево, арена босса) - только наша база
ModTextFileSetContent( "data/biome/_pixel_scenes.xml", ModTextFileGetContent( DIR .. "pixel_scenes.xml" ) )

-- Босс арены: копия ванильного, но без записи в прогресс игры и без её наград
do
	local dir = "data/entities/animals/boss_limbs/"
	local lua = ModTextFileGetContent( dir .. "boss_limbs_update.lua" ) or ""
	lua = string.gsub( lua, "AddFlagPersistent%b()", "" )
	lua = string.gsub( lua, "StatsLogPlayerKill%b()", "" )
	ModTextFileSetContent( dir .. "ex_boss_update.lua", lua )
	local xml = ModTextFileGetContent( dir .. "boss_limbs.xml" ) or ""
	xml = string.gsub( xml, dir .. "boss_limbs_update%.lua", dir .. "ex_boss_update.lua" )
	xml = string.gsub( xml, dir .. "boss_limbs_death%.lua", DIR .. "boss_death.lua" )
	ModTextFileSetContent( dir .. "ex_boss.xml", xml )
end

-- Goki's Things каждый кадр включает управление игроком. Пока открыто наше окно, пусть не трогает (правка только в памяти игры).
do
	local file = "mods/gkbrkn_noita/files/gkbrkn/misc/player_update.lua"
	local lua = ModDoesFileExist( file ) and ModTextFileGetContent( file )
	if lua then
		ModTextFileSetContent( file, ( string.gsub( lua, 'ComponentSetValue2%( controls, "enabled", true %)', 'if GlobalsGetValue( "EX_LOCK", "0" ) ~= "1" then %0 end' ) ) )
	end
end

local ready = false
local foreign_run = false
local function load_all()
	if ready then return end
	ready = true
	for _, f in ipairs( { "config", "lang", "serialize", "items", "profile", "journal", "loot", "shop", "bench", "blueprints", "craft", "wand", "move", "report", "orders", "perks_own", "perks", "descent", "raid", "death", "events", "quests_data", "quests", "hideout_data", "hideout", "ui_kit", "ui_quests", "ui_hideout", "ui_pages", "ui" } ) do
		dofile_once( DIR .. f .. ".lua" )
	end
end

function OnPlayerSpawned( player )
	load_all()
	-- Продолжен обычный забег, начатый без мода: не трогаем игрока и ничего не делаем.
	if EX.state() == "" and GameGetFrameNum() > 60 then
		ready, foreign_run = false, true
		GamePrintImportant( "Extraction выключен", "Это обычный забег. Начни новую игру в режиме Extraction" )
		return
	end
	EX.start_run( player )
	-- если вышли из игры с открытой панелью, управление осталось бы выключенным
	EX.S( "PANEL", "" )
	local c = EntityGetFirstComponentIncludingDisabled( player, "ControlsComponent" )
	if c then ComponentSetValue2( c, "enabled", true ) end
	EX.S( "LOCK", 0 )
end

function OnPlayerDied( player )
	if foreign_run then return end
	load_all()
	local p = EX.profile()
	p.deaths = p.deaths + 1
	local note = EX.on_death( player )
	p.perks, p.in_raid = {}, false
	EX.save()
	GamePrintImportant( "Снаряжение потеряно", note )
end

function OnWorldPreUpdate()
	if ready then EX.hold_input() end
end

function OnWorldPostUpdate()
	if not ready then return end
	EX.tick()
	EX.draw()
end
