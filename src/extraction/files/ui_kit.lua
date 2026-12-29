UI = { A = 1, W = 640, H = 360, mx = 0, my = 0 }

local DIR, INV = "mods/extraction/files/ui/", "data/ui_gfx/inventory/"
UI.DIR, UI.INV = DIR, INV
UI.BIG, UI.HUGE, UI.NUM = "data/fonts/font_pixel_big.xml", "data/fonts/font_pixel_huge.xml", "data/fonts/font_small_numbers.xml"
UI.C = {
	text = { 0.90, 0.87, 0.82 }, dim = { 0.58, 0.54, 0.51 }, off = { 0.40, 0.37, 0.36 }, gold = { 1, 0.82, 0.45 },
	good = { 0.62, 0.95, 0.52 }, bad = { 1, 0.48, 0.40 }, blue = { 0.60, 0.80, 1 }, violet = { 0.84, 0.62, 1 }, orange = { 1, 0.68, 0.36 }, white = { 1, 1, 1 },
}
local C = UI.C

local gui
local ids, last_id, auto_id = {}, 100, 0
local zb = 0
local tip, toast, hover_key, hover_now
local text_w, img_size, wraps, wraps_n = {}, {}, {}, 0

local function id( key )
	local v = ids[key]
	if not v then last_id = last_id + 1; v = last_id; ids[key] = v end
	return v
end
local function passive()
	auto_id = auto_id + 1
	GuiOptionsAddForNextWidget( gui, 2 )
	return auto_id
end

function UI.begin()
	gui = gui or GuiCreate()
	GuiStartFrame( gui )
	GuiOptionsAdd( gui, 6 )
	auto_id, zb, tip, hover_now = 1000000, 0, nil, nil
	UI.W, UI.H = GuiGetScreenDimensions( gui )
	local x, y = InputGetMousePosOnScreen()
	UI.mx, UI.my = x / 1280 * UI.W, y / 720 * UI.H
	UI.shift = InputIsKeyDown( 225 ) or InputIsKeyDown( 229 )
	return UI.W, UI.H
end

function UI.sound( bank, name )
	local x, y = GameGetCameraPos()
	GamePlaySound( "data/audio/Desktop/" .. bank .. ".bank", name, x, y )
end
function UI.click() UI.sound( "ui", "ui/button_click" ) end

function UI.over( x, y, w, h ) return UI.mx >= x and UI.mx < x + w and UI.my >= y and UI.my < y + h end

function UI.img( x, y, file, o )
	o = o or {}
	if o.c then GuiColorSetForNextWidget( gui, o.c[1], o.c[2], o.c[3], 1 ) end
	GuiZSetForNextWidget( gui, zb + ( o.z or 20 ) )
	local n = passive()
	GuiImage( gui, n, x, y, file, ( o.a or 1 ) * UI.A, o.sx or 1, o.sy or o.sx or 1, o.rot or 0, 2 )
end

function UI.rect( x, y, w, h, c, a, z )
	if w <= 0 or h <= 0 then return end
	UI.img( x, y, DIR .. "px.png", { c = c, a = a, sx = w, sy = h, z = z or 35 } )
end

function UI.panel( x, y, w, h, style, z )
	GuiZSetForNextWidget( gui, zb + ( z or 45 ) )
	local n = passive()
	GuiImageNinePiece( gui, n, x + 3, y + 3, w - 6, h - 6, UI.A, DIR .. "n_" .. style .. ".png", DIR .. "n_" .. style .. ".png" )
end

function UI.size( file )
	local s = img_size[file]
	if not s then
		local w, h = GuiGetImageDimensions( gui, file, 1 )
		if not w or w <= 0 then w, h = 16, 16 end
		s = { w, h, 0, 0 }
		if string.sub( file, -4 ) == ".xml" then
			local ok, xml = pcall( ModTextFileGetContent, file )
			xml = ok and xml or ""
			s[3] = tonumber( string.match( xml, 'offset_x="([%d%.%-]+)' ) ) or 0
			s[4] = tonumber( string.match( xml, 'offset_y="([%d%.%-]+)' ) ) or 0
		end
		img_size[file] = s
	end
	return s[1], s[2], s[3], s[4]
end

function UI.icon( x, y, file, s, o )
	if not file or file == "" then return end
	o = o or {}
	local w, h, ox, oy = UI.size( file )
	local k = math.min( o.k or 1, s / math.max( w, h ) )
	o.sx = k
	UI.img( x + ( s - w * k ) / 2 + ox * k, y + ( s - h * k ) / 2 + oy * k, file, o )
end

function UI.arrow( x, y, dx, dy, c )
	local i = math.floor( math.atan2( dy, dx ) / ( math.pi / 4 ) + 0.5 ) % 8
	UI.img( x, y, DIR .. "arr" .. i .. ".png", { c = c } )
end

function UI.tw( s, font )
	s = TR( s )
	local key = ( font or "" ) .. "|" .. s
	local w = text_w[key]
	if not w then w = GuiGetTextDimensions( gui, s, 1, 2, font or "", true ); text_w[key] = w end
	return w
end

function UI.text( x, y, s, c, o )
	s = TR( tostring( s ) )
	if s == "" then return 0 end
	local font, al, z, a
	if o then font, al, z, a = o.font, o.al, o.z, o.a end
	local w = UI.tw( s, font )
	if al == "c" then x = x - w / 2 elseif al == "r" then x = x - w end
	c = c or C.text
	GuiColorSetForNextWidget( gui, c[1], c[2], c[3], ( a or 1 ) * UI.A )
	GuiZSetForNextWidget( gui, zb + ( z or 10 ) )
	GuiOptionsAddForNextWidget( gui, 2 )
	if font then GuiText( gui, x, y, s, 1, font, true ) else GuiText( gui, x, y, s ) end
	return w
end

function UI.fit( s, w )
	s = TR( s )
	if UI.tw( s ) <= w then return s end
	local r = ""
	for ch in string.gmatch( s, "[%z\1-\127\194-\244][\128-\191]*" ) do
		if UI.tw( r .. ch .. ".." ) > w then break end
		r = r .. ch
	end
	return r .. ".."
end

local STICK = { ["、"] = true, ["。"] = true, ["，"] = true, ["．"] = true, ["："] = true, ["；"] = true, ["！"] = true, ["？"] = true, ["）"] = true, ["」"] = true, ["』"] = true, ["”"] = true, ["》"] = true, ["ー"] = true, ["々"] = true, ["っ"] = true, ["ゃ"] = true, ["ゅ"] = true, ["ょ"] = true, ["ッ"] = true, ["ャ"] = true, ["ュ"] = true, ["ョ"] = true }
local function pieces( line )
	local r = {}
	for word in string.gmatch( line, "%S+" ) do
		if not EX.lang_cjk or EX.lang == "ko" then r[#r+1] = { word, true }
		else
			local first, open = true, false
			for ch in string.gmatch( word, "[%z\1-\127\194-\244][\128-\191]*" ) do
				local wide = #ch > 2
				if first or wide and not open and not STICK[ch] then r[#r+1] = { ch, first }
				else r[#r][1] = r[#r][1] .. ch end
				open = ch == "「" or ch == "（" or ch == "《" or ch == "“" or ch == "『"
				if not wide then r[#r].narrow = true elseif r[#r].narrow and r[#r][1] ~= ch and not STICK[ch] then open = false end
				first = false
			end
		end
	end
	return r
end

function UI.wrap( s, w )
	s = TR( s )
	local key = w .. "|" .. s
	local r = wraps[key]
	if r then return r end
	r = {}
	for line in string.gmatch( s .. "\n", "(.-)\n" ) do
		local cur = ""
		for _, p in ipairs( pieces( line ) ) do
			local word = p[1]
			local try = cur == "" and word or cur .. ( p[2] and " " or "" ) .. word
			if cur ~= "" and UI.tw( try ) > w then r[#r+1] = cur; cur = word else cur = try end
		end
		if cur ~= "" then r[#r+1] = cur end
	end
	wraps_n = wraps_n + 1
	if wraps_n > 800 then wraps, wraps_n = {}, 1 end
	wraps[key] = r
	return r
end

function UI.para( x, y, w, s, c, max )
	for i, l in ipairs( UI.wrap( s, w ) ) do
		if max and i > max then break end
		UI.text( x, y, l, c )
		y = y + 10
	end
	return y
end

function UI.bar( x, y, w, h, k, c, back )
	UI.rect( x, y, w, h, back or { 0.05, 0.03, 0.04 }, 1, 34 )
	UI.rect( x, y, math.floor( w * math.max( 0, math.min( 1, k ) ) + 0.5 ), h, c, 1, 33 )
end

function UI.pips( x, y, n, max, c )
	for i = 1, max do UI.rect( x + ( i - 1 ) * 7, y, 5, 4, i <= n and c or { 0.25, 0.20, 0.19 }, 1, 30 ) end
	return max * 7
end

function UI.price( x, y, n, enough, al )
	local s = tostring( n )
	local w = UI.tw( s ) + 11
	if al == "r" then x = x - w elseif al == "c" then x = x - w / 2 end
	UI.img( x, y + 1, DIR .. "coin.png", { z = 9 } )
	UI.text( x + 11, y, s, enough == false and C.bad or C.gold )
	return w
end

function UI.raw_hit( key, x, y, w, h )
	GuiZSetForNextWidget( gui, zb + 5 )
	GuiOptionsAddForNextWidget( gui, 47 )
	GuiImageNinePiece( gui, id( key ), x, y, w, h, 1, DIR .. "n_hit.png", DIR .. "n_hit.png" )
	local l, r, hov = GuiGetPreviousWidgetInfo( gui )
	return l, r, hov
end

local last_press = { at = -100, x = 0, y = 0 }
function UI.hit( key, x, y, w, h )
	local l, r, native = UI.raw_hit( key, x, y, w, h )
	local hov = UI.over( x, y, w, h ) or native and GameGetIsGamepadConnected() or false
	if hov then hover_now = key end
	if UI.drag then return false, false, hov end
	local now = GameGetFrameNum()
	local dl, dr = InputIsMouseButtonJustDown( 1 ), InputIsMouseButtonJustDown( 2 )
	if dl or dr then UI.mouse_at = now end
	if not GameGetIsGamepadConnected() or now - ( UI.mouse_at or -100 ) < 60 then l, r = false, false end
	if hov then
		l, r = l or dl, r or dr
		if UI.blocked then l, r = false, false end
		if l or r then
			local p = last_press
			if p.key ~= key and now - p.at < 15 and math.abs( UI.mx - p.x ) < 3 and math.abs( UI.my - p.y ) < 3 then return false, false, hov end
			last_press = { key = key, at = now, x = UI.mx, y = UI.my }
		end
	end
	return l, r, hov
end
local function held( hov ) return hov and ( InputIsMouseButtonDown( 1 ) or InputIsMouseButtonDown( 2 ) ) and 1 or 0 end

local LOOK = {
	btn = { "btn", "btn_h" }, ok = { "ok", "ok_h" }, bad = { "bad", "bad_h" }, card = { "card", "card_h" }, sel = { "card_s", "card_s" }, off = { "btn_off", "btn_off" },
}

function UI.forget_text()
	text_w, wraps, wraps_n = {}, {}, 0
	UI.BIG = not EX.lang_cjk and "data/fonts/font_pixel_big.xml" or nil
end
EX.on_lang[#EX.on_lang+1] = UI.forget_text
UI.forget_text()

function UI.btn( key, x, y, w, h, o )
	local l, r, hov = UI.hit( key, x, y, w, h )
	local enough = not o.price or not o.gold or o.gold >= o.price
	local why = o.why or not enough and "Not enough gold" or nil
	local look = LOOK[why and "off" or o.kind or "btn"]
	UI.panel( x, y, w, h, look[hov and 2 or 1], 30 )
	if hov and hover_key ~= key and not why then UI.sound( "ui", "ui/button_select" ) end
	local ty, c = y + ( h - 10 ) / 2 + ( why and 0 or held( hov ) ), why and C.off or hov and C.white or o.c or C.text
	local iw, pw = o.icon and 12 or 0, o.price and UI.tw( tostring( o.price ) ) + 11 or 0
	local label = o.label and UI.fit( o.label, w - iw - ( pw > 0 and pw + 15 or 4 ) )
	local lw = label and UI.tw( label ) or 0
	if o.price and o.label then
		UI.text( x + 7 + iw, ty, label, c )
		if o.icon then UI.icon( x + 5, ty, o.icon, 10, { z = 9, a = why and 0.4 or 1 } ) end
		UI.price( x + w - 6, ty, o.price, enough, "r" )
	else
		local tx = o.al == "l" and x + 6 or x + ( w - lw - iw - pw ) / 2
		if o.icon then UI.icon( tx, ty, o.icon, 10, { z = 9, c = o.ic, a = why and 0.4 or 1 } ) end
		if label then UI.text( tx + iw, ty, label, c ) end
		if o.price then UI.price( tx + iw + lw, ty, o.price, enough ) end
	end
	if hov and ( o.tip or o.why ) then
		local t = {}
		for _, v in ipairs( o.tip or {} ) do t[#t+1] = v end
		if o.why then t[#t+1] = { s = o.why, c = C.bad } end
		UI.tip( x, y, w, h, t )
	end
	if l and why then UI.say( why, false ); return false, false, hov end
	if l then UI.click() end
	return l, r, hov
end

function UI.tabs( key, x, y, names, cur )
	for i, n in ipairs( names ) do
		local w = UI.tw( n ) + 14
		if UI.btn( key .. i, x, y, w, 15, { label = n, kind = i == cur and "sel" or "card", c = i == cur and C.gold or C.dim } ) then cur = i end
		x = x + w + 2
	end
	return cur, x
end

local scroll, drag = {}, nil
local cell_w, cell_h = 20, 20

function UI.scroller( key, x, y, w, h, total, rows )
	local max, off = math.max( 0, total - rows ), scroll[key] or 0
	if max > 0 then
		if UI.over( x, y, w + 12, h ) then
			if InputIsMouseButtonJustDown( 4 ) then off = off - 1 elseif InputIsMouseButtonJustDown( 5 ) then off = off + 1 end
		end
		local bx, th = x + w + 3, math.max( 12, math.floor( h * rows / total ) )
		local _, _, hov = UI.hit( key .. "bar", bx - 1, y, 8, h )
		local down = InputIsMouseButtonDown( 1 )
		if hov and InputIsMouseButtonJustDown( 1 ) then drag = key end
		if not down and drag == key then drag = nil end
		if drag == key then off = math.floor( ( UI.my - y - th / 2 ) / math.max( 1, h - th ) * max + 0.5 ) end
		off = math.max( 0, math.min( max, off ) )
		UI.rect( bx, y, 5, h, { 0.05, 0.03, 0.04 }, 1, 36 )
		UI.rect( bx, y + ( h - th ) * off / max, 5, th, ( hov or drag == key ) and C.gold or { 0.55, 0.43, 0.29 }, 1, 35 )
	else off = 0 end
	scroll[key] = off
	return off
end

function UI.grid( key, x, y, cols, rows, n, pw, ph, draw )
	local off = UI.scroller( key, x, y, cols * pw, rows * ph, math.ceil( n / cols ), rows )
	for i = off * cols + 1, math.min( n, ( off + rows ) * cols ) do
		local k = i - 1 - off * cols
		cell_w, cell_h = pw, ph
		draw( i, x + ( k % cols ) * pw, y + math.floor( k / cols ) * ph )
	end
	cell_w, cell_h = 20, 20
end

UI.TYPES = { [0] = { "Projectile", "projectile" }, { "Static projectile", "static_projectile" }, { "Modifier", "modifier" }, { "Multicast", "draw_many" },
	{ "Material", "material" }, { "Other", "other" }, { "Utility", "utility" }, { "Passive", "passive" } }
local RARE = { { "common", { 0.72, 0.70, 0.68 } }, { "uncommon", { 0.52, 0.86, 0.45 } }, { "rare", { 0.42, 0.70, 1 } }, { "epic", { 0.80, 0.50, 1 } }, { "legendary", { 1, 0.74, 0.25 } } }
function UI.rarity_of( l ) return RARE[math.max( 1, math.min( 5, math.ceil( l / 2 ) ) )] end
function UI.rarity( id ) return UI.rarity_of( EX.spell_level( id ) ) end

local function T( s ) return GameTextGetTranslatedOrNot( s or "" ) end

function UI.cell( key, x, y, o )
	local l, r, hov = false, false, false
	if key then
		local hx = x - math.floor( ( cell_w - 20 ) / 2 )
		l, r, hov = UI.hit( key, hx, y, cell_w, cell_h )
		if o.ref or o.drop then l, r = UI.grab( key, x, y, o, l, r, hov ) end
	end
	local dn = held( hov )
	local it, a = o.it, o.off and 0.35 or 1
	UI.img( x, y, INV .. ( hov and ( it or o.icon or o.q or o.empty_ok ) and "full_inventory_box_highlight.png" or "full_inventory_box.png" ), { z = 32, a = hov and 0.8 or 1 } )
	if it then
		local act = it.kind == "card" and EX.action( it.id )
		if act then UI.img( x, y, INV .. "item_bg_" .. ( UI.TYPES[act.type] or UI.TYPES[5] )[2] .. ".png", { z = 31, a = a } ) end
		UI.icon( x + 1, y + 1 + dn, EX.item_icon( it ), 18, { z = 25, a = a } )
		if act then UI.img( x + 15, y + 1, DIR .. "corner.png", { z = 24, c = UI.rarity( it.id )[2], a = a } ) end
		if it.kind == "card" and it.uses and it.uses >= 0 then UI.text( x + 2, y + 1, it.uses, C.white, { font = UI.NUM, z = 22 } ) end
		if it.ins then UI.img( x + 12, y + 11, DIR .. "shield.png", { z = 22 } ) end
	elseif o.icon then UI.icon( x + 2, y + 2 + dn, o.icon, 16, { z = 25, a = a } )
	elseif o.q then UI.text( x + 10, y + 5, "?", C.off, { al = "c", z = 25 } ) end
	if o.n and o.n > 1 then
		local s = tostring( o.n )
		UI.rect( x + 18 - UI.tw( s, UI.NUM ), y + 12, UI.tw( s, UI.NUM ) + 1, 7, { 0, 0, 0 }, 0.7, 23 )
		UI.text( x + 19, y + 12, s, C.gold, { font = UI.NUM, al = "r", z = 22 } )
	end
	if o.lvl and it then
		UI.rect( x + 1, y + 12, UI.tw( tostring( o.lvl ), UI.NUM ) + 2, 7, { 0, 0, 0 }, 0.7, 23 )
		UI.text( x + 2, y + 12, o.lvl, UI.rarity( it.id )[2], { font = UI.NUM, z = 22 } )
	end
	if o.sel then UI.img( x, y, INV .. "item_bg_purchase_1.png", { z = 21 } ) end
	if hov and it then UI.tip( x, y, 20, 20, UI.item_tip( it, o.hint, o.note ) )
	elseif hov and o.tip then UI.tip( x, y, 20, 20, o.tip ) end
	if l or r then UI.click() end
	return l, r, hov
end

local function sec( v ) return TF( "{1} s", string.format( "%.2f", v / 60 ) ) end
function UI.wand_stats( it )
	return {
		{ "icon_gun_capacity", "Slots", it.gun.deck_capacity }, { "icon_gun_actions_per_round", "Per shot", it.gun.actions_per_round },
		{ "icon_mana_max", "Mana", math.floor( it.ab.mana_max ) }, { "icon_mana_charge_speed", "Recharge", TF( "{1}/s", math.floor( it.ab.mana_charge_speed ) ) },
		{ "icon_fire_rate_wait", "Delay", sec( it.ga.fire_rate_wait ) }, { "icon_gun_reload_time", "Recharge time", sec( it.gun.reload_time ) },
		{ "icon_spread_degrees", "Spread", TF( "{1} deg", string.format( "%.0f", it.ga.spread_degrees or 0 ) ) }, { "icon_gun_shuffle", "Order", it.gun.shuffle_deck_when_empty and "shuffled" or "in order", it.gun.shuffle_deck_when_empty and C.orange or C.good },
	}
end

function UI.item_tip( it, hint, note )
	local t = {}
	if it.kind == "card" then
		local a = EX.action( it.id )
		if not a then t[1] = { s = TF( "{1}: spell from a disabled mod", it.id ), c = C.bad }
		else
			local q = UI.rarity( it.id )
			t[1] = { s = T( a.name ), c = q[2] }
			t[2] = { s = TF( "{1}, level {2}, {3}", ( UI.TYPES[a.type] or UI.TYPES[5] )[1], EX.spell_level( it.id ), q[1] ), c = C.dim }
			t[3] = { s = T( a.description ) }
			t[4] = { icon = "icon_mana_drain", l = "Mana", v = a.mana or 0 }
			if it.uses and it.uses >= 0 then t[#t+1] = { icon = "icon_action_max_uses", l = "Uses left", v = a.max_uses and TF( "{1} of {2}", it.uses, a.max_uses ) or it.uses } end
		end
	elseif it.kind == "wand" then
		t[1] = { s = "Wand", c = C.gold }
		if it.ins then t[2] = { s = "Insured for one raid", c = C.blue } end
		for _, s in ipairs( UI.wand_stats( it ) ) do t[#t+1] = { icon = s[1], l = s[2], v = s[3], vc = s[4] } end
		if #it.cards > 0 then t[#t+1] = { cells = it.cards } else t[#t+1] = { s = "No spells", c = C.dim } end
	else
		t[1] = { s = EX.item_name( it ), c = C.gold }
		local d = EX.item_desc( it )
		if d ~= "" then t[2] = { s = d } end
	end
	if note then t[#t+1] = note end
	if hint then
		t[#t+1] = { hr = true }
		for _, h in ipairs( hint ) do t[#t+1] = { key = h[1], s = h[2] } end
	end
	return t
end

function UI.grab( key, x, y, o, l, r, hov )
	local d = UI.drag
	if d then
		if d.key == key and not d.whole and o.n and o.n > 1 then o.n = o.n - 1 elseif d.key == key then o.off = true end
		if o.drop and d.key ~= key then
			local f, why = o.drop( d )
			if f then UI.img( x, y, INV .. "item_bg_purchase_2.png", { z = 20, c = hov and C.white or C.good, a = hov and 1 or 0.55 } ) end
			if hov then d.target = { f = f, why = why } end
		elseif hov and d.key == key then d.target = { same = true } end
		return false, false
	end
	if not o.ref then return l, r end
	local list = UI.shift and o.all or { o.ref }
	if ( r or l and UI.shift ) and o.quick then UI.click(); o.quick( list ); return false, false end
	if l then
		UI.sound( "ui", "ui/item_equipped" )
		UI.drag = { ref = o.ref, all = list, it = o.ref.it, key = key, tap = o.tap, x = UI.mx, y = UI.my, whole = #list > 1 or not o.n or o.n < 2, fresh = true }
	end
	return false, false
end

function UI.zone( x, y, w, h, drop, label )
	local d = UI.drag
	if not d then return end
	local f, why = drop( d )
	local hov = UI.over( x, y, w, h )
	if f then
		UI.panel( x - 4, y - 4, w + 8, h + 8, hov and "zone_h" or "zone", 48 )
		if hov then d.zone = { f = f, label = label and label( d ) } end
	elseif hov and why then d.zone = { why = why } end
end

function UI.drag_tick()
	local d = UI.drag
	if not d then return end
	local t = d.target or d.zone
	d.shown, d.target, d.zone = t, nil, nil
	if d.fresh then d.fresh = nil; return end
	if math.abs( UI.mx - d.x ) + math.abs( UI.my - d.y ) > 4 then d.moved = true end
	local function finish()
		UI.drag = nil
		if t and t.f then t.f() elseif t and t.why then UI.say( t.why, false ) elseif not ( t and t.same ) then UI.sound( "ui", "ui/item_remove" ) end
	end
	if InputIsMouseButtonJustDown( 2 ) then UI.drag = nil
	elseif d.carry then if InputIsMouseButtonJustDown( 1 ) then finish() end
	elseif not InputIsMouseButtonDown( 1 ) then
		if d.moved then finish()
		elseif d.tap then UI.drag = nil; d.tap( d.all )
		else d.carry = true end
	end
end

local function draw_drag()
	local d = UI.drag
	zb = -150
	UI.cell( nil, UI.mx - 10, UI.my - 10, { it = d.it, n = #d.all } )
	local t = d.shown
	local s = t and ( t.why or t.label )
	if s then
		local w = UI.tw( s ) + 12
		local x = math.min( UI.W - w - 2, UI.mx + 12 )
		UI.panel( x, UI.my + 6, w, 15, t.why and "bad" or "tip", 30 )
		UI.text( x + 6, UI.my + 8, s, C.white )
	end
	zb = 0
end

function UI.tip( x, y, w, h, lines ) tip = { x, y, w, h, lines } end

local function draw_tip()
	local ax, ay, aw, ah, lines = tip[1], tip[2], tip[3], tip[4], tip[5]
	local MAX, w, h = 196, 40, 0
	for _, l in ipairs( lines ) do
		if l.cells then
			l.cols = math.min( 9, #l.cells )
			w = math.max( w, l.cols * 21 ); h = h + math.ceil( #l.cells / 9 ) * 21 + 3
		elseif l.hr then h = h + 6
		elseif l.l then
			l.v = tostring( l.v )
			w = math.max( w, 12 + math.max( 78, UI.tw( l.l ) + 8 ) + UI.tw( l.v ) ); h = h + 11
		elseif l.key then
			l.kw = UI.tw( l.key ) + 6
			w = math.max( w, math.min( MAX, l.kw + UI.tw( l.s ) ) ); l.r = UI.wrap( l.s, MAX - l.kw ); h = h + #l.r * 11
		else
			l.r = UI.wrap( l.s or "", MAX )
			for _, s in ipairs( l.r ) do w = math.max( w, UI.tw( s ) ) end
			h = h + #l.r * 10 + 1
		end
	end
	local pw, ph = w + 14, h + 12
	local x = ax + aw + 4
	if x + pw > UI.W - 4 then x = ax - pw - 4 end
	if x < 4 then x = math.max( 4, math.min( UI.W - pw - 4, ax ) ) end
	local y = math.max( 4, math.min( UI.H - ph - 4, ay - 4 ) )
	zb = -100
	UI.panel( x, y, pw, ph, "tip", 40 )
	local cx, cy = x + 7, y + 6
	for _, l in ipairs( lines ) do
		if l.cells then
			for i, c in ipairs( l.cells ) do
				local bx, by = cx + ( ( i - 1 ) % 9 ) * 21, cy + 1 + math.floor( ( i - 1 ) / 9 ) * 21
				UI.cell( nil, bx, by, { it = c } )
				if c.perm then UI.img( bx, by, INV .. "item_bg_purchase_2.png", { z = 21 } ) end
			end
			cy = cy + math.ceil( #l.cells / 9 ) * 21 + 3
		elseif l.hr then
			UI.rect( cx, cy + 2, w, 1, { 0.35, 0.28, 0.2 }, 1, 30 ); cy = cy + 6
		elseif l.l then
			if l.icon then UI.img( cx, cy + 2, INV .. l.icon .. ".png", { z = 20 } ) end
			UI.text( cx + 12, cy, l.l, C.dim )
			UI.text( cx + 12 + math.max( 78, UI.tw( l.l ) + 8 ), cy, l.v, l.vc or C.text )
			cy = cy + 11
		elseif l.key then
			UI.text( cx, cy, l.key, C.gold )
			for _, s in ipairs( l.r ) do UI.text( cx + l.kw, cy, s, l.c or C.text ); cy = cy + 11 end
		else
			for _, s in ipairs( l.r ) do UI.text( cx, cy, s, l.c or C.text ); cy = cy + 10 end
			cy = cy + 1
		end
	end
	zb = 0
end

function UI.say( s, good )
	if not s or s == "" then return end
	toast = { s = s, good = good ~= false, at = GameGetFrameNum() }
	if good == false then UI.sound( "ui", "ui/item_move_denied" ) end
end

function UI.toast( cx, y )
	local t = toast and GameGetFrameNum() - toast.at
	if not t or t > 170 then return false end
	local a = math.min( 1, t / 6, ( 170 - t ) / 25 )
	local w = UI.tw( toast.s ) + 22
	zb = -60
	local old = UI.A
	UI.A = a
	UI.panel( cx - w / 2, y, w, 17, toast.good and "ok" or "bad", 30 )
	UI.text( cx, y + 3, toast.s, C.white, { al = "c" } )
	UI.A, zb = old, 0
	return true
end

function UI.finish()
	hover_key = hover_now
	if UI.drag then draw_drag() elseif tip then draw_tip() end
end
