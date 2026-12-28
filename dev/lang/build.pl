# Собирает словарь из пронумерованного перевода: perl dev/lang/build.pl <язык> <файл "номер<TAB>перевод">  (номера - из keys.pl)
use strict; use utf8; use open qw(:std :utf8); my($l,$f)=@ARGV; my(%t,@k);
open my $h,'<',$f or die $f; while(<$h>){ s/[\r\n]+$//; my($n,$x)=split /\t/,$_,2; $t{$n}=$x }
open $h,'-|','perl','dev/lang/keys.pl' or die; while(<$h>){ chomp; my($n,$w,$k)=split /\t/,$_,3; push @k,[$n,$k] }
open my $o,'>:raw:utf8',"src/extraction/files/lang/$l.lua"; print $o "-- Перевод надписей. Ключ - русская надпись из кода. Проверка: perl dev/lang/keys.pl check\nreturn {\n";
for(@k){ my($n,$k)=@$_; my $x=$t{$n}; next unless defined $x; $x=~s/\\?"/\\"/g; $x=~s/ò/o'/g; print $o "\t[\"$k\"] = \"$x\",\n" } print $o "}\n"; print "$l: ",scalar(@k),"\n";
