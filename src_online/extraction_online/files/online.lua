-- Общая вылазка по сети. Дописывается последним файлом Extraction и оборачивает его функции; сам Extraction о сети не знает.
-- Правила: мир и точки вылазки у всех одни, прогресс, золото и вещи у каждого свои. Хост решает спорное (кому достался тайник)
-- и меняет мир в два шага: сначала все убирают старое (prep), потом все строят новое (go).
local G, S, N = EX.G, EX.S, EX.N
local KEY_Y, KEY_N = 28, 17
local CALL_TIME = 20 * 60         -- сколько кадров ждать ответа на приглашение
local NEAR = 700                  -- игроки ближе этого считаются одной группой
local net = { peers = {}, beat = {}, own = {}, wait = {} }
EX.net = net -- для проверок

------------------------------------------------------------------ надписи
do
	local words, lang = nil, nil
	local tr = TR
	function TR( s )
		if lang ~= EX.lang then
			lang, words = EX.lang, {}
			local f = "mods/extraction_online/files/lang/" .. EX.lang .. ".lua"
			if EX.lang ~= "ru" then words = dofile( ModDoesFileExist( f ) and f or "mods/extraction_online/files/lang/en.lua" ) or {} end
		end
		return type( s ) == "string" and words[s] or tr( s )
	end
end

------------------------------------------------------------------ связь
local function cross( name, ... )
	local r = { pcall( CrossCall, name, ... ) }
	if r[1] then return unpack( r, 2 ) end
end

local function refresh()
	local me, host, list, mode, share = cross( "ex_net_info" )
	net.on = me ~= nil and me ~= ""
	if not net.on then return end
	net.me, net.host, net.mode, net.share, net.is_host = me, host, mode, share == "1", me == host
	net.peers = {}
	for id, e, name in string.gmatch( list, "([^\t\n]+)\t(%d+)\t([^\n]*)" ) do net.peers[id] = { e = tonumber( e ), name = name } end
end
local function name_of( id ) return net.peers[id] and net.peers[id].name or "?" end
local function each_other( f ) for id, p in pairs( net.peers ) do if id ~= net.me then f( id, p, net.beat[id] or {} ) end end end
-- молчит дольше пяти секунд: игра зависла или связь пропала, ждать его незачем. Кто ещё ни разу не ответил, тот загружается
local function silent( b ) return b.at ~= nil and GameGetFrameNum() - b.at > 300 end

local on = {}
local function handle( from, t ) if on[t.t] then on[t.t]( from, t ) end end
local function send( t ) cross( "ex_net_send", "T" .. EX.serialize( t ) ) end
-- всем, включая себя
local function deliver( t ) send( t ); handle( net.me, t ) end

function EX.net_own( e )
	for _, v in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do
		if ComponentGetValue2( v, "name" ) == "ew_gid_lid" then return ComponentGetValue2( v, "value_bool" ) end
	end
	return true
end

local function my_state() return EX.state() end
local function in_raid( b ) return b.st == "raid" and b.w == net.world and not silent( b ) end
local function going_in( b ) return b.st == "travel" and b.next == "raid" and b.w == net.world and not silent( b ) end
-- тело игрока; превращённого возвращаем в его облик
local function body()
	local p = EX.player()
	if not p then cross( "ex_net_unpoly" ); p = EX.player() end
	return p
end

-- рядом есть другой игрок вылазки с меньшим номером: врагов на группу зовёт он
function EX.net_quiet()
	if not net.on then return false end
	local x, y = EntityGetTransform( EX.player() )
	local quiet = false
	each_other( function( id, p, b )
		if in_raid( b ) and id < net.me and EntityGetIsAlive( p.e ) then
			local px, py = EntityGetTransform( p.e )
			if EX.dist( x, y, px, py ) < NEAR then quiet = true end
		end
	end )
	return quiet
end

------------------------------------------------------------------ кому достанется: fn( мне ли, кому ) вызывается один раз, когда хост решил
local function claim( key, fn )
	if not net.on then return fn( true, "" ) end
	if net.own[key] then return fn( net.own[key] == net.me, net.own[key] ) end
	if net.wait[key] then return end
	net.wait[key] = { fn = fn, at = GameGetFrameNum() }
	deliver( { t = "claim", w = net.world, key = key } )
end
function on.claim( from, t )
	if not net.is_host or t.w ~= net.world then return end
	net.own[t.key] = net.own[t.key] or from
	S( "NET_OWN", EX.serialize( net.own ) )
	deliver( { t = "grant", w = net.world, key = t.key, to = net.own[t.key] } )
end
-- хост мог перезапустить игру и не услышать
local function retry_claims()
	for key, w in pairs( net.wait ) do
		if GameGetFrameNum() - w.at > 180 then w.at = GameGetFrameNum(); send( { t = "claim", w = net.world, key = key } ) end
	end
end
function on.grant( _, t )
	if t.w ~= net.world then return end
	net.own[t.key] = t.to
	local w = net.wait[t.key]
	net.wait[t.key] = nil
	if w then w.fn( t.to == net.me, t.to ) end
	if t.key == "locked" or t.key == "wounded" then if t.to ~= net.me then EX.net_gone( t.key ) end end
end

------------------------------------------------------------------ добыча: содержимое точки создаёт один, остальные получают его по сети
for _, f in ipairs( { "drop_spells", "drop_strong", "drop_wand" } ) do
	local old = EX[f]
	EX[f] = function( ... ) if not EX.net_mute then return old( ... ) end end
end
local function once( f, prefix )
	local old = EX[f]
	EX[f] = function( z, x, y )
		claim( prefix .. math.floor( x ) .. "_" .. math.floor( y ), function( mine )
			if not mine then return end
			SetRandomSeed( x + GameGetFrameNum(), y )
			old( z, x, y )
		end )
	end
end

-- Постоянный номер врага в сети: не меняется, когда врага начинает вести другой игрок (сам враг при этом создаётся заново,
-- и всё, что мы к нему добавили, может пропасть). По номеру стража узнают все: он рассылается вместе с состоянием.
local function gid( e )
	for _, v in ipairs( EntityGetComponentIncludingDisabled( e, "VariableStorageComponent" ) or {} ) do
		if ComponentGetValue2( v, "name" ) == "ew_gid_lid" then return ComponentGetValue2( v, "value_string" ) end
	end
end
-- страж, пришедший по сети: те же свойства, что в EX.spawn_guard
local function set_guard( g )
	net.guard = g
	S( "NET_GUARD", g and not EX.zone().arena and g or "" ) -- его читает enemy_death_patch.lua
end
function on.guard( _, t ) if t.w == net.world then net.fresh = nil; set_guard( t.gid ) end end
local function dress_guard( e, z )
	EntityAddTag( e, "ex_guard" )
	if z.arena then return end
	local dm = EntityGetFirstComponentIncludingDisabled( e, "DamageModelComponent" )
	if z.guard.blood and dm then ComponentSetValue2( dm, "blood_material", z.guard.blood ) end
	local ai = z.guard.ai and EntityGetFirstComponentIncludingDisabled( e, "AnimalAIComponent" )
	if ai and EX.net_own( e ) then
		for k, v in pairs( z.guard.ai ) do ComponentSetValue2( ai, k, v ) end
		ComponentSetValue2( ai, "attack_ranged_frames_between", z.guard.shot_every )
	end
	EntityAddComponent2( e, "HealthBarComponent", {} )
	EntityAddComponent2( e, "LightComponent", { radius = 120, r = 255, g = 60, b = 60 } )
	EntityAddComponent2( e, "LuaComponent", { script_death = "mods/extraction/files/vault_death.lua", execute_every_n_frame = -1 } )
end
-- Сетевой номер появляется у стража через кадр, а уже через 16 кадров его может начать вести другой игрок, поэтому ловим номер сразу
for _, f in ipairs( { "spawn_guard", "spawn_boss" } ) do
	local old = EX[f]
	EX[f] = function( ... ) local e = old( ... ); net.fresh = e; set_guard( nil ); return e end
end
net.make_guard, net.make_boss = EX.spawn_guard, EX.spawn_boss
once( "drop_cache", "cache" ); once( "spawn_guard", "guard" ); once( "spawn_boss", "boss" ); once( "open_vault", "vault" )

-- чужой запертый тайник или раненый: убрать у себя
function EX.net_gone( kind )
	if kind == "locked" then S( "LOCKED", "open" ) end
	for _, st in ipairs( EX.sites() ) do if st.t == kind then st.gone, st.done = true, true end end
	EX.save_sites()
	for _, e in ipairs( EntityGetWithTag( "ex_raid_prop" ) or {} ) do
		local c = EntityGetFirstComponentIncludingDisabled( e, "InteractableComponent" )
		if c and ComponentGetValue2( c, "name" ) == kind then EntityKill( e ) end
	end
end
local site_label = EX.site_label
function EX.site_label( st ) if not st.gone then return site_label( st ) end end

local open_site = EX.open_site
function EX.open_site( z, st )
	if not net.on or st.t ~= "meteor" then return open_site( z, st ) end
	EX.net_mute = true
	local ok = open_site( z, st )
	EX.net_mute = nil
	if ok then
		local x, y = st.x, st.y
		claim( "meteor", function( mine )
			if not mine then return end
			SetRandomSeed( x + GameGetFrameNum(), y )
			EX.drop_strong( z.vault_lvl, x, y - 30 )
			EX.drop_spells( z, x, y - 14, EX.EVENTS.meteor.spells )
		end )
	end
	return ok
end

local tick_events = EX.tick_events
function EX.tick_events( player )
	local use = G( "USE" )
	local kind = string.match( use, "^(%a+):" )
	if net.on and ( kind == "locked" or kind == "wounded" ) and net.own[kind] ~= net.me then
		local can = kind == "wounded" or EX.keys_total() > 0 or EX.perk_on( "EX_PICK" ) and N( "PICKED" ) == 0
		if can then
			S( "USE", "" )
			claim( kind, function( mine, who )
				if mine then S( "USE", use ) else GamePrint( TF( kind == "locked" and "Тайник уже открыл игрок {1}" or "Раненого уже несёт игрок {1}", name_of( who ) ) ) end
			end )
		end
	end
	return tick_events( player )
end

local tick_slow = EX.tick_events_slow
function EX.tick_events_slow( player, z, t )
	if net.on and z.arena and G( "BOSS" ) == "dead" then
		if not net.own.bossloot then claim( "bossloot", function() end ) end
		if not net.own.bossloot then S( "BOSS", "wait" ) else EX.net_mute = net.own.bossloot ~= net.me or nil end
	elseif G( "BOSS" ) == "wait" and net.own.bossloot then
		S( "BOSS", "dead" )
		EX.net_mute = net.own.bossloot ~= net.me or nil
	end
	tick_slow( player, z, t )
	EX.net_mute = nil
end

-- посохи и враги. Как в loot.lua, но чужое не трогаем, а надбавку здоровья за глубину ставит net.lua в миг появления врага.
local SEEN = "ex_seen"
local tick_loot = EX.tick_loot
function EX.tick_loot( player )
	if not net.on then return tick_loot( player ) end
	local f = GameGetFrameNum()
	if f % 10 ~= 0 then return end
	local L, z = EX.LOOT, EX.zone()
	for _, e in ipairs( EX.carried( player ).wands ) do if not EntityHasTag( e, SEEN ) then EntityAddTag( e, SEEN ) end end
	for _, e in ipairs( EntityGetWithTag( "wand" ) ) do
		if not EntityHasTag( e, SEEN ) and EntityGetRootEntity( e ) == e and EX.net_own( e )
			and EntityGetFirstComponentIncludingDisabled( e, "AbilityComponent" ) and EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" )
			and not EntityGetFirstComponentIncludingDisabled( e, "ItemCostComponent" ) then
			local x, y = EntityGetTransform( e )
			SetRandomSeed( x + f, y + e )
			EntityKill( e )
			if Random( 1, 100 ) <= L.wand_chance then EX.drop_wand( z, x, y ) else EX.drop_spells( z, x, y, Random( L.spells_min, L.spells_max ) ) end
		end
	end
	if f % 30 ~= 0 then return end
	local x, y = EntityGetTransform( player )
	for _, e in ipairs( EntityGetInRadiusWithTag( x, y, 500, "enemy" ) ) do
		if not EntityHasTag( e, SEEN ) then
			EntityAddTag( e, SEEN )
			EntityAddComponent2( e, "LuaComponent", { script_death = "mods/extraction/files/enemy_death.lua", execute_every_n_frame = -1 } )
		end
		if EntityHasTag( e, "ex_guard" ) then if not net.guard and not net.fresh and gid( e ) then set_guard( gid( e ) ) end
		elseif net.guard and gid( e ) == net.guard then dress_guard( e, z ) end
	end
end

-- страж или босс погиб у одного - знают все в вылазке
local function watch( key )
	local v = G( key )
	if v == "dead" and net["said_" .. key] ~= net.world then
		net["said_" .. key] = net.world
		send( { t = "fell", w = net.world, key = key } )
	end
end
function on.fell( _, t )
	if t.w ~= net.world or my_state() ~= "raid" or ( t.key ~= "VAULT" and t.key ~= "BOSS" ) then return end
	net["said_" .. t.key] = net.world
	if G( t.key ) == "" then S( t.key, "dead" ) end
end

------------------------------------------------------------------ план вылазки составляет тот, кто позвал

local function make_plan( kind, index, depth, cond, members )
	local z, p = EX.ZONES[index], EX.profile()
	local _, _, d, h, mi, s = GameGetDateAndTimeUTC()
	local seed = ( ( ( ( d * 24 + h ) * 60 + mi ) * 60 + s ) * 37 + GameGetFrameNum() + p.raids * 7919 + EX.descents() * 104729 ) % 2000000000 + 1
	SetRandomSeed( seed % 100003, p.raids )
	if kind == "down" then cond = Random( 1, 100 ) <= EX.COND_CHANCE and EX.COND_LIST[Random( 1, #EX.COND_LIST )] or "" end
	local was = G( "COND" )
	S( "COND", cond )
	local extras = {}
	for _, x in ipairs( EX.plan_extras( index, kind == "down" ) ) do if x[1] ~= "grave" then extras[#extras+1] = x end end
	for id in pairs( members ) do
		local grave = p.grave and p.grave.zone
		if id ~= net.me then grave = net.beat[id] and net.beat[id].grave end
		if grave == index then extras[#extras+1] = { "grave", 500, 500, id } end
	end
	local start, sites = EX.plan_sites( z, EX.raid_cfg(), extras )
	for i, x in ipairs( extras ) do sites[#sites-#extras+i].owner = x[4] end
	S( "COND", was )
	return { kind = kind, seed = seed, index = index, depth = depth, cond = cond, start = start, sites = sites, members = members, event = G( "EVENT" ), meteor = N( "METEOR_AT" ) }
end

-- отпустить игрока в точку; дальше работает обычный tick_travel
local function travel( x, y, next_state )
	S( "TX", x ); S( "TY", y ); S( "NEXT", next_state ); S( "WAIT", 0 ); S( "OKAY", 0 )
	S( "STATE", "travel" )
end

-- личное состояние уровня
local function level_globals( plan )
	S( "ZONE", plan.index ); S( "PANEL", "" ); S( "TIME", 0 ); S( "PROGRESS", 0 ); S( "COND", plan.cond ); S( "VAULT", "" ); S( "DEPTH", plan.depth )
	S( "WAVES", 0 ); S( "HUNTERS", 0 ); S( "EXWAVE", 0 ); S( "GOODS", "" ); S( "EVENT", plan.event ); S( "METEOR_AT", plan.meteor )
	S( "BOSS", "" ); S( "USE", "" ); S( "GRAVE_FOUND", 0 ); S( "LOCKED", "" )
	S( "NET_HPMUL", 1 + plan.depth * EX.DEPTH.enemy_hp )
	EX.disarm()
	local mine = {}
	for _, st in ipairs( plan.sites ) do
		if st.t ~= "grave" or st.owner == net.me then mine[#mine+1] = { t = st.t, x = st.x, y = st.y, done = false } end
	end
	S( "SITES", EX.serialize( mine ) )
end

local function build_world( plan )
	SetWorldSeed( plan.seed )
	BiomeMapLoad_KeepPlayer( "mods/extraction/files/biome_map.lua", "mods/extraction/files/pixel_scenes.xml" )
	local a = EX.ZONES[plan.index].arena
	if a then LoadPixelScene( "mods/extraction/files/arena.png", "", a.x, a.y, "mods/extraction/files/arena_bg.png", true, false, {}, 50, true ) return end
	local function room( x, y ) LoadPixelScene( "mods/extraction/files/room.png", "", x - 260, y - 80, "", true, false, {}, 50, true ) end
	room( plan.start.x, plan.start.y )
	for _, st in ipairs( plan.sites ) do room( st.x, st.y ) end
end

-- личные сборы: то же, что в EX.launch
local function pack_up( player, index )
	local p = EX.profile()
	p.gold = math.max( 0, EX.get_gold( player ) - EX.ZONES[index].fee )
	p.raids, p.in_raid, p.buyback, p.restock = p.raids + 1, true, {}, true
	EX.note_insured( player ); EX.note_pack( player ); EX.forget()
	EX.sweep_floor()
	EX.save()
	EX.set_gold( player, 0 )
	for _, k in ipairs( { "KILLS", "KEYS", "PICKED", "ESCAPED", "ALLY" } ) do S( k, 0 ) end
	EX.reset_descent()
end

-- личная часть спуска: то же, что в EX.descend
local function go_down( player )
	EX.set_gold( player, math.floor( EX.get_gold( player ) * ( EX.cond().gold_mul or 1 ) ) )
	EX.close_level()
	S( "TTIME", EX.total_time() ); S( "LVL_KILLS", N( "KILLS" ) ); S( "DESCENTS", EX.descents() + 1 ); S( "HEAL", 1 )
	EX.clear_level( player )
end

------------------------------------------------------------------ смена мира: prep -> ready -> go

-- мир меняется, а игрок ещё в вылазке (был без связи): вылазка закрывается без наград, вещи остаются при нём
local function left_behind()
	local p, player = EX.profile(), EX.player()
	if not p.in_raid or not player then return end
	p.in_raid, p.insured = false, nil
	-- в вылазке кошелёк считает только найденное, а золото базы лежит в профиле
	p.gold = p.gold + EX.get_gold( player )
	EX.set_gold( player, p.gold )
	p.keys = ( p.keys or 0 ) + N( "KEYS" )
	EX.drop_ally( player )
	for _, w in ipairs( EX.carried( player ).wands ) do EX.set_insured( w, false ) end
	S( "KEYS", 0 ); S( "SITES", "" ); S( "PROGRESS", 0 ); S( "TIME", 0 ); S( "COND", "" ); S( "DEPTH", 0 )
	EX.reset_descent()
	EX.save()
	GamePrintImportant( "Отряд ушёл без тебя", "Ты на базе, вещи остались при тебе" )
end

function on.prep( _, t )
	if net.prep or t.w ~= net.world then return end
	local player = body()
	if not player then net.later = net.later or { t = t, at = GameGetFrameNum() }; return end
	net.later = nil
	local plan, st = t.plan, my_state()
	local home = st == "base" or st == "travel" and G( "NEXT" ) == "base"
	local going = plan.members[net.me] and ( plan.kind == "raid" and home or plan.kind == "down" and st == "raid" ) or false
	net.call = nil
	S( "PANEL", "" )
	local p = EX.profile()
	local before = { raids = p.raids, buyback = p.buyback, restock = p.restock }
	if going and plan.kind == "raid" then pack_up( player, plan.index )
	elseif going then go_down( player )
	else
		-- только что догнал отряд, а тот уже ушёл глубже (сообщения разминулись): вход отменяется, плата возвращается
		local j = net.joined
		if j and p.in_raid and j.w == net.world and GameGetFrameNum() - j.at < 900 then
			p.gold = p.gold + j.fee
			p.raids, p.buyback, p.restock = j.raids, j.buyback, j.restock
		end
		net.joined = nil
		left_behind(); EX.sweep_floor()
	end
	cross( "ex_net_clean" )
	local x, y = EntityGetTransform( player )
	travel( x, y, "base" )
	net.prep = { id = t.id, before = before, plan = plan, going = going, at = GameGetFrameNum(), ready = net.early and net.early.id == t.id and net.early.ready or {} }
	net.early = nil
end
-- «готов» может прийти раньше самого prep, если зовёт не хост
function on.ready( from, t )
	if net.prep and net.prep.id == t.id then net.prep.ready[from] = true
	else net.early = net.early and net.early.id == t.id and net.early or { id = t.id, ready = {} }; net.early.ready[from] = true end
end
-- смена мира не состоялась: все возвращаются на базу, вылазку закроет close_stray
function on.abort( _, t )
	if net.later and net.later.t.id == t.id then net.later = nil end
	if not net.prep or net.prep.id ~= t.id then return end
	local pr = net.prep
	net.prep = nil
	if pr.going and pr.plan.kind == "raid" then
		local p = EX.profile()
		p.gold = p.gold + EX.ZONES[pr.plan.index].fee
		p.raids, p.buyback, p.restock = pr.before.raids, pr.before.buyback, pr.before.restock
	end
	travel( EX.BASE.spawn_x, EX.BASE.y, "base" )
end
-- на базе открытой вылазки быть не может: иначе база запишет пустой кошелёк вместо своего золота
local function close_stray()
	if my_state() == "base" and not net.prep and EX.profile().in_raid then left_behind() end
end

local function enter( w, plan, going )
	net.world, net.plan, net.own, net.wait, net.guard, net.fresh = w, plan, {}, {}, nil, nil
	S( "NET_GUARD", "" ); S( "NET_WORLD", w ); S( "NET_PLAN", EX.serialize( plan ) ); S( "NET_OWN", "" )
	cross( net.is_host and "ex_net_number" or "ex_net_reset", w )
	build_world( plan )
	if going then
		level_globals( plan )
		S( "NET_WENT", w )
		travel( plan.start.x + ( tonumber( string.sub( net.me, -2 ), 16 ) or 0 ) % 5 * 8 - 16, plan.start.y - 8, "raid" )
		if plan.kind == "raid" then EX.set_health( EX.player(), true ) end
	else travel( EX.BASE.spawn_x, EX.BASE.y, "base" ) end
end
function on.go( _, t )
	local pr = net.prep
	net.prep, net.later = nil, nil
	if not body() then return end -- мир попросит on.need
	if not pr then left_behind(); EX.sweep_floor() end
	cross( "ex_net_clean" )
	enter( t.w, t.plan, pr and pr.going or false )
end

local function tick_prep()
	local pr = net.prep
	if not pr then return end
	S( "WAIT", 0 ) -- стоим на месте, пока хост не скажет строить мир
	local dt = GameGetFrameNum() - pr.at
	if dt == 6 then deliver( { t = "ready", id = pr.id } ) end
	if net.is_host and dt > 6 then
		local all = true
		for id in pairs( net.peers ) do if not pr.ready[id] then all = false end end
		if all or dt > 240 then
			cross( "ex_net_reset", net.world + 1 )
			deliver( { t = "go", w = net.world + 1, plan = pr.plan } )
		end
	elseif dt > 900 then deliver( { t = "abort", id = pr.id } ) end -- хост пропал
end

-- опоздавший к смене мира (только что вошёл или был без связи) просит план у хоста
-- Хост, начавший новую игру, наоборот, узнаёт мир у того, кто в нём остался (to).
function on.need( from, t )
	if ( t.to and t.to ~= net.me ) or not t.to and not net.is_host or net.prep or not net.plan then return end
	send( { t = "world", to = from, w = net.world, plan = net.plan, own = net.own } )
end
function on.world( _, t )
	if t.to ~= net.me or net.prep or t.w == net.world or not body() then return end
	left_behind()
	EX.sweep_floor()
	cross( "ex_net_clean" )
	enter( t.w, t.plan, false )
	net.own = t.own or {}
	S( "NET_OWN", EX.serialize( net.own ) )
end

------------------------------------------------------------------ приглашение: вылазка или спуск

local function voters( kind )
	local r = {}
	-- на вылазку ждём ответа ото всех, кто не в ней: только что вернувшийся или ещё загружающийся тоже ответит
	each_other( function( id, _, b )
		local inside = in_raid( b ) or going_in( b )
		if kind == "raid" and not inside and not silent( b ) or kind == "down" and inside then r[id] = true end
	end )
	return r
end
local function invite( kind, index, depth, cond )
	deliver( { t = "call", id = net.me .. GameGetFrameNum(), kind = kind, index = index, depth = depth, cond = cond } )
end
function on.call( from, t )
	if net.prep or net.call and net.call.by < from then return end -- позвали одновременно: у всех побеждает один и тот же
	local st, nxt = my_state(), G( "NEXT" )
	local inside = st == "raid" or st == "travel" and nxt == "raid"
	if from ~= net.me and inside ~= ( t.kind == "down" ) then return end
	net.call = { id = t.id, by = from, kind = t.kind, index = t.index, depth = t.depth, cond = t.cond, till = GameGetFrameNum() + CALL_TIME, votes = { [from] = true } }
	if from ~= net.me then GamePlaySound( "data/audio/Desktop/ui.bank", "ui/button_click", 0, 0 ) end
end
function on.vote( from, t ) if net.call and net.call.id == t.id then net.call.votes[from] = t.ok end end
function on.cancel( from, t )
	if not net.call or net.call.id ~= t.id then return end
	net.call = nil
	GamePrint( TF( "Сбор отменён: {1}", name_of( t.who or from ) ) )
end

local function tick_call()
	local c, f = net.call, GameGetFrameNum()
	if not c then return end
	if c.by ~= net.me then
		if f > c.till + 180 or not net.peers[c.by] then net.call = nil; return end
		if c.votes[net.me] == nil then
			local ok = InputIsKeyJustDown( KEY_Y ) and true or InputIsKeyJustDown( KEY_N ) and false
			if my_state() ~= "travel" and ( InputIsKeyJustDown( KEY_Y ) or InputIsKeyJustDown( KEY_N ) ) then EX.net_answer( ok ) end
		end
		return
	end
	if InputIsKeyJustDown( KEY_N ) then return deliver( { t = "cancel", id = c.id, who = net.me } ) end
	local who, all, no = voters( c.kind ), true, nil
	for id in pairs( who ) do
		if c.votes[id] == nil then all = false elseif c.votes[id] == false then no = id end
	end
	if c.kind == "down" then
		if no then return deliver( { t = "cancel", id = c.id, who = no } ) end
		if f > c.till or my_state() ~= "raid" then return deliver( { t = "cancel", id = c.id, who = net.me } ) end
		if not all then return end
	elseif not all and f <= c.till then return end
	if my_state() ~= ( c.kind == "raid" and "base" or "raid" ) then net.call = nil; return end
	local members = { [net.me] = true }
	for id in pairs( who ) do if c.votes[id] then members[id] = true end end
	deliver( { t = "prep", id = c.id, w = net.world, plan = make_plan( c.kind, c.index, c.depth, c.cond, members ) } )
end

-- ответ на приглашение
function EX.net_answer( ok )
	local c = net.call
	if not c or c.by == net.me or not EX.player() then return end
	if ok and c.kind == "raid" and EX.get_gold( EX.player() ) < EX.ZONES[c.index].fee then return GamePrint( "Не хватает золота" ) end
	deliver( { t = "vote", id = c.id, ok = ok } )
end

-- идёт ли уже вылазка в этом мире
local function raid_on()
	local r
	each_other( function( id, _, b ) if in_raid( b ) or going_in( b ) then r = b end end )
	return r
end

-- зайти в уже идущую вылазку, если ещё не был в ней
local function join( player )
	local plan, b = net.plan, raid_on()
	if EX.get_gold( player ) < EX.ZONES[plan.index].fee then return false, "Не хватает золота" end
	local p = EX.profile()
	net.joined = { at = GameGetFrameNum(), w = net.world, fee = EX.ZONES[plan.index].fee, raids = p.raids, buyback = p.buyback, restock = p.restock }
	pack_up( player, plan.index )
	level_globals( plan )
	S( "TIME", b.time or 0 ); S( "VAULT", b.vault and "open" or "" ); S( "BOSS", b.boss and "late" or "" )
	if b.vault then for _, st in ipairs( EX.sites() ) do if st.t == "vault" then st.done = true end end; EX.save_sites() end
	S( "NET_WENT", net.world )
	travel( plan.start.x, plan.start.y - 8, "raid" )
	EX.set_health( player, true )
	net.send_beat( true ) -- отряд сразу знает, что его догоняют, и не спустится без нас
	return true
end
function EX.net_can_join() return net.on and net.plan and net.plan.kind == "raid" and raid_on() ~= nil and N( "NET_WENT" ) ~= net.world end

local launch = EX.launch
function EX.launch( player, index )
	if not net.on then return launch( player, index ) end
	if net.prep then return false end
	if EX.net_can_join() then return join( player ) end
	if raid_on() then return false, "Напарники ещё в вылазке, дождись их" end
	if net.call then return false, "Уже идёт сбор отряда" end
	local z, p = EX.ZONES[index], EX.profile()
	if index > p.unlocked then return false, TF( "Сначала победи стража: {1}", EX.ZONES[p.unlocked].name ) end
	if EX.get_gold( player ) < z.fee then return false, "Не хватает золота" end
	invite( "raid", index, math.min( p.depth, p.depth_max ), p.conds and p.conds[index] or "" )
	return true
end

local descend = EX.descend
function EX.descend( player )
	if not net.on then return descend( player ) end
	if EX.state() ~= "raid" or net.prep or net.call then return false end
	local index, depth = EX.descent_target()
	if not index then return false end
	local far
	each_other( function( id, _, b ) if in_raid( b ) and not b.exit or going_in( b ) then far = id end end )
	if far then GamePrint( TF( "Спуститься можно только вместе. Ждём у портала: {1}", name_of( far ) ) ); return false end
	invite( "down", index, depth )
	return false
end

------------------------------------------------------------------ возвращение и смерть

local extract = EX.extract
function EX.extract( player )
	extract( player )
	if net.on then send( { t = "out" } ) end
end
function on.out( from ) GamePrint( TF( "{1} эвакуируется", name_of( from ) ) ) end
function on.died( from ) GamePrintImportant( TF( "{1} погибает", name_of( from ) ), "Вещи остались в могиле до следующей вылазки" ) end

local function die( player )
	S( "NET_DIED", 0 )
	S( "PANEL", "" )
	if my_state() ~= "raid" then EX.set_health( player, true ); return end
	local p = EX.profile()
	p.deaths = p.deaths + 1
	local note = EX.on_death( player )
	p.perks, p.in_raid = {}, false
	EX.drop_ally( player )
	local c = EX.carried( player )
	for _, l in ipairs( { c.wands, c.items, c.cards } ) do for _, e in ipairs( l ) do GameKillInventoryItem( player, e ) end end
	EX.refresh( player )
	EX.set_gold( player, p.gold )
	S( "SITES", "" ); S( "PROGRESS", 0 ); S( "TIME", 0 ); S( "COND", "" ); S( "DEPTH", 0 )
	EX.reset_descent()
	EX.save()
	EX.sync_perks( player )
	EX.set_health( player, true )
	S( "KIT", 1 ) -- стартовый набор выдаст tick_base
	travel( EX.BASE.spawn_x, EX.BASE.y, "base" )
	GamePrintImportant( "Снаряжение потеряно", note )
	send( { t = "died" } )
end

------------------------------------------------------------------ кадр

function net.send_beat( sure ) -- sure: дойдёт обязательно и по порядку
	local p, player = EX.profile(), EX.player() or net.peers[net.me] and net.peers[net.me].e -- превращённый - другая сущность
	if not player or not EntityGetIsAlive( player ) then return end
	local dm = EntityGetFirstComponentIncludingDisabled( player, "DamageModelComponent" )
	local x, y = EntityGetTransform( player )
	local st = my_state()
	cross( sure and "ex_net_send" or "ex_net_beat", "T" .. EX.serialize( { t = "hb", st = st, next = G( "NEXT" ), w = net.world, time = N( "TIME" ), grave = p.grave and p.grave.zone or false,
		hp = dm and ComponentGetValue2( dm, "hp" ) / math.max( 0.01, ComponentGetValue2( dm, "max_hp" ) ) or 1,
		exit = st == "raid" and EX.inside_exit( x, y ) ~= nil, vault = G( "VAULT" ) == "open", guard = net.guard,
		boss = G( "BOSS" ) ~= "" and G( "BOSS" ) ~= "wait", sees = #( EntityGetWithTag( "ex_guard" ) or {} ) > 0 } ) )
end
local function catch_guard()
	if not net.fresh then return end
	if not EntityGetIsAlive( net.fresh ) then net.fresh = nil; return end
	local g = gid( net.fresh )
	if g then deliver( { t = "guard", w = net.world, gid = g } ) end
end
function on.hb( from, t ) 
	t.at = GameGetFrameNum()
	net.beat[from] = t
	if t.w == net.world and t.guard and not net.fresh and not net.guard then set_guard( t.guard ) end
end

local function receive()
	for _ = 1, 60 do
		local from, s = cross( "ex_net_poll" )
		if not from then return end
		local kx, ky = string.match( s, "^key:(-?%d+):(-?%d+)" )
		if kx then
			local x, y = EntityGetTransform( EX.player() or net.peers[net.me].e )
			if my_state() == "raid" and EX.dist( x, y, tonumber( kx ), tonumber( ky ) ) < NEAR then EntityLoad( "mods/extraction/files/entities/key.xml", tonumber( kx ), tonumber( ky ) ) end
		elseif string.sub( s, 1, 1 ) == "T" then
			local t = EX.deserialize( string.sub( s, 2 ) )
			if type( t ) == "table" then handle( from, t ) end
		end
	end
end

net.world = N( "NET_WORLD" )
net.plan = G( "NET_PLAN" ) ~= "" and EX.deserialize( G( "NET_PLAN" ) ) or nil
net.own = G( "NET_OWN" ) ~= "" and EX.deserialize( G( "NET_OWN" ) ) or {}
if ModSettingGet( "extraction_online.copied" ) then -- копия одиночного прогресса: брошенной вылазки в ней быть не должно
	ModSettingRemove( "extraction_online.copied" )
	EX.profile().in_raid = false
	EX.save()
end

-- Страж или босс исчез, не погибнув (редко, но тогда хранилище не открыть): если его пять секунд не видит никто, ставим снова, один раз
local function find_guard()
	local z = EX.zone()
	local kind, key = z.arena and "boss" or "vault", z.arena and "BOSS" or "VAULT"
	local site
	for _, st in ipairs( EX.sites() ) do if st.t == kind and st.done then site = st end end
	local seen = #( EntityGetWithTag( "ex_guard" ) or {} ) > 0
	each_other( function( _, _, b ) if in_raid( b ) and b.sees then seen = true end end )
	local x, y = EntityGetTransform( EX.player() )
	-- заявка на самого стража ещё не решена (хост молчит) - значит, он и не появлялся
	local first = site and kind .. math.floor( site.x ) .. "_" .. math.floor( z.arena and site.y or site.y - 12 )
	first = first and string.gsub( first, "^vault", "guard" )
	if not site or not net.own[first] or net.wait[first] or seen or G( key ) ~= "" or net.own.again or EX.dist( x, y, site.x, site.y ) > 400 then net.alone = 0; return end
	net.alone = ( net.alone or 0 ) + 1
	if net.alone < 5 then return end
	net.alone = 0
	claim( "again", function( mine )
		if not mine then return end
		SetRandomSeed( x + GameGetFrameNum(), y )
		if z.arena then net.make_boss( z, site.x, site.y ) else net.make_guard( z, site.x, site.y - 12 ) end
	end )
end

local function net_tick()
	local f = GameGetFrameNum()
	if f % 10 == 0 or not net.on then refresh() end
	if not net.on then return end
	receive()
	if net.later then -- смена мира пришла, пока тело ещё не вернулось
		if f - net.later.at > 200 then net.later = nil else on.prep( nil, net.later.t ) end
	end
	local player = EX.player()
	if player and G( "NET_DIED" ) == "1" then die( player ) end
	if player then close_stray() end
	if player and f % 60 == 30 and my_state() == "raid" then find_guard() end
	catch_guard()
	if player and f % 30 == 15 and my_state() == "raid" and EX.zone().arena then cross( "ex_net_reread" ) end
	if f % 60 == 45 then retry_claims() end
	if f % 30 == 0 then net.send_beat() end
	if my_state() == "raid" then watch( "VAULT" ); watch( "BOSS" ) end
	tick_call()
	tick_prep()
	if f % 60 == 0 and not net.prep then
		local ask
		if net.is_host then each_other( function( id, _, b ) if ( b.w or 0 ) > net.world then ask = id end end )
		else local h = net.beat[net.host]; if h and h.w ~= net.world and h.w > 0 then ask = net.host end end
		net.apart = ask and ( net.apart or 0 ) + 1 or 0
		if net.apart >= 4 then net.apart = 0; send( { t = "need", to = ask } ) end
	end
	if not net.warned and f > 300 then
		net.warned = true
		if net.mode ~= "local_health" then GamePrintImportant( "Extraction Online", "В настройках прокси выбери режим Local health" ) end
		if net.share then GamePrintImportant( "Extraction Online", "В настройках прокси выключи общее золото (Share gold)" ) end
	end
end

local tick = EX.tick
function EX.tick()
	net_tick()
	return tick()
end

------------------------------------------------------------------ экран

local C = UI.C
local function hud_squad()
	local rows = {}
	local px, py = EntityGetTransform( EX.player() )
	each_other( function( id, p, b )
		local r = { name = UI.fit( p.name, 80 ), hp = b.hp or 1 }
		if in_raid( b ) and my_state() == "raid" and EntityGetIsAlive( p.e ) then
			local x, y = EntityGetTransform( p.e )
			r.dx, r.dy = x - px, y - py
			r.s = b.exit and "у портала" or TF( "{1} м", math.floor( EX.dist( x, y, px, py ) / 10 ) )
			r.c = b.exit and C.good or C.text
		else
			r.s = silent( b ) and "нет связи" or b.st == "raid" and "в вылазке" or b.st == "base" and "на базе" or "в пути"
			r.c = C.dim
		end
		rows[#rows+1] = r
	end )
	if #rows == 0 then return end
	table.sort( rows, function( a, b ) return a.name < b.name end )
	local w, y0 = 150, 186
	UI.panel( 18, y0, w, math.min( #rows, 6 ) * 15 + 7, "hud", 80 )
	for i = 1, math.min( #rows, 6 ) do
		local r, y = rows[i], y0 + 4 + ( i - 1 ) * 15
		UI.text( 24, y, r.name, C.white )
		UI.bar( 24, y + 10, 76, 2, math.max( 0, math.min( 1, r.hp ) ), r.hp < 0.3 and C.bad or C.good, { 0.2, 0.17, 0.17 } )
		UI.text( w - ( r.dx and 0 or -11 ), y, r.s, r.c, { al = "r" } )
		if r.dx and r.dx * r.dx + r.dy * r.dy > 2500 then UI.arrow( w + 4, y + 1, r.dx, r.dy, { 0.6, 0.85, 1 } ) end
	end
end

local function hud_call()
	local c = net.call
	if not c then return end
	local left = math.max( 0, math.ceil( ( c.till - GameGetFrameNum() ) / 60 ) )
	local where = TR( EX.ZONES[c.index].name ) .. ( c.depth > 0 and TF( ", глубина {1}", c.depth ) or "" ) .. ( EX.CONDS[c.cond or ""] and " - " .. TR( EX.CONDS[c.cond].name ) or "" )
	local a, b, col
	if c.by == net.me then
		local yes, n = 1, 1
		for id in pairs( voters( c.kind ) ) do n = n + 1; if c.votes[id] then yes = yes + 1 end end
		a, b, col = TF( "Собираем отряд: {1}", where ), TF( "Готовы: {1} из {2},  ещё {3} с,  N - отменить", yes, n, left ), C.dim
	else
		a = TF( c.kind == "raid" and "{1} зовёт в вылазку: {2}" or "{1} зовёт глубже: {2}", name_of( c.by ), where )
		if c.votes[net.me] == nil then b, col = TF( c.kind == "raid" and "Y - иду,  N - останусь на базе,  ещё {1} с" or "Y - спускаюсь,  N - нет,  ещё {1} с", left ), C.white
		else b, col = c.votes[net.me] and "Ждём остальных" or "Ты остаёшься", C.dim end
	end
	local fee = c.kind == "raid" and c.by ~= net.me and EX.ZONES[c.index].fee or 0
	if fee > 0 then a = a .. " (" .. TF( "{1} золота", fee ) .. ")" end
	local w = math.max( UI.tw( a ), UI.tw( b ) ) + 24
	local x, y = UI.W / 2 - w / 2, my_state() == "raid" and 128 or 5
	UI.panel( x, y, w, 30, "window", 12 )
	UI.text( UI.W / 2, y + 5, a, C.gold, { al = "c", z = 5 } )
	UI.text( UI.W / 2, y + 16, b, col, { al = "c", z = 5 } )
end

local finish = UI.finish
function UI.finish( ... )
	local st = my_state()
	if net.on and ( st == "base" or st == "raid" ) then
		if G( "PANEL" ) == "" and not GameIsInventoryOpen() then hud_squad() end
		hud_call()
	end
	return finish( ... )
end
