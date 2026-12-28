Add-Type -AssemblyName System.Drawing
$d=$PSScriptRoot
$src=(Get-Content "$d/gen.cs" -Raw)
$src2=(Get-Content "$d/art_st.cs" -Raw)
Add-Type -TypeDefinition ($src + "`n" + ($src2 -replace '(?m)^using .*$','')) -ReferencedAssemblies System.Drawing
[Art]::All($d)
