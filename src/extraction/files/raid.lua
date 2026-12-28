-- Состояния: base -> travel -> raid -> travel -> base. Всё нужное лежит в Globals и попадает в сохранение забега.
local function G( k, d ) return GlobalsGetValue( "EX_" .. k, d or "" ) end
local function S( k, v ) GlobalsSetValue( "EX_" .. k, tostring( v ) ) end
local function N( k, d ) return tonumber( G( k, tostring( d or 0 ) ) ) or d or 0 end
EX.G, EX.S, EX.N = G, S, N
local LOOK = "3" -- вид базы; старый мир с прежним видом перерисуется в ensure_base

local function dist( x1, y1, x2, y2 ) return math.sqrt( ( x1 - x2 ) ^ 2 + ( y1 - y2 ) ^ 2 ) end
EX.dist = dist

function EX.state() return G( "STATE", "" ) end
function EX.zone() return EX.ZONES[N( "ZONE", 1 )] end

------------------------------------------------------------------ точки интереса
-- site = { t = "exit"|"cache", x, y, done }
local sites_cache, sites_raw
function EX.sites()
	local raw = G( "SITES" )
	if raw ~= sites_raw then
		sites_raw = raw
		sites_cache = raw ~= "" and EX.deserialize( raw ) or {}
	end
	return sites_cache
end
local function save_sites( s ) S( "SITES", EX.serialize( s ) ) end
function EX.save_sites() save_sites( EX.sites() ) end

local function place_room( x, y )
	-- пол комнаты на 80-й строке картинки 520x100
	LoadPixelScene( "mods/extraction/files/room.png", "", x - 260, y - 80, "", true, false, {}, 50, true )
end

-- арена: всё на своих местах, босс между входом и выходом
local function plan_arena( z, extras )
	local a = z.arena
	local floor_y, sites = a.y + 360, {}
	sites[1] = { t = "exit", x = a.x + a.w - 90, y = floor_y, done = false }
	sites[2] = { t = "boss", x = a.x + 600, y = a.y + 150, done = false }
	for _, x in ipairs( extras ) do sites[#sites+1] = { t = x[1], x = a.x + 250, y = floor_y, done = false } end
	return { x = a.x + 90, y = floor_y }, sites
end

local function plan_sites( z, R, extras )
	if z.arena then return plan_arena( z, extras ) end
	local x0, y0, x1, y1 = EX.zone_rect( z )
	x0, x1, y0, y1 = x0 + 330, x1 - 330, y0 + 160, y1 - 120
	local start = { x = math.floor( Randomf( x0, x1 ) ), y = math.floor( Randomf( y0, y0 + 250 ) ) }
	local placed, sites = { start }, {}
	-- r - в каких границах искать место; без него - по всей зоне
	local function add( t, from_start, from_others, r )
		r = r or { x0, y0, x1, y1 }
		local bx, by, best = r[1], r[4], -1e9
		for _ = 1, 60 do
			local x, y = math.floor( Randomf( r[1], r[3] ) ), math.floor( Randomf( r[2], r[4] ) )
			local score = math.min( 0, dist( x, y, start.x, start.y ) - from_start )
			for i = 2, #placed do score = math.min( score, dist( x, y, placed[i].x, placed[i].y ) - from_others ) end
			if score > best then bx, by, best = x, y, score end
			if score >= 0 then break end
		end
		placed[#placed+1] = { x = bx, y = by }
		sites[#sites+1] = { t = t, x = bx, y = by, done = false }
	end
	-- игрок начинает наверху и идёт вниз, поэтому один выход всегда внизу и не слишком далеко в стороне, другой - в верхней половине
	local low = { math.max( x0, start.x - 900 ), y1 - 450, math.min( x1, start.x + 900 ), y1 }
	local high = { x0, y0, x1, ( y0 + y1 ) / 2 }
	for i = 1, R.exits do add( "exit", 1100, 900, i % 2 == 1 and low or high ) end
	for _ = 1, R.vaults do add( "vault", 1000, 600 ) end
	for _ = 1, R.caches do add( "cache", 500, 550 ) end
	for _, x in ipairs( extras ) do add( x[1], x[2], x[3] ) end
	return start, sites
end
EX.plan_sites = plan_sites -- для проверок

-- ближайший выход и расстояние до него
function EX.nearest_exit( px, py )
	local near, best = nil, 1e9
	for _, st in ipairs( EX.sites() ) do
		local d = st.t == "exit" and dist( px, py, st.x, st.y ) or 1e9
		if d < best then near, best = st, d end
	end
	return near, best
end

local SIDES = { [0] = "справа", "справа внизу", "внизу", "слева внизу", "слева", "слева вверху", "вверху", "справа вверху" }
-- «Ближайший выход слева внизу, 120 м»
function EX.exit_hint( px, py )
	local st, d = EX.nearest_exit( px, py )
	if not st then return "" end
	local side = SIDES[math.floor( math.atan2( st.y - py, st.x - px ) / ( math.pi / 4 ) + 0.5 ) % 8]
	return TF( "Ближайший выход {1}, {2} м", side, math.floor( d / 10 ) )
end

------------------------------------------------------------------ перемещение

local function travel( x, y, next_state )
	S( "TX", x ); S( "TY", y ); S( "NEXT", next_state ); S( "WAIT", 0 ); S( "OKAY", 0 )
	S( "STATE", "travel" )
end

local function hold( player, x, y )
	EntityApplyTransform( player, x, y )
	local cd = EntityGetFirstComponentIncludingDisabled( player, "CharacterDataComponent" )
	if cd then ComponentSetValue2( cd, "mVelocity", 0, 0 ) end
end

local function set_health( player, full )
	local dm = EntityGetFirstComponentIncludingDisabled( player, "DamageModelComponent" )
	if not dm then return end
	ComponentSetValue2( dm, "max_hp", EX.max_hp() )
	local hp = ComponentGetValue2( dm, "hp" )
	ComponentSetValue2( dm, "hp", full and EX.max_hp() or math.min( hp, EX.max_hp() ) )
end
EX.set_health = set_health

-- новый мир вылазки: общий для старта с базы и спуска глубже. pick_cond() вызывается после посева случайных чисел.
local function enter_level( index, depth, pick_cond )
	local z, p = EX.ZONES[index], EX.profile()
	local yr, mo, d, h, mi, s = GameGetDateAndTimeUTC()
	local seed = ( ( ( d * 24 + h ) * 60 + mi ) * 60 + s ) * 37 + GameGetFrameNum() + p.raids * 7919 + EX.descents() * 104729
	seed = seed % 2000000000 + 1
	SetWorldSeed( seed )
	SetRandomSeed( seed % 100003, p.raids )

	S( "ZONE", index ); S( "PANEL", "" ); S( "TIME", 0 ); S( "PROGRESS", 0 )
	S( "COND", pick_cond() ); S( "VAULT", "" ); S( "DEPTH", depth )
	S( "WAVES", 0 ); S( "HUNTERS", 0 ); S( "EXWAVE", 0 )
	EX.disarm()
	local start, sites = plan_sites( z, EX.raid_cfg(), EX.plan_extras( index, EX.descents() > 0 ) )
	save_sites( sites )
	S( "LOOK", LOOK ) -- новый мир сразу строится с новой базой
	BiomeMapLoad_KeepPlayer( "mods/extraction/files/biome_map.lua", "mods/extraction/files/pixel_scenes.xml" )
	if z.arena then
		LoadPixelScene( "mods/extraction/files/arena.png", "", z.arena.x, z.arena.y, "mods/extraction/files/arena_bg.png", true, false, {}, 50, true )
	else
		place_room( start.x, start.y )
		for _, st in ipairs( sites ) do place_room( st.x, st.y ) end
	end
	travel( start.x, start.y - 8, "raid" )
end

function EX.launch( player, index )
	local z = EX.ZONES[index]
	local gold, p = EX.get_gold( player ), EX.profile()
	if index > p.unlocked then return false, TF( "Сначала победи стража: {1}", EX.ZONES[p.unlocked].name ) end
	if gold < z.fee then return false, "Не хватает золота" end

	p.gold = gold - z.fee -- золото остаётся на базе, в вылазку идём с нулём
	p.raids = p.raids + 1
	p.in_raid = true
	p.buyback, p.restock = {}, true
	EX.note_insured( player )
	EX.note_pack( player )
	EX.forget()
	EX.sweep_floor()
	EX.save()
	EX.set_gold( player, 0 )

	S( "KILLS", 0 )
	EX.reset_descent()
	enter_level( index, math.min( p.depth, p.depth_max ), function() return p.conds and p.conds[index] or "" end )
	set_health( player, true )
	return true
end

-- спуск глубже: ничего не уходит в профиль, всё найденное остаётся при игроке
function EX.descend( player )
	if EX.state() ~= "raid" then return false end
	local index, depth = EX.descent_target()
	if not index then return false end
	S( "STATE", "travel" ) -- сразу: скрипты смерти врагов больше не считают убийства
	-- золото забирается с надбавкой уровня, который покидаем: дальше условие будет другим
	EX.set_gold( player, math.floor( EX.get_gold( player ) * ( EX.cond().gold_mul or 1 ) ) )
	EX.close_level()
	S( "TTIME", EX.total_time() )
	S( "LVL_KILLS", N( "KILLS" ) )
	S( "DESCENTS", EX.descents() + 1 )
	EX.clear_level( player )
	enter_level( index, depth, function()
		return Random( 1, 100 ) <= EX.COND_CHANCE and EX.COND_LIST[Random( 1, #EX.COND_LIST )] or ""
	end )
	S( "HEAL", 1 )
	return true
end

function EX.extract( player )
	local p = EX.profile()
	local cond = EX.cond()
	local descents, escaped = EX.descents(), N( "ESCAPED" ) == 1
	local loot = math.floor( EX.get_gold( player ) * ( cond.gold_mul or 1 ) * ( 1 + EX.depth() * EX.DEPTH.gold ) * ( 1 + descents * EX.DESCENT.gold ) )
	S( "NEWS", "" )
	EX.close_level()
	local report = EX.report_win( player )
	EX.raid_stats( loot )
	loot = loot + EX.finish_events( player, EX.zone() )
	if not escaped then EX.descent_reward( player, report ) end
	local r = EX.raid_result( loot, report.keys )
	S( "ORDERS_DONE", EX.check_orders( r ) )
	report.descents = descents
	report.quests = EX.quest_raid and EX.quest_raid( r ) or 0
	report.made = EX.hide_raid and EX.hide_raid( r ) or {}
	S( "COND", "" ); S( "DEPTH", 0 )
	p.extracted = p.extracted + 1
	p.insured = nil
	for _, w in ipairs( EX.carried( player ).wands ) do EX.set_insured( w, false ) end
	EX.collect( player )
	p.gold = p.gold + loot
	p.in_raid = false
	p.best = math.max( p.best, N( "ZONE", 1 ) )
	report.escaped = N( "ESCAPED" ) == 1
	report.loot, report.orders, report.news, report.gone = loot, N( "ORDERS_DONE" ), G( "NEWS" ), table.concat( EX.spend_perks(), ", " )
	p.report = report -- окно с итогами откроется на базе
	EX.save()
	EX.set_gold( player, p.gold )
	set_health( player, true )
	S( "SITES", "" ); S( "PROGRESS", 0 ); S( "TIME", 0 )
	EX.reset_descent()
	travel( EX.BASE.spawn_x, EX.BASE.y, "base" )
end

------------------------------------------------------------------ враги

local function spawn_wave( z, cx, cy, count )
	if #EntityGetInRadiusWithTag( cx, cy, 450, "enemy" ) >= EX.RAID.max_enemies_near then return 0 end
	local n = 0
	for i = 1, count do
		local side = Random( 0, 1 ) == 0 and -1 or 1
		local x, y = FindFreePositionForBody( cx + side * Random( 130, 230 ), cy - Random( 0, 60 ), 0, 0, 8 )
		if x and dist( x, y, cx, cy ) > 70 then
			EntityLoad( z.enemies[Random( 1, #z.enemies )], x, y )
			n = n + 1
		end
	end
	return n
end
EX.spawn_wave = spawn_wave

------------------------------------------------------------------ тик

local function tick_travel( player )
	local x, y = N( "TX" ), N( "TY" )
	hold( player, x, y )
	local wait = N( "WAIT" ) + 1
	S( "WAIT", wait )
	S( "OKAY", DoesWorldExistAt( x - 100, y - 70, x + 100, y + 20 ) and N( "OKAY" ) + 1 or 0 )
	if ( N( "OKAY" ) >= 30 and wait > 60 ) or wait > 1200 then
		local nxt = G( "NEXT" )
		S( "STATE", nxt )
		if nxt == "raid" then
			local c = EX.cond()
			local d, down = EX.depth(), EX.descents()
			if G( "HEAL" ) == "1" then EX.arrive_heal( player ) end
			GamePrintImportant( TR( EX.zone().name ) .. ( d > 0 and TF( ", глубина {1}", d ) or "" ) .. ( down > 0 and TF( ", спуск {1}", down ) or "" ) .. ( c.name and " - " .. TR( c.name ) or "" ),
				EX.zone().arena and "Победи хозяина и доберись до портала" or c.desc or EX.exit_hint( x, y ) )
			if c.desc and not EX.zone().arena then GamePrint( EX.exit_hint( x, y ) ) end
		end
	end
end

-- Реквизит базы: имя -> { файл, x, высота над полом }. По метке ex_base_v2 отличаем новый вид от прежнего.
local PROPS = {
	stash = { "stash", "stash_x" }, upgrade = { "upgrade", "upgrade_x" }, bench = { "bench", "bench_x" }, merge = { "merge", "merge_x" },
	perks = { "perks", "perks_x" }, shop = { "trader", "trader_x" }, orders = { "orders", "orders_x" }, portal = { "portal", "portal_x", 26 },
}
-- подписи «[E] ...» над предметами: в файлах сущностей они русские, а язык можно сменить в любой момент
local HINTS = {
	stash = "[E] Сундук", upgrade = "[E] Улучшения", bench = "[E] Верстак: улучшить посох", merge = "[E] Слияние заклинаний", perks = "[E] Перки", shop = "[E] Торговец",
	orders = "[E] Заказы", portal = "[E] На вылазку", locked = "[E] Запертый тайник: открыть ключом", merchant = "[E] Бродячий торговец", wounded = "[E] Взвалить раненого на спину",
}
function EX.set_hint( e, text )
	local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" )
	text = c and ( text or TR( HINTS[ComponentGetValue2( c, "name" )] ) )
	if text and ComponentGetValue2( c, "ui_text" ) ~= text then ComponentSetValue2( c, "ui_text", text ) end
end

-- самовосстановление: если реквизита базы нет (мир пересоздан), ставим его снова
local function ensure_base()
	local B = EX.BASE
	if not DoesWorldExistAt( B.x - 200, B.y - 60, B.x + 200, B.y + 10 ) then return end
	if G( "LOOK" ) ~= LOOK then
		-- игра начата со старой базой: перерисовываем комнату на месте (фон чуть ближе прежнего, чтобы закрыл его)
		S( "LOOK", LOOK )
		LoadPixelScene( "mods/extraction/files/base.png", "mods/extraction/files/base_visual.png", B.x0, B.y0, "mods/extraction/files/base_bg.png", true, false, {}, 48, true )
		LoadPixelScene( "mods/extraction/files/wing.png", "mods/extraction/files/wing_visual.png", B.x0 - 512, B.y0, "mods/extraction/files/wing_bg.png", true, false, {}, 48, true )
	end
	local have = {}
	for _, e in ipairs( EntityGetInRadiusWithTag( B.x, B.y, 400, "ex_base" ) ) do
		local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" )
		local name = c and ComponentGetValue2( c, "name" ) or EntityHasTag( e, "ex_base_decor" ) and "decor" or "workshop"
		if PROPS[name] and not EntityHasTag( e, "ex_base_v2" ) then EntityKill( e ) else have[name] = true; EX.set_hint( e ) end
	end
	local function put( name, file, x, y )
		if not have[name] then EX.set_hint( EntityLoad( "mods/extraction/files/entities/" .. file .. ".xml", x, y ) ) end
	end
	put( "workshop", "workshop", B.x, B.y )
	put( "decor", "base_decor", B.x, B.floor_y )
	for name, t in pairs( PROPS ) do put( name, t[1], B[t[2]], B.floor_y - ( t[3] or 0 ) ) end
	EX.hide_props()
end

local function tick_base( player )
	if GameGetFrameNum() % 20 ~= 0 then return end
	ensure_base()
	local gold, p = EX.get_gold( player ), EX.profile()
	if G( "KIT" ) == "1" then
		S( "KIT", 0 )
		local x, y = EntityGetTransform( player )
		for _, f in ipairs( { "starting_wand_rng", "starting_bomb_wand_rng", "pickup/potion_water" } ) do
			GamePickUpInventoryItem( player, EntityLoad( "data/entities/items/" .. f .. ".xml", x, y ), false )
		end
		EX.refresh( player )
		S( "MARK", 1 )
		return
	end
	if G( "MARK" ) == "1" then
		S( "MARK", 0 )
		for _, w in ipairs( EX.carried( player ).wands ) do
			for _, c in ipairs( EntityGetAllChildren( w ) or {} ) do EX.mark_free( c ) end
		end
	end
	EX.sync_perks( player )
	if p.restock or not p.conds then EX.refresh_board() end
	if p.restock then EX.stock_shop() end
	if gold ~= p.gold then p.gold = gold; EX.save() end
end

local function tick_sites( z, px, py )
	local s, changed = EX.sites(), false
	for _, st in ipairs( s ) do
		if not st.done and dist( px, py, st.x, st.y ) < 420 and DoesWorldExistAt( st.x - 60, st.y - 60, st.x + 60, st.y + 10 ) then
			if st.t ~= "exit" and st.t ~= "vault" and st.t ~= "cache" then
				if EX.open_site( z, st ) then st.done, changed = true, true end
			else st.done, changed = true, true end
			if st.t == "exit" then
				EntityLoad( "mods/extraction/files/entities/exit.xml", st.x, st.y - 20 )
			elseif st.t == "vault" then
				EX.spawn_guard( z, st.x, st.y - 12 )
				GamePrintImportant( "Хранилище", "Убей стража, чтобы забрать награду" )
			elseif st.t == "cache" then
				EX.drop_cache( z, st.x, st.y - 12 )
			end
		end
	end
	if G( "VAULT" ) == "dead" then
		for _, st in ipairs( s ) do
			if st.t == "vault" and DoesWorldExistAt( st.x - 60, st.y - 60, st.x + 60, st.y + 10 ) then
				S( "VAULT", "open" )
				EX.stat( "guards", 1 )
				EX.count( "guards" )
				EX.open_vault( z, st.x, st.y - 12 )
				GamePrintImportant( "Страж повержен", "Награда ждёт в хранилище" )
			end
		end
	end
	if changed then save_sites( s ) end
end

-- раз в секунду
local function tick_raid( player )
	if GameGetFrameNum() % 60 ~= 0 then return end
	local R, z = EX.raid_cfg(), EX.zone()
	local px, py = EntityGetTransform( player )
	local t = N( "TIME" ) + 1
	S( "TIME", t )
	SetRandomSeed( px + t, py + GameGetFrameNum() )
	tick_sites( z, px, py )
	EX.tick_events_slow( player, z, t )

	-- эвакуация
	local inside = EX.inside_exit( px, py )
	local pr = N( "PROGRESS" )
	if inside then
		if pr == 0 then GamePrintImportant( "Эвакуация началась", TF( "Продержись {1} секунд у портала", R.extract_time ) ) end
		pr = pr + 1
		if pr % R.extract_wave_every == 2 and pr < R.extract_time - 3 then spawn_wave( z, inside.x, inside.y - 20, z.wave ) end
		if pr >= R.extract_time then return EX.extract( player ) end
	else
		pr = math.max( 0, pr - 2 )
	end
	S( "PROGRESS", pr )

	-- тревога
	if t == R.danger_after - R.danger_warn and t >= R.danger_warn then GamePrintImportant( TF( "Тревога через {1} секунд", R.danger_warn ), EX.exit_hint( px, py ) ) end
	if t >= R.danger_after and ( t - R.danger_after ) % R.danger_every == 0 then
		local w = N( "WAVES" ) + 1
		S( "WAVES", w )
		if w == 1 then GamePrintImportant( "Тебя заметили", TF( "Дальше будет только хуже. {1}", EX.exit_hint( px, py ) ) ) end
		spawn_wave( z, px, py, z.wave + math.floor( w / 2 ) )
	end
	if t >= R.hunter_after and ( t - R.hunter_after ) % R.hunter_every == 0 then
		local x, y = FindFreePositionForBody( px + ( Random( 0, 1 ) * 2 - 1 ) * 180, py - 40, 0, 0, 10 )
		EntityLoad( EX.HUNTER, x or px, y or py - 100 )
		GamePrintImportant( "Охотник вышел на след", TF( "Беги к порталу. {1}", EX.exit_hint( px, py ) ) )
	end
end

function EX.tick()
	local player = EX.player()
	if not player then return end
	local st = EX.state()
	if GameGetFrameNum() % 30 == 0 then EX.forbid_wand_edit( player ) end
	if st == "base" then tick_base( player )
	elseif st == "travel" then tick_travel( player )
	elseif st == "raid" then
		if EX.tick_escape( player ) then return end
		EX.tick_loot( player )
		EX.tick_events( player )
		if EX.tick_descent( player ) then return end -- спуск важнее эвакуации, даже в ту же секунду
		tick_raid( player )
	end
end

function EX.start_run( player )
	if EX.state() ~= "" then return end
	S( "STATE", "base" )
	S( "COND", "" ); S( "DEPTH", 0 )
	S( "LOOK", LOOK )
	S( "MARK", 1 )
	local p = EX.profile()
	if p.in_raid then p.perks, p.in_raid = {}, false; p.report = { ok = false, left = true, back = EX.return_insured() }; EX.save() end -- бросил вылазку и начал новую игру = погиб
	SetPlayerSpawnLocation( EX.BASE.spawn_x, EX.BASE.y )
	EntityApplyTransform( player, EX.BASE.spawn_x, EX.BASE.y )
	EX.set_gold( player, EX.profile().gold )
	set_health( player, true )
end
