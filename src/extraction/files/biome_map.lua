-- Мир - сплошная скала, в которой вырезаны зоны вылазок. База вставляется сценой base.png.
dofile_once( "mods/extraction/files/config.lua" )

BiomeMapSetSize( 70, 48 )
for y = 0, 47 do
	for x = 0, 69 do
		BiomeMapSetPixel( x, y, 0xFF3D3D3D )
	end
end
for _, z in ipairs( EX.ZONES ) do if not z.arena then
	for y = z.cy0, z.cy1 do
		for x = z.cx0, z.cx1 do
			BiomeMapSetPixel( x, y, z.color )
		end
	end
end end
