local by_id = {}
for _, q in ipairs( EX.QUESTS ) do by_id[q.id] = q end

function EX.boon( id )
	local b = EX.profile().boons
	return b and b[id] == true or false
end

local function state( id )
	local p = EX.profile()
	p.quests = p.quests or {}
	local s = p.quests[id]
	if not s then s = { step = 1, n = 0 }; p.quests[id] = s end
	return s
end

local function current( q )
	local s = state( q.id )
	return q.steps[s.step], s
end

local function need( g ) return g.t == "time" and 1 or g.n or 1 end

local function fits( g, id )
	if g.min then return EX.spell_level( id ) >= g.min end
	local cat = EX.ORDERS.cats[g.cat]
	if cat.type then local a = EX.action( id ); return a ~= nil and a.type == _G[cat.type] end
	for _, s in ipairs( cat.ids ) do if string.find( id, s, 1, true ) then return true end end
	return false
end

function EX.quest_items( player, g )
	if type( g ) == "string" then local q = by_id[g]; g = q and current( q ); g = g and g.goal end
	local r = {}
	if not g or g.t ~= "bring" or not player then return r end
	for _, s in ipairs( EX.spell_pool( player ) ) do
		if fits( g, s.it.id ) then s.v = EX.item_value( s.it ); r[#r+1] = s end
	end
	table.sort( r, function( a, b ) if a.v ~= b.v then return a.v < b.v end return a.it.id < b.it.id end )
	for i = #r, need( g ) + 1, -1 do r[i] = nil end
	return r
end

local function have( g, s, player )
	if g.t == "build" then return EX.hide_level and EX.hide_level( g.id ) or 0 end
	if g.t == "bring" then return #EX.quest_items( player, g ) end
	return s.n or 0
end

local function is_ready( g, s, player ) return have( g, s, player ) >= need( g ) end

local ZONE_NAME = function( i ) return TF( "\"{1}\"", EX.ZONES[i].name ) end
local BUILD_NAME = { alchemy = "the alchemy lab" }

function EX.quest_text( g )
	local n, t = need( g ), g.t
	if t == "kills" then
		if g.zone then return TF( "Kill enemies in {1}: {2}", ZONE_NAME( g.zone ), n ) end
		if g.min then return TF( "Kill enemies in {1} and beyond: {2}", ZONE_NAME( g.min ), n ) end
		return TF( "Kill enemies: {1}", n )
	elseif t == "guards" then return TF( "Kill vault guards: {1}", n )
	elseif t == "bosses" then return n == 1 and "Defeat the Master of the Lair and return" or TF( "Defeat the Master of the Lair: {1}", n )
	elseif t == "locked" then return TF( "Open locked caches: {1}", n )
	elseif t == "saved" then return TF( "Carry out the wounded: {1}", n )
	elseif t == "meteors" then return TF( "Reach meteorites: {1}", n )
	elseif t == "events" then return TF( "Save the wounded or reach a meteorite: {1}", n )
	elseif t == "bought" then return TF( "Buy something from the wandering trader: {1}", n )
	elseif t == "gold" then return TF( g.one and "Carry out gold in one raid: {1}" or "Carry out gold in total: {1}", n )
	elseif t == "extract" then
		if ( g.z or 1 ) <= 1 then return TF( "Return from a raid alive, times: {1}", n ) end
		return TF( "Return from {1} or beyond, times: {2}", ZONE_NAME( g.z ), n )
	elseif t == "cond" then return TF( "Return from a raid with a condition, times: {1}", n )
	elseif t == "descents" then return TF( "Descend deeper in one raid, times: {1}", n )
	elseif t == "depth" then return TF( "Return from depth {1} or more", n )
	elseif t == "time" then
		return TF( "Return in less than {1}", string.format( "%d:%02d", math.floor( g.sec / 60 ), g.sec % 60 ) ) .. ( g.z and TF( ", zone {1} and beyond", ZONE_NAME( g.z ) ) or "" )
	elseif t == "build" then
		local name = BUILD_NAME[g.id] or g.id
		return n == 1 and TF( "Build {1} in the hideout", name ) or TF( "Upgrade {1} in the hideout to level {2}", name, n )
	elseif t == "brew" then return TF( "Brew potions: {1}", n )
	elseif t == "merge" then return TF( "Merge spells in the cauldron, times: {1}", n )
	elseif t == "order" then return TF( "Complete orders from the board: {1}", n )
	elseif t == "sell" then return TF( "Sell spells to the trader: {1}", n )
	elseif t == "bring" then
		if g.min then return TF( "Hand over spells of level {1} and above: {2}", g.min, n ) end
		return TF( "Hand over some {1}: {2}", EX.ORDERS.cats[g.cat].name, n )
	end
	return t
end

local FIELD = { guards = "guards", bosses = "bosses", locked = "locked", saved = "saved", meteors = "meteors", bought = "bought" }
local function levels( r ) return r.levels or { { zone = r.zone, depth = r.depth, kills = r.kills } } end

local function gain( g, r )
	local maxz, maxd = r.zone or 1, r.depth or 0
	for _, l in ipairs( levels( r ) ) do maxz, maxd = math.max( maxz, l.zone or 1 ), math.max( maxd, l.depth or 0 ) end
	local t = g.t
	if t == "kills" then
		if not g.zone and not g.min then return r.kills or 0 end
		local n = 0
		for _, l in ipairs( levels( r ) ) do
			if ( not g.zone or l.zone == g.zone ) and ( not g.min or ( l.zone or 0 ) >= g.min ) then n = n + ( l.kills or 0 ) end
		end
		return n
	elseif FIELD[t] then return tonumber( r[FIELD[t]] ) or 0
	elseif t == "events" then return ( tonumber( r.saved ) or 0 ) + ( tonumber( r.meteors ) or 0 )
	elseif t == "gold" then return r.loot or 0, g.one
	elseif t == "extract" then return maxz >= ( g.z or 1 ) and 1 or 0
	elseif t == "cond" then return r.cond and 1 or 0
	elseif t == "descents" then return r.descents or 0, true
	elseif t == "depth" then return maxd, true
	elseif t == "time" then return ( r.time or 1e9 ) <= g.sec and maxz >= ( g.z or 1 ) and 1 or 0
	end
	return 0
end

function EX.quest_raid( r )
	local done, changed = 0, false
	for _, q in ipairs( EX.QUESTS ) do
		local step, s = current( q )
		if step then
			local g = step.goal
			if g.t ~= "bring" and g.t ~= "build" and not is_ready( g, s ) then
				local v, best = gain( g, r )
				local n = best and math.max( s.n or 0, v ) or ( s.n or 0 ) + v
				n = math.min( n, need( g ) )
				if n ~= s.n then s.n, changed = n, true end
				if is_ready( g, s ) then done = done + 1 end
			end
		end
	end
	if changed then EX.save() end
	return done
end

function EX.quest_event( key, n, data )
	n = n or 1
	local card = not data or not data.it or data.it.kind == "card"
	local changed = false
	for _, q in ipairs( EX.QUESTS ) do
		local step, s = current( q )
		local g = step and step.goal
		if g and not is_ready( g, s ) then
			if g.t == key and ( key == "brew" or key == "merge" or key == "order" or key == "sell" ) then
				if key ~= "sell" or ( card and not ( data and data.value and data.value <= 0 ) ) then
					s.n, changed = math.min( need( g ), ( s.n or 0 ) + n ), true
				end
			elseif g.t == "sell" and key == "buy" and data and data.buyback and card and ( s.n or 0 ) > 0 then
				s.n, changed = math.max( 0, s.n - n ), true
			end
		end
	end
	if changed then EX.save() end
end

function EX.quest_ready()
	local player = EX.player()
	for _, q in ipairs( EX.QUESTS ) do
		local step, s = current( q )
		if step and is_ready( step.goal, s, player ) then return true end
	end
	return false
end

function EX.quest_wants()
	local w = {}
	for _, q in ipairs( EX.QUESTS ) do
		local step, s = current( q )
		if step then
			local g = step.goal
			if not is_ready( g, s ) then
				if g.t == "bought" then w.trader = true
				elseif g.t == "saved" then w.wounded = true
				elseif g.t == "meteors" then w.meteor = true
				elseif g.t == "events" then w.wounded, w.meteor = true, true
				elseif g.t == "locked" then w.locked = true end
			end
		end
	end
	return w
end

local D = "mods/extraction/files/ui/"
local KEY_ICON = "data/items_gfx/key.png"

local function perk_name( id )
	local d = EX.perk_data( id )
	return d and GameTextGetTranslatedOrNot( d.ui_name ) or id
end

function EX.quest_describe( w )
	if w.t == "gold" then return { t = w.t, n = w.n, name = TF( "{1} gold", w.n ), short = TF( "{1} gold", w.n ), icon = D .. "coin.png" }
	elseif w.t == "keys" then local s = EX.plural( w.n, "key|keys" ); return { t = w.t, n = w.n, name = s, short = s, icon = KEY_ICON }
	elseif w.t == "spell" then return { t = w.t, lvl = w.lvl, name = TF( "Random level {1} spell", w.lvl ), short = TF( "Lvl {1} spell", w.lvl ), special = w.lvl >= 7 }
	elseif w.t == "perk" then
		local d = EX.perk_data( w.id )
		return { t = w.t, id = w.id, name = TF( "Perk \"{1}\" for {2}", perk_name( w.id ), EX.plural( EX.PERKS.raids, "raid|raids" ) ), short = TF( "Perk \"{1}\"", perk_name( w.id ) ),
			icon = d and d.ui_icon, desc = d and GameTextGetTranslatedOrNot( d.ui_description ) }
	elseif w.t == "boon" then
		local b = EX.BOONS[w.id]
		return { t = w.t, id = w.id, name = TF( "Forever \"{1}\": {2}", b.name, b.desc ), short = b.name, desc = b.desc, icon = D .. "q_boon.png", special = true }
	elseif w.t == "wand" then
		local it = EX.QUEST_WANDS[w.id]
		return { t = w.t, id = w.id, it = it, name = TF( "Wand \"{1}\": 10 slots, always crits", it.item.item_name ), short = TF( "\"{1}\"", it.item.item_name ), special = true }
	end
end

local function copy( v )
	if type( v ) ~= "table" then return v end
	local r = {}
	for k, x in pairs( v ) do r[k] = copy( x ) end
	return r
end

local function add_gold( player, n )
	local p = EX.profile()
	p.gold = EX.get_gold( player ) + n
	EX.set_gold( player, p.gold )
end

local function give_reward( player, w )
	local p = EX.profile()
	if w.t == "gold" then add_gold( player, w.n )
	elseif w.t == "keys" then p.keys = ( p.keys or 0 ) + w.n
	elseif w.t == "spell" then
		local id = EX.spell_of_level( w.lvl )
		if id then
			local it = EX.new_card( id )
			EX.grant( player, it )
			return EX.item_name( it )
		end
		add_gold( player, w.lvl * 100 )
		return TF( "{1} gold", w.lvl * 100 )
	elseif w.t == "perk" then
		local a = EX.active_perk( w.id )
		if a then a.left = a.left + EX.PERKS.raids
		elseif EX.perk_offer( w.id ) then p.perks[#p.perks+1] = { id = w.id, left = EX.PERKS.raids }
		else
			local price = 400
			for _, c in ipairs( EX.PERKS.list ) do if c.id == w.id then price = c.price end end
			add_gold( player, price )
			return TF( "{1} gold instead of the perk", price )
		end
		EX.save()
		EX.sync_perks( player )
	elseif w.t == "boon" then
		p.boons = p.boons or {}
		p.boons[w.id] = true
	elseif w.t == "wand" then EX.grant( player, copy( EX.QUEST_WANDS[w.id] ) )
	end
	return TR( EX.quest_describe( w ).short )
end

function EX.quest_claim( player, chain )
	local q = by_id[chain]
	if not q then return false, "There is no such chain" end
	local step, s = current( q )
	if not step then return false, "The chain is already complete" end
	if EX.state() == "raid" then return false, "Rewards are given at the base" end
	local g = step.goal
	local items = g.t == "bring" and EX.quest_items( player, g )
	if not ( items and #items >= need( g ) or not items and is_ready( g, s, player ) ) then return false, "The quest isn't complete yet" end
	for _, it in ipairs( items or {} ) do EX.pool_remove( player, it ) end
	SetRandomSeed( GameGetFrameNum() % 100003, s.step * 31 + #q.id + EX.profile().raids * 7 )
	local got = {}
	for _, w in ipairs( step.reward ) do got[#got+1] = give_reward( player, w ) end
	s.step, s.n = s.step + 1, 0
	EX.save()
	return true, TF( "Reward: {1}", table.concat( got, ", " ) )
end

function EX.quest_list( player )
	local r = {}
	for _, q in ipairs( EX.QUESTS ) do
		local step, s = current( q )
		local e = { id = q.id, name = q.name, icon = D .. q.icon .. ".png", total = #q.steps, step = math.min( s.step, #q.steps ), finished = not step, speech = step and step.text or q.done, rewards = {}, final = {}, earned = {}, goals = {} }
		for i, st in ipairs( q.steps ) do e.goals[i] = EX.quest_text( st.goal ) end
		for _, w in ipairs( q.steps[#q.steps].reward ) do e.final[#e.final+1] = EX.quest_describe( w ) end
		if step then
			local g = step.goal
			e.text, e.need, e.goal = e.goals[s.step], need( g ), g
			e.have = math.min( have( g, s, player ), e.need )
			e.ready = e.have >= e.need
			if g.t == "bring" then e.items = EX.quest_items( player, g ) end
			for _, w in ipairs( step.reward ) do e.rewards[#e.rewards+1] = EX.quest_describe( w ) end
		else
			local by, sum = {}, {}
			for _, st in ipairs( q.steps ) do
				for _, w in ipairs( st.reward ) do
					if w.t == "gold" or w.t == "keys" then
						if not by[w.t] then by[w.t] = { t = w.t, n = 0 }; sum[#sum+1] = by[w.t] end
						by[w.t].n = by[w.t].n + w.n
					else sum[#sum+1] = w end
				end
			end
			for _, w in ipairs( sum ) do e.earned[#e.earned+1] = EX.quest_describe( w ) end
		end
		r[#r+1] = e
	end
	return r
end
