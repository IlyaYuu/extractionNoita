param([string]$s,[int]$secs=120,[int]$every=2000,[string]$pfx="",[int]$port=5123,[int]$np=21251,[string]$rolelist="H,C",[string]$restart="",[string]$who="C",[string]$solo="",[int]$lport=0)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class W { [StructLayout(LayoutKind.Sequential)] public struct R{public int l,t,r,b;}
[DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
[DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out R r); }
"@
$roles=$rolelist -split ','; $px=@(); $ps=@{}; $i=0
if(!$solo){ foreach($r in $roles){ $d="$s\p$pfx$r"; Remove-Item -Recurse -Force "$d\state" -ErrorAction SilentlyContinue
 $env:NP_NOITA_ADDR="127.0.0.1:$($np+$i)"; $a=@('--exe-path',"$s\t$pfx$r\noita.exe",'--settings-path',"$d\proxy.ron",'--save-state-path',"$d\state")
 if($i -eq 0){$a+=@('--host',"127.0.0.1:$port")}else{$a+=@("--lobby","127.0.0.1:$(if($lport){$lport}else{$port})")}
 $px+=Start-Process "$d\noita_proxy.exe" -WorkingDirectory $d -ArgumentList $a -PassThru; Start-Sleep 3; $i++ } }
$i=0
foreach($r in $roles){ $t="$s\t$pfx$r"; $env:NP_NOITA_ADDR="127.0.0.1:$($np+$i)"; New-Item -ItemType Directory -Force "$s\shots$pfx$r" | Out-Null; Remove-Item "$s\shots$pfx$r\*.png"
 $ps[$r]=Start-Process "$t\noita.exe" -WorkingDirectory $t -ArgumentList '-no_logo_splashes','-windowed','-always_store_userdata_in_workdir','-gamemode','0' -PassThru; $i++ }
$again=0; $sw=[Diagnostics.Stopwatch]::StartNew(); $done=@{}
while($sw.Elapsed.TotalSeconds -lt $secs -and $done.Count -lt $roles.Count){
 foreach($k in $roles){ if($done[$k]){continue}; $p=$ps[$k]; $p.Refresh(); $log="$s\t$pfx$k\ex_test.log"
  if($p.HasExited){ if($restart -and $k -eq $who -and !$again){ $again=1; Start-Sleep 3; [IO.File]::WriteAllText("$s\t$pfx$k\seg.txt","R"); $a=@("-no_logo_splashes","-windowed","-always_store_userdata_in_workdir","-gamemode","0"); if($restart -like "*p"){ $j=[array]::IndexOf($roles,$k); Stop-Process -Id $px[$j].Id; Start-Sleep 2; $env:NP_NOITA_ADDR="127.0.0.1:$($np+$j)"; $d="$s\p$pfx$k"; $px[$j]=Start-Process "$d\noita_proxy.exe" -WorkingDirectory $d -ArgumentList @("--exe-path","$s\t$pfx$k\noita.exe","--settings-path","$d\proxy.ron","--save-state-path","$d\state","--lobby","127.0.0.1:$(if($lport){$lport}else{$port})") -PassThru; Start-Sleep 3 }; if($restart -like "new*"){ foreach($f in "world","player.xml","world_state.xml","session_numbers.salakieli"){ Remove-Item -Recurse -Force "$s\t$pfx$k\save00\$f" -ErrorAction SilentlyContinue } }; $env:NP_NOITA_ADDR="127.0.0.1:$($np+[array]::IndexOf($roles,$k))"; $ps[$k]=Start-Process "$s\t$pfx$k\noita.exe" -WorkingDirectory "$s\t$pfx$k" -ArgumentList $a -PassThru; "restart $k $restart at $([int]$sw.Elapsed.TotalSeconds)s"; continue }; $done[$k]="exited $($p.ExitCode)";continue}
  $h=$p.MainWindowHandle; if($h -eq 0){continue}; $r=New-Object W+R; [void][W]::GetClientRect($h,[ref]$r)
  if($r.r -gt 0){ $b=[Drawing.Bitmap]::new($r.r,$r.b); $g=[Drawing.Graphics]::FromImage($b); $dc=$g.GetHdc(); [void][W]::PrintWindow($h,$dc,3); $g.ReleaseHdc($dc)
   $f=if(Test-Path $log){((Get-Content $log -Tail 1) -split ' ')[0]}else{'0'}; $b.Save("$s\shots$pfx$k\$('{0:0000}' -f [int]($sw.ElapsedMilliseconds/100))_$f.png"); $g.Dispose();$b.Dispose() }
  if($restart -and $k -eq $who -and !$again -and (Test-Path $log) -and (Select-String -Path $log -Pattern " QUIT$" -Quiet)){ [void]$p.CloseMainWindow() }
  if((Test-Path $log) -and (Select-String -Path $log -Pattern ' DONE$' -Quiet)){$done[$k]='DONE'} }
 if($sw.Elapsed.TotalSeconds -gt 45 -and @($roles | ? { !(Test-Path "$s\t$pfx$_\ex_test.log") }).Count){ "HUNG-LOAD"; break }
 Start-Sleep -Milliseconds $every }
foreach($k in $roles){ if(!$ps[$k].HasExited){[void]$ps[$k].CloseMainWindow()} }
foreach($k in $roles){ [void]$ps[$k].WaitForExit(6000); if(!$ps[$k].HasExited){Stop-Process -Id $ps[$k].Id} }
foreach($p in $px){ if(!$p.HasExited){Stop-Process -Id $p.Id} }
foreach($k in $roles){ "=== $k $($done[$k]) after $([int]$sw.Elapsed.TotalSeconds)s"; if(Test-Path "$s\t$pfx$k\ex_test.log"){Get-Content "$s\t$pfx$k\ex_test.log" -Encoding utf8} }
"END after $([int]$sw.Elapsed.TotalSeconds)s"
