-- Общая часть тестов вдвоём. Роль - в seg.txt (H хост, C клиент). Копии игры видят журналы друг друга, поэтому sync( имя ) ждёт напарника.
-- Склеивается с тестом: cat duo_lib.lua test.lua > _test.lua. В конце теста вызвать finish().
TT = TT or { step = 1, wait = 0 }
local fh = io.open( "seg.txt" ); ROLE = string.match( fh:read( "*a" ), "%a+" ); fh:close()
local MATE = ROLE == "H" and "C" or "H"
local function mate_log() local h = io.open( "../t" .. ( TT_PFX or "" ) .. MATE .. "/ex_test.log" ); if not h then return "" end; local s = h:read( "*a" ); h:close(); return s end
function log( s ) local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " " .. tostring( s ) .. "\n" ); h:close() end
function check( n, ok, extra ) log( ( ok and "PASS " or "FAIL " ) .. n .. ( extra ~= nil and " | " .. tostring( extra ) or "" ) ) end
local steps = {}
function add( w, f ) steps[#steps+1] = { w = w, f = f } end                -- оба
function on( r, w, f ) add( w, function( p ) if ROLE == r then return f( p ) end end ) end -- только одна роль, вторая просто ждёт столько же кадров
function sync( name, limit ) steps[#steps+1] = { sync = name, limit = limit or 1800 } end
function mate_says( pat ) return string.match( mate_log(), pat ) end
function say( k, v ) log( "SAY " .. k .. "=" .. tostring( v ) ) end        -- сообщить напарнику
function heard( k ) return string.match( mate_log(), "SAY " .. k .. "=([^\n]*)" ) end
function shot( n ) log( "SHOT " .. n ) end
function finish() sync( "end", 3600 ); add( 60, function() log( "DONE" ) end ) end
function peers() return EntityGetWithTag( "ew_client" ) or {} end
function pos( e ) local x, y = EntityGetTransform( e ); return x and string.format( "%d,%d", x, y ) or "nil" end
-- отпечаток рельефа: лучи вокруг точки
function terrain( cx, cy ) local r = {}; for i = 0, 23 do local a = i * math.pi / 12; local h, x, y = RaytraceSurfaces( cx, cy, cx + math.cos( a ) * 240, cy + math.sin( a ) * 240 ); r[#r+1] = h and math.floor( EX.dist( cx, cy, x, y ) ) or 240 end; return table.concat( r, "." ) end
function same_terrain( a, b ) local n, k = 0, 0; local B = {}; for v in string.gmatch( b or "", "%d+" ) do B[#B+1] = tonumber( v ) end; for v in string.gmatch( a or "", "%d+" ) do k = k + 1; if B[k] and math.abs( B[k] - tonumber( v ) ) <= 4 then n = n + 1 end end; return n, k end
function TT_tick()
	local p = EX.player(); if TT.god and p then local d = EntityGetFirstComponentIncludingDisabled( p, "DamageModelComponent" ); if d then ComponentSetValue2( d, "hp", ComponentGetValue2( d, "max_hp" ) ) end end
	if TT.pos and p then EntityApplyTransform( p, TT.pos[1], TT.pos[2] ) end
	TT.wait = TT.wait + 1
	local s = steps[TT.step]; if not s then return end
	if s.sync then
		if TT.wait == 1 then log( "AT " .. s.sync ) end
		if string.find( mate_log(), "AT " .. s.sync, 1, true ) then TT.wait = 0; TT.step = TT.step + 1 elseif TT.wait > s.limit then log( "FAIL напарник не дошёл до " .. s.sync ); TT.wait = 0; TT.step = TT.step + 1 end
	elseif TT.wait >= s.w then TT.wait = 0; TT.step = TT.step + 1; local ok, err = pcall( s.f, p ); if not ok then log( "FAIL STEP " .. ( TT.step - 1 ) .. " " .. tostring( err ) ) end end
end
