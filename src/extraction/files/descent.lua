-- Спуск глубже прямо из вылазки: у заряженного портала можно уйти с добычей или рискнуть всем ради большей награды.
-- Сам переход мира - EX.descend (raid.lua), здесь правила, счётчики всей вылазки и кнопка E.
EX.DESCENT = {
	charge = 8,       -- сколько секунд держать портал, чтобы открылся спуск (но не больше половины эвакуации)
	arm = 4,          -- сколько секунд ждём второе нажатие E
	max_depth = 8,
	sooner = 0.8,     -- тревога и охотник приходят раньше: множитель за каждый спуск
	sooner_min = 45,  -- но не раньше этой секунды
	gold = 0.5,       -- прибавка к вынесенному золоту за каждый спуск
	heal = 0.3,       -- доля здоровья при прибытии на новый уровень
	heal_boon = 0.6,  -- с наградой «breath»
}
local D = EX.DESCENT
local KEY_E = 8
-- счётчики всей вылазки, копятся по уровням
local COUNTERS = { "guards", "bosses", "locked", "saved", "meteors", "bought", "graves" }

local function G( k, d ) return EX.G( k, d ) end
local function S( k, v ) EX.S( k, v ) end
local function N( k, d ) return EX.N( k, d ) end

function EX.descents() return N( "DESCENTS" ) end
-- TIME считается заново на каждом уровне, TTIME - время пройденных уровней
function EX.total_time() return N( "TTIME" ) + N( "TIME" ) end

function EX.count( key, n ) S( "CNT_" .. key, N( "CNT_" .. key ) + ( n or 1 ) ) end
function EX.counted( key ) return N( "CNT_" .. key ) end

-- при старте вылазки и после неё
function EX.reset_descent()
	S( "DESCENTS", 0 ); S( "TTIME", 0 ); S( "LEVELS", "" ); S( "LVL_KILLS", 0 ); S( "GUARD_ZONE", 0 ); S( "HEAL", 0 )
	for _, k in ipairs( COUNTERS ) do S( "CNT_" .. k, 0 ) end
end

-- во сколько начинаются тревога и охотник на этом уровне
function EX.sooner( v )
	local n = EX.descents()
	if n == 0 then return v end
	return math.max( D.sooner_min, math.floor( v * D.sooner ^ n ) )
end

function EX.charge_time() return math.min( D.charge, math.floor( EX.raid_cfg().extract_time / 2 ) ) end

------------------------------------------------------------------ уровни

function EX.levels()
	local raw = G( "LEVELS" )
	return raw ~= "" and EX.deserialize( raw ) or {}
end

-- уровень пройден (спуск или эвакуация): запоминаем, что на нём было
function EX.close_level()
	local zone, vault = N( "ZONE", 1 ), G( "VAULT" )
	if vault == "dead" then -- страж убит, а хранилище ещё не успело открыться
		S( "VAULT", "open" )
		EX.stat( "guards", 1 )
		EX.count( "guards" )
	end
	if vault ~= "" then S( "GUARD_ZONE", math.max( zone, N( "GUARD_ZONE" ) ) ) end
	local l = EX.levels()
	l[#l+1] = { zone = zone, depth = EX.depth(), kills = N( "KILLS" ) - N( "LVL_KILLS" ), guards = vault ~= "" and 1 or 0, cond = G( "COND" ), time = N( "TIME" ) }
	S( "LEVELS", EX.serialize( l ) )
end

-- итог всей вылазки для заданий и убежища; вызывать после EX.close_level и EX.finish_events
function EX.raid_result( loot, keys )
	local r = { time = EX.total_time(), kills = N( "KILLS" ), loot = loot, zone = N( "ZONE", 1 ), depth = EX.depth(), descents = EX.descents(),
		cond = false, vault = N( "GUARD_ZONE" ) > 0, keys = keys or 0, levels = EX.levels() }
	for _, l in ipairs( r.levels ) do if l.cond ~= "" then r.cond = true end end
	for _, k in ipairs( COUNTERS ) do r[k] = EX.counted( k ) end
	return r
end

-- за каждый спуск - сильное заклинание; добавляется и в отчёт
function EX.descent_reward( player, report )
	local n = EX.descents()
	if n == 0 then return end
	SetRandomSeed( GameGetFrameNum() % 100003, EX.profile().raids + 17 )
	for _ = 1, n do
		local id = EX.spell_of_level( EX.strong_lvl( EX.zone().vault_lvl ) )
		if id then
			EX.grant( player, EX.new_card( id ) )
			EX.report_add( report, id )
		end
	end
end

------------------------------------------------------------------ портал

-- открытый портал, в круге которого стоит точка
function EX.inside_exit( px, py )
	local radius = EX.raid_cfg().extract_radius
	for _, st in ipairs( EX.sites() ) do
		if st.t == "exit" and st.done and EX.dist( px, py, st.x, st.y - 20 ) < radius then return st end
	end
end

-- куда ведёт спуск: номер зоны и глубина; nil - некуда
function EX.descent_target()
	local i, depth = N( "ZONE", 1 ), EX.depth()
	if EX.zone().arena then return nil end
	local nxt = EX.ZONES[i+1]
	if nxt and not nxt.arena and ( i + 1 <= EX.profile().unlocked or G( "VAULT" ) ~= "" ) then return i + 1, depth end
	if depth + 1 > D.max_depth then return nil end
	return i, depth + 1
end

local armed -- кадр первого нажатия E

function EX.disarm() armed = nil end

-- что показать у портала: nil, если игрок не у портала или это арена
function EX.descent_info( player )
	local px, py = EntityGetTransform( player )
	if EX.zone().arena or not EX.inside_exit( px, py ) then return nil end
	local index, depth = EX.descent_target()
	return {
		index = index, depth = depth,
		left = math.max( 0, EX.charge_time() - N( "PROGRESS" ) ),
		armed = armed ~= nil and GameGetFrameNum() - armed <= D.arm * 60,
		mult = 1 + D.gold * ( EX.descents() + 1 ),
	}
end

-- каждый кадр в вылазке; true - начался спуск
function EX.tick_descent( player )
	local info = EX.descent_info( player )
	if not info or not info.index or info.left > 0 then armed = nil; return false end
	if not info.armed then armed = nil end
	if G( "PANEL" ) ~= "" or GameIsInventoryOpen() then armed = nil; return false end
	if not InputIsKeyJustDown( KEY_E ) then return false end
	if not armed then
		armed = GameGetFrameNum()
		UI.click()
		return false
	end
	armed = nil
	return EX.descend( player )
end

------------------------------------------------------------------ переход

-- всё, что остаётся на прежнем уровне: враги, реквизит и брошенные вещи не должны переехать в новый мир
function EX.clear_level( player )
	for _, tag in ipairs( { "enemy", "ex_exit", "ex_raid_prop", "ex_key", "projectile" } ) do
		for _, e in ipairs( EntityGetWithTag( tag ) or {} ) do
			if e ~= player and EntityGetRootEntity( e ) == e then EntityKill( e ) end
		end
	end
	local x, y = EntityGetTransform( player )
	for _, e in ipairs( EntityGetInRadius( x, y, 700 ) or {} ) do
		if e ~= player and EntityGetRootEntity( e ) == e and EntityGetFirstComponentIncludingDisabled( e, "ItemComponent" ) then EntityKill( e ) end
	end
end

-- по прибытии: новый потолок здоровья (условие могло смениться) и передышка
function EX.arrive_heal( player )
	S( "HEAL", 0 )
	EX.set_health( player, false )
	local dm = EntityGetFirstComponentIncludingDisabled( player, "DamageModelComponent" )
	if not dm then return end
	local max, part = EX.max_hp(), EX.boon and EX.boon( "breath" ) and D.heal_boon or D.heal
	ComponentSetValue2( dm, "hp", math.min( max, ComponentGetValue2( dm, "hp" ) + max * part ) )
end
