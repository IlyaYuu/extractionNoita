-- Окна и HUD. Детали - в ui_kit.lua, разделы базы - в ui_pages.lua
local C, D, INV = UI.C, UI.DIR, UI.INV
local KEY_B, KEY_E, KEY_G, KEY_1 = 5, 8, 10, 30
local opened, locked, current, gold_shown, last_page = 0, false, "", nil, "stash"

local function controls( player ) return EntityGetFirstComponentIncludingDisabled( player, "ControlsComponent" ) end

-- Пока открыто окно, игрок не управляется. Держать запрет надо каждый кадр: другие моды (Goki's Things) включают управление обратно,
-- а нажатые кнопки при выключении остаются "зажатыми", и посох стреляет сам.
local BUTTONS = { "Fire", "Fire2", "Action", "Throw", "Interact", "Left", "Right", "Up", "Down", "Jump", "Run", "Fly", "Dig", "ChangeItemR", "ChangeItemL", "Inventory", "HolsterItem", "DropItem", "Kick", "Eat", "LeftClick", "RightClick" }
local release = false -- окно закрыто кликом: управление вернём, когда кнопку мыши отпустят
function EX.hold_input()
	if not locked and not release then return end
	local player = EX.player()
	local c = player and controls( player )
	if not c then return end
	if not locked and not InputIsMouseButtonDown( 1 ) and not InputIsMouseButtonDown( 2 ) and not InputIsKeyDown( KEY_E ) then
		release = false
		EX.S( "LOCK", 0 )
		ComponentSetValue2( c, "enabled", true )
		return
	end
	ComponentSetValue2( c, "enabled", false )
	for _, b in ipairs( BUTTONS ) do ComponentSetValue2( c, "mButtonDown" .. b, false ) end
	-- запасной запор: посох в руках не готов к выстрелу
	local inv = EntityGetFirstComponentIncludingDisabled( player, "Inventory2Component" )
	local item = inv and ComponentGetValue2( inv, "mActiveItem" ) or 0
	local ab = item ~= 0 and EntityGetIsAlive( item ) and EntityGetFirstComponentIncludingDisabled( item, "AbilityComponent" )
	local till = GameGetFrameNum() + 3
	if ab and ComponentGetValue2( ab, "mNextFrameUsable" ) < till then ComponentSetValue2( ab, "mNextFrameUsable", till ) end
end

local function close( player )
	if current == "result" then EX.clear_report() end
	EX.S( "PANEL", "" )
	UI.drag = nil -- вещь не покидала своего места, пока её тащили
	if locked then release = true end
	locked, current = false, ""
end

------------------------------------------------------------------ окно

local function dim_screen()
	UI.rect( 0, 0, UI.W, UI.H, { 0, 0, 0 }, 0.62, 90 )
end

local function purse( x, y, player ) -- x - правый край
	local gold = EX.get_gold( player )
	gold_shown = gold_shown or gold
	-- число плавно догоняет настоящее
	if gold_shown ~= gold then
		local step = math.max( 1, math.floor( math.abs( gold - gold_shown ) / 6 ) )
		gold_shown = gold > gold_shown and math.min( gold, gold_shown + step ) or math.max( gold, gold_shown - step )
	end
	local w = UI.price( x, y, gold_shown, nil, "r" )
	local keys = EX.state() == "raid" and EX.keys_total() or EX.profile().keys
	if keys > 0 then
		UI.text( x - w - 10, y, keys, C.good, { al = "r" } )
		UI.icon( x - w - 24 - UI.tw( tostring( keys ) ), y - 1, "data/items_gfx/key.png", 12 )
	end
end

-- рамка окна с заголовком; возвращает true, если нажат крестик
local function frame( x, y, w, h, title, player )
	UI.panel( x, y, w, h, "window", 70 )
	UI.text( x + 11, y + 7, title, C.gold, { font = UI.BIG } )
	local l, _, hov = UI.hit( "close", x + w - 24, y + 4, 18, 16 )
	UI.img( x + w - 19, y + 9, D .. "close.png", { c = hov and C.bad or C.dim } )
	if hov then UI.tip( x + w - 24, y + 4, 18, 16, { { key = "E", s = "закрыть" } } ) end
	purse( x + w - 32, y + 7, player )
	UI.rect( x + 8, y + 22, w - 16, 1, { 0.35, 0.27, 0.19 }, 1, 60 )
	if l then UI.click() end
	return l
end

------------------------------------------------------------------ база: одно окно со всеми разделами

local BW, BH = 560, 306

-- вкладки сверху, содержимое под ними, внизу подсказка по управлению и кошелёк
local function base_window( player, page, x, y )
	UI.panel( x, y, BW, BH, "window", 70 )
	local cur, go
	local tx = x + 8
	for i, p in ipairs( UI.PAGES ) do
		local on, w = p.id == page, UI.tw( p.name ) + 28
		if p.main then w = x + BW - 26 - tx end -- вылазка - главное действие, она всегда справа и зелёная
		local l, _, hov = UI.hit( "nav" .. i, tx, y + 7, w, 20 )
		UI.panel( tx, y + 7, w, 20, on and "card_s" or p.main and ( hov and "ok_h" or "ok" ) or hov and "card_h" or "card", 60 )
		local ix = p.main and tx + math.floor( ( w - UI.tw( p.name ) - 18 ) / 2 ) or tx + 5
		UI.icon( ix, y + 10, D .. p.icon .. ".png", 14 )
		UI.text( ix + 18, y + 12, p.name, on and C.gold or ( hov or p.main ) and C.white or C.text )
		if p.mark and not on and p.mark( player ) then UI.img( tx + w - 5, y + 6, D .. "dot.png", { c = C.good } ) end
		if hov and not UI.drag then UI.tip( tx, y + 12, w, 20, { { key = tostring( i ), s = p.name } } ) end
		if on then cur = p end
		if l or InputIsKeyJustDown( KEY_1 + i - 1 ) and not on then go = p.id end
		tx = tx + w + 3
	end
	local shut, _, hov = UI.hit( "close", x + BW - 22, y + 7, 16, 20 )
	UI.img( x + BW - 18, y + 13, D .. "close.png", { c = hov and C.bad or C.dim } )
	if hov then UI.tip( x + BW - 22, y + 7, 16, 20, { { key = "E", s = "закрыть" } } ) end

	cur.draw( player, x + 10, y + 35, 540, 250, UI.bag( player ) )
	UI.rect( x + 8, y + BH - 19, BW - 16, 1, { 0.35, 0.27, 0.19 }, 1, 60 )
	if not UI.toast( x + BW / 2, y + BH - 21 ) then UI.text( x + 11, y + BH - 15, UI.fit( UI.drag and "Отпусти над нужной ячейкой,  ПКМ - отменить" or cur.hint or "1-7 - разделы,  E - закрыть", BW - 160 ), C.off ) end
	if UI.btn( "lang", x + BW - 142, y + BH - 17, 24, 14, { label = string.upper( EX.lang ), kind = "card", c = C.dim, tip = { { s = "Язык" } } } ) then go = "lang" end
	purse( x + BW - 12, y + BH - 15, player )
	if go then
		if go ~= page then UI.click(); UI.reset_pages() end
		EX.S( "PANEL", go )
	end
	return shut
end

------------------------------------------------------------------ итоги вылазки

local RW = 380
local LEFT_TEXT = "Ты начал новую игру посреди вылазки. Всё, что было при себе, пропало, перки тоже."
local function left_text( r ) return TR( LEFT_TEXT ) .. ( ( r.back or 0 ) > 0 and TF( " Страховка вернула в сундук посохов: {1}.", r.back ) or "" ) end

-- строки под основным блоком: { текст, цвет }
local function result_extra( r )
	local extra = {}
	if ( r.descents or 0 ) > 0 then
		local mult = r.ok and not r.escaped and TF( ", награда x{1}", string.format( "%g", 1 + EX.DESCENT.gold * r.descents ) ) or ""
		extra[#extra+1] = { TF( "Спусков: {1}{2}", r.descents, mult ), C.gold }
	end
	if ( r.orders or 0 ) > 0 then extra[#extra+1] = { TF( "Выполнено заказов: {1}, награда ждёт на доске", r.orders ), C.good } end
	if ( r.quests or 0 ) > 0 then extra[#extra+1] = { TF( "Готовы задания: {1}, награда ждёт на базе", r.quests ), C.good } end
	for _, s in ipairs( r.made or {} ) do extra[#extra+1] = { s, C.blue } end
	if r.news and r.news ~= "" then extra[#extra+1] = { r.news, C.violet } end
	if r.gone and r.gone ~= "" then extra[#extra+1] = { TF( "Закончились перки: {1}", r.gone ), C.orange } end
	return extra
end

local function card_rows( r ) return #( r.cards or {} ) > 16 and 2 or #( r.cards or {} ) > 0 and 1 or 0 end

-- высота окна по содержимому и строки, которые в него поместятся
local function result_layout( r )
	local h = 30
	if r.left then h = h + 4 + 10 * #UI.wrap( left_text( r ), RW - 28 ) + 6 else h = h + 16 end
	if r.ok then h = h + 29 + card_rows( r ) * 23 + 18
	elseif not r.left then h = h + 41 + ( ( r.back or 0 ) > 0 and 13 or 0 ) + 14 end
	local extra = result_extra( r )
	local fit = math.max( 1, math.floor( ( UI.H - 47 - h - 31 ) / 12 ) )
	if #extra > fit then
		local more = #extra - fit + 1
		for i = #extra, fit, -1 do extra[i] = nil end
		extra[fit] = { TF( "и ещё строк: {1}", more ), C.dim }
	end
	return h + 12 * #extra + 31, extra
end

local function result_height()
	local r = EX.profile().report
	return r and ( result_layout( r ) ) or 0
end

local function result_window( player, x, y )
	local r = EX.profile().report
	if not r then return true end
	local w = RW
	local h, extra = result_layout( r )
	local z = EX.ZONES[r.zone or 1] or EX.ZONES[1]
	local shut = frame( x, y, w, h, r.escaped and "Аварийный выход" or r.ok and "Эвакуация удалась" or r.left and "Вылазка брошена" or "Ты погиб", player )
	local cy = y + 30
	if r.left then
		cy = UI.para( x + 14, cy + 4, w - 28, left_text( r ) ) + 6
	else
		UI.text( x + 14, cy, UI.fit( TR( z.name ) .. ( ( r.depth or 0 ) > 0 and TF( ", глубина {1}", r.depth ) or "" ) .. ( EX.CONDS[r.cond or ""] and ", " .. TR( EX.CONDS[r.cond].name ) or "" ), w - 156 ), C.dim )
		UI.icon( x + w - 136, cy + 1, D .. "clock.png", 8, { c = C.dim } ); UI.text( x + w - 125, cy, UI.mmss( r.time or 0 ) )
		UI.icon( x + w - 80, cy + 1, D .. "skull.png", 8, { c = C.dim } ); UI.text( x + w - 69, cy, TF( "убито {1}", ( r.kills or 0 ) ) )
		cy = cy + 16
	end
	if r.ok then
		UI.panel( x + 10, cy, w - 20, 24, "card" )
		local tw = UI.text( x + 18, cy + 7, "Вынесено" ); UI.price( x + 26 + tw, cy + 7, r.loot or 0 )
		local note = {}
		if ( r.loot or 0 ) > ( r.found or 0 ) then note[#note+1] = TR( "с надбавками" ) end
		if ( r.keys or 0 ) > 0 then note[#note+1] = TF( "ключей: {1}", r.keys ) end
		if ( r.wands or 0 ) > 0 then note[#note+1] = TF( "посохов: {1}", r.wands ) end
		if r.saved then note[#note+1] = TR( "спасён раненый" ) end
		UI.text( x + w - 18, cy + 7, table.concat( note, ", " ), C.dim, { al = "r" } )
		cy = cy + 29
		local n = 0
		for _, c in ipairs( r.cards or {} ) do n = n + c.n end
		UI.text( x + 14, cy, n > 0 and TF( "Вынесенные заклинания: {1}", n ) or "Заклинаний не вынесено", n > 0 and C.gold or C.dim )
		if next( r.fresh or {} ) then UI.img( x + w - 122, cy + 3, D .. "dot.png", { c = C.good } ); UI.text( x + w - 113, cy, "впервые в коллекции", C.dim ) end
		UI.grid( "rcards", x + 14, cy + 13, 16, math.max( 1, card_rows( r ) ), #( r.cards or {} ), 21, 23, function( i, gx, gy )
			local c = r.cards[i]
			UI.cell( "rc" .. i, gx, gy, { it = { kind = "card", id = c.id }, n = c.n } )
			if r.fresh and r.fresh[c.id] then UI.img( gx - 1, gy - 1, D .. "dot.png", { c = C.good, z = 20 } ) end
		end )
		cy = cy + card_rows( r ) * 23 + 18
	elseif not r.left then
		UI.panel( x + 10, cy, w - 20, 36, "card" )
		UI.icon( x + 18, cy + 9, D .. "t_grave.png", 18, { k = 2 } )
		if ( r.buried or 0 ) > 0 then
			UI.text( x + 44, cy + 7, TF( "{1} в могиле", EX.plural( r.buried, "вещь ждёт", "вещи ждут", "вещей ждут" ) ), C.blue )
			local next_death = EX.boon and EX.boon( "gravekeeper" ) and "Новая смерть добавит вещи к ней" or "Новая смерть сотрёт могилу"
			UI.text( x + 44, cy + 19, UI.fit( TF( "Вернись в зону «{1}» и забери. {2}", z.name, next_death ), w - 62 ), C.dim )
		else UI.text( x + 44, cy + 13, "Терять было нечего: могилы нет", C.dim ) end
		cy = cy + 41
		if ( r.back or 0 ) > 0 then UI.icon( x + 16, cy + 1, D .. "shield.png", 8 ); UI.text( x + 28, cy, TF( "Страховка вернула в сундук посохов: {1}", r.back ), C.good ); cy = cy + 13 end
		UI.text( x + 14, cy, "Перки пропали. Сундук, карман и золото на базе целы", C.dim )
		cy = cy + 14
	end
	for _, e in ipairs( extra ) do UI.text( x + 14, cy, UI.fit( e[1], w - 28 ), e[2] ); cy = cy + 12 end
	local ready = ( r.orders or 0 ) > 0
	if UI.btn( "rok", x + w / 2 - ( ready and 122 or 60 ), y + h - 27, 120, 18, { label = "Дальше", kind = "ok" } ) then shut = true end
	if ready and UI.btn( "rord", x + w / 2 + 2, y + h - 27, 120, 18, { label = "К заказам" } ) then EX.clear_report(); EX.S( "PANEL", "orders" ) end
	return shut
end

------------------------------------------------------------------ карман и бродячий торговец (доступны в вылазке)

local function pocket_window( player, x, y )
	local p, bag = EX.profile(), UI.bag( player )
	local shut = frame( x, y, 220, 148, "Карман", player )
	UI.text( x + 12, y + 28, "Одно заклинание, смерть его не забирает", C.dim )
	local to_pocket = function( list ) UI.act( function() return EX.move( player, list[1], { k = "pocket" } ) end ) end
	local to_bag = function( list ) UI.act( function() return EX.move( player, list[1], { k = "bag" } ) end ) end
	UI.cell( "pocket", x + 12, y + 41, { it = p.pocket, ref = p.pocket and { k = "pocket", it = p.pocket }, drop = UI.drop_to( player, { k = "pocket" } ), tap = to_bag, quick = to_bag, hint = { { "ЛКМ", "достать или перетащить" } } } )
	UI.text( x + 38, y + 46, p.pocket and UI.fit( EX.item_name( p.pocket ), 170 ) or "пусто: перетащи сюда", p.pocket and C.good or C.dim )
	UI.text( x + 12, y + 68, "Сумка", C.dim )
	UI.own_cells( player, "pc", "bag", bag.cards, 16, 8, x + 12, y + 80, nil, to_pocket, { { "ЛКМ", "спрятать или перетащить" } } )
	UI.toast( x + 110, y + 152 )
	return shut
end

local function merchant_window( player, x, y )
	local l, gold = EX.goods(), EX.get_gold( player )
	local shut = frame( x, y, 300, 184, "Бродячий торговец", player )
	UI.text( x + 12, y + 27, "Берёт золото, найденное в этой вылазке", C.dim )
	UI.grid( "goods", x + 10, y + 40, 1, 6, #l, 270, 23, function( i, cx, cy )
		local g = l[i]
		local icon = g.t == "key" and "data/items_gfx/key.png" or g.t == "heal" and D .. "i_upgrade.png" or nil
		local tip = { { s = EX.goods_name( g ), c = C.gold }, { s = g.t == "key" and "Откроет запертый тайник здесь или в другой вылазке" or "Здоровье станет полным" } }
		if UI.lot( "g" .. i, cx, cy, 270, g.it, EX.goods_name( g ), g.price, gold, icon, tip ) then UI.act( function() return EX.buy_goods( player, i ) end, "buy" ) end
	end )
	if #l == 0 then UI.text( x + 150, y + 90, "Всё распродано", C.off, { al = "c" } ) end
	UI.toast( x + 150, y + 188 )
	return shut
end

-- выбор языка: названия на самих языках
local function lang_rows() return math.ceil( ( #EX.lang_list() + 1 ) / 2 ) end
local function lang_height() return 58 + lang_rows() * 21 end
local function lang_window( player, x, y )
	local shut = frame( x, y, 300, lang_height(), "Язык", player )
	local list, cur = { { id = "auto" } }, EX.lang_choice()
	for _, l in ipairs( EX.lang_list() ) do list[#list+1] = l end
	for i, l in ipairs( list ) do
		local cx, cy = x + 12 + ( ( i - 1 ) % 2 ) * 140, y + 30 + math.floor( ( i - 1 ) / 2 ) * 21
		if UI.btn( "lg" .. l.id, cx, cy, 136, 18, { label = l.name or "Как в игре", kind = l.id == cur and "sel" or "card", c = l.id == cur and C.gold or nil } ) then
			UI.act( function() EX.set_lang( l.id ); return true end )
		end
	end
	if UI.btn( "lgok", x + 90, y + lang_height() - 25, 120, 18, { label = "Готово", kind = "ok" } ) then EX.S( "PANEL", last_page ); UI.reset_pages() end
	return shut
end

local SMALL = { lang = { lang_window, 300, lang_height }, pocket = { pocket_window, 220, 148 }, merchant = { merchant_window, 300, 184 }, result = { result_window, RW, result_height } }
local IN_RAID = { pocket = true, merchant = true }
local IS_PAGE = {}
for _, p in ipairs( UI.PAGES ) do IS_PAGE[p.id] = true end

------------------------------------------------------------------ вылазка: экран поверх игры

-- темнота: картинка с прозрачным кругом следует за игроком
local function draw_dark( player )
	local px, py = EntityGetTransform( player )
	local cx, cy, cw, ch = GameGetCameraBounds()
	if not cw or cw <= 0 then return end
	UI.img( ( px - cx ) / cw * UI.W - 768, ( py - 6 - cy ) / ch * UI.H - 768, "mods/extraction/files/dark.png", { sx = 3, z = 1000 } )
end

local BLINK = { 1, 0.62, 0.52 }
local function threat( R, t )
	if t < R.danger_after then return t / R.danger_after, C.good, TF( "тревога через {1}", UI.mmss( R.danger_after - t ) ) end
	if t < R.hunter_after then return ( t - R.danger_after ) / ( R.hunter_after - R.danger_after ), C.orange, TF( "тревога! охотник через {1}", UI.mmss( R.hunter_after - t ) ) end
	return 1, GameGetFrameNum() % 60 < 30 and C.bad or BLINK, "охотник идёт за тобой"
end

-- вторая плашка под эвакуацией: спуск глубже. left, bottom - правый и нижний край списка целей слева
local function hud_descent( player, left, bottom )
	local info = EX.descent_info( player )
	if not info then return end
	local lines = {}
	local function add( s, c ) lines[#lines+1] = { s, c } end
	if not info.index then add( "Глубже пути нет", C.dim )
	elseif info.left > 0 then add( TF( "ещё {1} с, и можно спуститься глубже", info.left ), C.dim )
	else
		if info.armed then add( "Нажми E ещё раз: вещи и золото останутся с тобой, но путь наверх закроется", C.orange )
		else add( "E - спуститься глубже", C.white ) end
		local where = TR( EX.ZONES[info.index].name ) .. ( info.depth > 0 and TF( ", глубина {1}", info.depth ) or "" )
		add( TF( "{1}, награда x{2}", where, string.format( "%g", info.mult ) ), C.gold )
	end
	local Y, MAX = 88, 220
	local w = 0
	for _, l in ipairs( lines ) do w = math.max( w, UI.tw( l[1] ) ) end
	w = math.max( 160, math.min( MAX, w + 16 ) )
	local rows = {}
	for _, l in ipairs( lines ) do
		for _, s in ipairs( UI.wrap( l[1], w - 14 ) ) do rows[#rows+1] = { s, l[2] } end
	end
	local x = math.floor( UI.W / 2 - w / 2 )
	if bottom > Y and x < left + 4 then x = math.min( left + 4, UI.W - w - 4 ) end
	UI.panel( x, Y, w, #rows * 10 + 8, "hud", 80 )
	for i, l in ipairs( rows ) do UI.text( x + w / 2, Y + 3 + ( i - 1 ) * 10, l[1], l[2], { al = "c" } ) end
end

-- крупная надпись игры висит посреди экрана: запоминаем, когда она появилась, чтобы стрелка на неё не ложилась
local banner, print_important = -1e9, GamePrintImportant
GamePrintImportant = function( ... ) banner = GameGetFrameNum(); return print_important( ... ) end

-- стрелка к ближайшему выходу рядом с игроком: яркая в начале и с приближением тревоги, в остальное время бледная
local function exit_mark( player, R, t )
	local px, py = EntityGetTransform( player )
	py = py - 6
	local st, d = EX.nearest_exit( px, py )
	local cx, cy, cw, ch = GameGetCameraBounds()
	if not st or d < 60 or not cw or cw <= 0 then return end
	local sx, sy = ( st.x - cx ) / cw, ( st.y - 20 - cy ) / ch
	if sx > 0.05 and sx < 0.95 and sy > 0.05 and sy < 0.95 then return end -- портал уже на экране
	local dx, dy = st.x - px, st.y - 20 - py
	local k = 74 / math.max( 1, math.sqrt( dx * dx + dy * dy ) )
	local x, y = ( px - cx ) / cw * UI.W + dx * k, ( py - cy ) / ch * UI.H + dy * k
	if GameGetFrameNum() - banner < 240 and x > 150 and x < 490 and y > 212 and y < 275 then return end
	local bright = t < 20 or t >= R.danger_after - R.danger_warn
	local was = UI.A
	UI.A = was * ( bright and 1 or 0.45 )
	UI.arrow( math.floor( x - 4 ), math.floor( y - 4 ), dx, dy, { 0.7, 0.7, 1 } )
	UI.text( x, y + 6, TF( "{1} м", math.floor( d / 10 ) ), { 0.7, 0.7, 1 }, { al = "c" } )
	UI.A = was
end

local function hud_raid( player )
	local R, t, c, W = EX.raid_cfg(), EX.N( "TIME" ), EX.cond(), UI.W
	if c.dark then draw_dark( player ) end
	local px, py = EntityGetTransform( player )

	-- верх: зона, время, угроза
	local name = TR( EX.zone().name ) .. ( EX.depth() > 0 and TF( ", глубина {1}", EX.depth() ) or "" ) .. ( EX.descents() > 0 and TF( ", спуск {1}", EX.descents() ) or "" )
	local k, col, note = threat( R, t )
	local w = math.max( 170, UI.tw( name ) + 60, UI.tw( note ) + 20 )
	local x = W / 2 - w / 2
	UI.panel( x, 5, w, c.name and 45 or 34, "hud", 80 )
	UI.text( x + 8, 8, name, C.gold ); UI.text( x + w - 8, 8, UI.mmss( EX.total_time() ), C.white, { al = "r" } ) -- всё время вылазки; тревога считается по уровню
	UI.bar( x + 8, 21, w - 16, 3, k, col, { 0.2, 0.17, 0.17 } )
	UI.text( W / 2, 26, note, t >= R.danger_after and col or C.dim, { al = "c" } )
	if c.name then UI.text( W / 2, 37, c.name, C.orange, { al = "c" } ) end

	-- эвакуация
	local pr = EX.N( "PROGRESS" )
	if pr > 0 then
		UI.panel( W / 2 - 80, 58, 160, 27, "hud", 80 )
		UI.text( W / 2, 61, TF( "Эвакуация: {1} с", math.max( 0, R.extract_time - pr ) ), C.good, { al = "c" } )
		-- между секундами полоса ползёт сама
		UI.bar( W / 2 - 72, 75, 144, 5, ( pr + ( GameGetFrameNum() % 60 ) / 60 ) / R.extract_time, C.good, { 0.2, 0.17, 0.17 } )
	end

	-- слева под инвентарём: куда идти
	if GameIsInventoryOpen() then return end
	if EX.G( "PANEL" ) == "" then exit_mark( player, R, t ) end
	-- выходы видны всегда; с перком "Чутьё" видно всё, без него остальное - только рядом
	local rows, sense, near, near_d = {}, EX.perk_on( "EX_COMPASS" ), nil, 1e9
	-- дозорный убежища: 2 - ближайший тайник виден всегда, 3 - и хранилище
	local look = EX.hide_level and EX.hide_level( "lookout" ) or 0
	for _, st in ipairs( EX.sites() ) do
		local d = EX.dist( px, py, st.x, st.y )
		if st.t == "cache" and not st.done and d < near_d then near, near_d = st, d end
	end
	for _, st in ipairs( EX.sites() ) do
		local label, r, g, b = EX.site_label( st )
		if ( sense or st == near and look >= 2 ) and st.t == "cache" and not st.done then label, r, g, b = "Тайник", 1, 0.82, 0.45 end
		local seen = sense or EX.dist( px, py, st.x, st.y ) < EX.OWN.hear or st.t == "exit" or st == near or st.t == "vault" and look >= 3
		if label then rows[#rows+1] = { icon = "t_" .. st.t, s = label, c = { r, g, b }, x = st.x, y = st.y, seen = seen } end
	end
	if EX.N( "ALLY" ) == 1 then rows[#rows+1] = { icon = "t_wounded", s = "Раненый с тобой", c = C.good } end
	if #rows == 0 then return hud_descent( player, 0, 0 ) end
	local rw = 0
	for _, r in ipairs( rows ) do rw = math.max( rw, UI.tw( r.s ) ) end
	rw = rw + 72
	UI.panel( 18, 46, rw, #rows * 12 + 7, "hud", 80 )
	for i, r in ipairs( rows ) do
		local y = 50 + ( i - 1 ) * 12
		local icon = D .. r.icon .. ".png"
		UI.img( 22, y + 1, icon )
		UI.text( 35, y, r.s, r.c )
		if r.x and not r.seen then UI.text( rw + 10, y, "?", C.off, { al = "r" } )
		elseif r.x then
			local dx, dy = r.x - px, r.y - py
			local m = math.floor( math.sqrt( dx * dx + dy * dy ) / 10 )
			UI.text( rw - 2, y, TF( "{1} м", m ), C.text, { al = "r" } )
			if m > 4 then UI.arrow( rw + 3, y + 1, dx, dy, r.c ) else UI.img( rw + 6, y + 3, D .. "dot.png", { c = r.c } ) end
		end
	end
	hud_descent( player, 18 + rw, 46 + #rows * 12 + 7 )
end

-- справа внизу: карман, ключи, кнопка базы
local function hud_corner( st )
	local x, y, p = UI.W - 30, UI.H - 30, EX.profile()
	UI.cell( nil, x, y, { it = p.pocket } )
	UI.text( x - 5, y + 5, "G - карман", C.dim, { al = "r" } )
	local keys = st == "raid" and EX.keys_total() or 0
	if keys > 0 then
		UI.icon( x + 2, y - 18, "data/items_gfx/key.png", 14 )
		UI.text( x - 5, y - 16, keys, C.good, { al = "r" } )
	end
	if st == "base" then UI.text( x + 20, y - 13, "B - меню базы", C.dim, { al = "r" } ) end
end

------------------------------------------------------------------ кадр

function EX.draw()
	local player = EX.player()
	if not player then return end
	local W, H = UI.begin()
	UI.A = 1
	local st, panel = EX.state(), EX.G( "PANEL" )
	local free = st == "base" or st == "raid"

	if panel == "" and free then
		if st == "base" and EX.profile().report then panel = "result"
		elseif InputIsKeyJustDown( KEY_G ) then panel = "pocket"
		elseif st == "base" and InputIsKeyJustDown( KEY_B ) then panel = last_page end
		if panel ~= "" then EX.S( "PANEL", panel ) end
	end
	-- предмет на базе открывает раздел на своей вкладке
	local a = UI.ALIAS[panel]
	if a and st == "base" then panel, a[2].tab = a[1], a[3]; EX.S( "PANEL", panel ); if locked then UI.reset_pages() end end
	local show = st == "base" and ( IS_PAGE[panel] or SMALL[panel] ) or st == "raid" and IN_RAID[panel]

	if st == "raid" then hud_raid( player )
	elseif st == "travel" then
		UI.rect( 0, 0, W, H, { 0, 0, 0 }, 1, 90 ) -- пока мир строится, видны небо и обрывки прежнего уровня
		UI.panel( W / 2 - 60, H * 0.3 - 4, 120, 20, "hud", 80 )
		UI.text( W / 2, H * 0.3, EX.G( "HEAL" ) == "1" and "Спуск глубже..." or "Перемещение...", C.gold, { al = "c" } )
	end

	if show then
		if not locked then
			locked, opened, gold_shown = true, GameGetFrameNum(), nil
			EX.S( "LOCK", 1 ) -- см. init.lua: чужой мод не включит управление обратно
			EX.sort_stash()
			if st == "base" then EX.collect( player ) end
			UI.reset_pages()
		end
		current = panel
		UI.blocked = GameGetFrameNum() < opened + 6 -- окно могло открыться посреди стрельбы
		-- окно проявляется и чуть поднимается
		local k = math.min( 1, ( GameGetFrameNum() - opened + 1 ) / 5 )
		dim_screen()
		UI.A = k
		local dy, shut = math.floor( ( 1 - k ) * 5 ), nil
		if IS_PAGE[panel] then
			last_page = panel
			shut = base_window( player, panel, math.floor( ( W - BW ) / 2 ), math.max( 43, math.floor( ( H - BH ) / 2 ) ) + dy )
		else
			local s = SMALL[panel]
			local sh = type( s[3] ) == "function" and s[3]() or s[3]
			shut = s[1]( player, math.floor( ( W - s[2] ) / 2 ), math.max( 43, math.floor( ( H - sh ) / 2 ) ) + dy )
		end
		UI.A = 1
		UI.drag_tick()
		UI.run()
		local g = panel == "pocket" and InputIsKeyJustDown( KEY_G ) or IS_PAGE[panel] and InputIsKeyJustDown( KEY_B )
		-- пока действие не сменило окно само (например, началась вылазка)
		if EX.G( "PANEL" ) == panel and ( shut or GameGetFrameNum() > opened + 5 and ( InputIsKeyJustDown( KEY_E ) or g ) ) then close( player ) end
		if EX.state() ~= st then close( player ) end
	else
		if locked or panel ~= "" then close( player ) end
		if free then hud_corner( st ) end
		UI.toast( W / 2, H * 0.12 )
	end
	UI.finish()
	EX.hold_input()
end
