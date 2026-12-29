use strict; use utf8; use open qw(:std :utf8);
my $LOOKS_LIKE_TEXT=qr/[a-z]{2,}[,.:]? [a-z{(]|^[A-Z][a-z]+(?: [a-z]|[.:]$)/;
my $bad=0;
for my $D ('src/extraction/files','src_online/extraction_online/files'){
  my(%lit,%where,%dict);
  for my $f (glob("$D/../init.lua"),glob("$D/*.lua"),glob("$D/entities/*.xml")){ open my $h,'<:raw:utf8',$f or die $f; local $/; my $t=<$h>;
    (my $s=$f)=~s{.*/}{}; while($t=~/"((?:[^"\\\n]|\\.)*)"/g){ $lit{$1}=1; $where{$1}//=$s unless $s eq "serialize.lua" || $f=~m{online.*init} } }
  for my $f (sort glob("$D/lang/??.lua")){ my($l)=$f=~m{(..)\.lua$}; open my $h,'<:raw:utf8',$f or die $f;
    while(<$h>){ $dict{$l}{$1}=$2 if /^\s*\["((?:[^"\\]|\\.)*)"\] = "((?:[^"\\]|\\.)*)",\s*$/ } }
  my %all=map{$_=>1}map{keys %$_}values %dict; my $solo=$D=~/online/ ? do{ my %k; open my $h,'<:raw:utf8','src/extraction/files/lang/ru.lua'; while(<$h>){ $k{$1}=1 if /^\s*\["((?:[^"\\]|\\.)*)"\] = / } \%k } : {};
  my @report; push @report,"not in code: $_" for grep{!$lit{$_}}sort keys %all;
  push @report,"no translations ($where{$_}): $_" for grep{ $where{$_} && $_=~$LOOKS_LIKE_TEXT && !$all{$_} && !$solo->{$_} && !m{^(?:data|mods)/|[=;\[\]<>]|^local |^extraction } }sort keys %lit;
  for my $l (sort keys %dict){ my $d=$dict{$l}; push @report,"$l lacks: $_" for grep{!exists $d->{$_}}sort keys %all;
    for my $k (sort keys %$d){ my $p=sub{ join ' ',sort($_[0]=~/\{\d\}|%[-+.\d]*[a-z%]|\\n/g) };
      push @report,"$l placeholders: $k -> $d->{$k}" if $p->($k) ne $p->($d->{$k}); push @report,"$l has Cyrillic: $k" if $l ne 'ru' && $d->{$k}=~/\p{Cyrillic}/ } }
  printf "%s: %d strings, %d languages, %d problems\n",$D,scalar(keys %all),scalar(keys %dict),scalar(@report); print "  $_\n" for @report; $bad+=@report }
exit($bad?1:0);
