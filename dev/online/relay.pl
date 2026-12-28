# Плохой интернет между прокси: perl relay.pl <порт клиента> <порт хоста> <задержка мс в одну сторону> <дрожание мс> <потери %> <секунд> (порядок пакетов сохраняется)
use strict; use Socket; use IO::Select; use IO::Socket::INET; use Time::HiRes qw(time);
my($in,$out,$lag,$jit,$loss,$secs)=@ARGV; my $stop=0; $SIG{INT}=$SIG{TERM}=sub{$stop=1};
my $l=IO::Socket::INET->new(Proto=>'udp',LocalAddr=>'127.0.0.1',LocalPort=>$in) or die "порт $in: $!"; my $h=IO::Socket::INET->new(Proto=>'udp',LocalAddr=>'127.0.0.1') or die; 
my $to=sockaddr_in($out,inet_aton('127.0.0.1')); my $client; my @q; my %last=(0,0,1,0); my %n=(up=>0,down=>0,lost=>0); my $end=time+$secs; my $s=IO::Select->new($l,$h);
setsockopt($_,SOL_SOCKET,SO_RCVBUF,4*1024*1024) for $l,$h;
while(time<$end && !$stop){ my $now=time; my $w=@q?$q[0][0]-$now:0.05; $w=0 if $w<0; $w=0.05 if $w>0.05;
  for my $f ($s->can_read($w)){ my $d; my $from=$f->recv($d,65535); next unless defined $from && length $d; my $up=$f==$l; $client=$from if $up; $n{$up?'up':'down'}++;
    if(rand(100)<$loss){ $n{lost}++; next } my $t=time+($lag+rand($jit))/1000; $t=$last{$up?1:0} if $t<$last{$up?1:0}; $last{$up?1:0}=$t; my $i=@q; $i-- while $i>0 && $q[$i-1][0]>$t; splice @q,$i,0,[$t,$up,$d] }
  $now=time; while(@q && $q[0][0]<=$now){ my($t,$up,$d)=@{shift @q}; if($up){ send($h,$d,0,$to) } elsif($client){ send($l,$d,0,$client) } } }
print "relay: от клиента $n{up}, от хоста $n{down}, потеряно $n{lost}\n";
