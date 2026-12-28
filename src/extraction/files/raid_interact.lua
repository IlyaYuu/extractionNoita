-- реквизит вылазки: основной скрипт сам решит, что делать (events.lua)
function interacting( who, entity, name )
	GlobalsSetValue( "EX_USE", name .. ":" .. entity )
end
