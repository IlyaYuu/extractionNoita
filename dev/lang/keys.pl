# Все русские надписи мода, которые должны быть в словарях files/lang/*.lua.
#   perl dev/lang/keys.pl            - список: номер, где встречается, надпись
#   perl dev/lang/keys.pl check      - проверить словари: пропуски, лишнее, подстановки {1}, русские буквы
# Запускать из папки Extraction.
use strict; use utf8; use open qw(:std :utf8);
my $D='src/extraction/files'; my(%where,@keys);
sub key{ my($k,$f)=@_; push @keys,$k unless $where{$k}; $where{$k}{$f}=1 }
for my $f ('src/extraction/init.lua',sort glob("$D/*.lua")){ next if $f=~m{/lang\.lua$}; (my $s=$f)=~s{.*/}{}; open my $h,'<:raw:utf8',$f or die $f; local $/; my $t=<$h>;
  $t=~s/^\s*--.*$//mg; $t=~s/("(?:[^"\\\n]|\\.)*")|--[^\n]*/$1\/\/''/ge; 
  $t=~s/plural\(([^"\n]*?)"([^"]*)", "([^"]*)", "([^"]*)"/key("$2|$3|$4",$s);"plural($1"/ge;
  while($t=~/"((?:[^"\\\n]|\\.)*)"/g){ my $k=$1; key($k,$s) if $k=~/[А-Яа-яЁё]/ or $k eq '«{1}»' } }
if(($ARGV[0]//'') ne 'check'){ my $i=0; print ++$i,"\t",join(',',sort keys %{$where{$_}}),"\t$_\n" for @keys; exit }
my $bad=0;
for my $f (sort glob("$D/lang/*.lua")){ (my $l=$f)=~s{.*/|\.lua}{}g; open my $h,'<:raw:utf8',$f; my %d; while(<$h>){ $d{$1}=$2 if /^\s*\["((?:[^"\\]|\\.)*)"\] = "((?:[^"\\]|\\.)*)",\s*$/ }
  my @miss=grep{!exists $d{$_}}@keys; my @extra=grep{!$where{$_}}sort keys %d; my @ph; my @cyr;
  for my $k (keys %d){ my $p=sub{ join ' ',sort($_[0]=~/\{\d\}|%[-+.\d]*[a-z%]|\\n/g) }; push @ph,$k if $p->($k) ne $p->($d{$k}); push @cyr,$k if $d{$k}=~/[А-Яа-яЁё]/ }
  $bad+=@miss+@extra+@ph+@cyr; printf "%s: %d надписей, нет %d, лишних %d, подстановки %d, русские буквы %d\n",$l,scalar(keys %d),0+@miss,0+@extra,0+@ph,0+@cyr;
  print "  нет: $_\n" for @miss[0..($#miss>9?9:$#miss)]; print "  лишнее: $_\n" for @extra[0..($#extra>9?9:$#extra)]; print "  подстановки: $_ -> $d{$_}\n" for @ph; print "  русское: $_ -> $d{$_}\n" for @cyr }
exit($bad?1:0);
