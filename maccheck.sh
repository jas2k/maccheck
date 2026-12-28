main(){
T=$(mktemp -d /tmp/mc.XXXXXX); trap 'rm -rf "$T"' EXIT; trap 'exit 1' INT TERM
caffeinate -dims -w $$ 2>/dev/null &
B=$(printf '\033[1m'); N=$(printf '\033[0m'); L="────────────────────────────────────"
BAD=0; WRN=0; UNK=0; USED=0; TODO=""; WHY=""
# r: 0 хорошо, 1 внимание, 2 плохо, 3 сделать руками, 4 не проверено
r(){ case $1 in 0) i="✅";; 1) i="⚠️ "; WRN=1; WHY="$WHY
   ⚠️  $2: $3";; 2) i="❌"; BAD=1; WHY="$WHY
   ❌ $2: $3";; 3) i="👉";; 4) i="➖"; UNK=1; WHY="$WHY
   ➖ $2: $3";; esac; echo "  $i $2: $3"; }
h(){ echo; echo "${B}$1${N}"; }
v(){ echo "$HW" | awk -F': *' -v k="$1" 'index($0,k){print $2;exit}'; }
w(){ printf '  ⏳ %s\r' "$1"; }
c(){ printf '\r\033[K'; }
bat(){ pmset -g batt | grep -Eo '[0-9]+%' | head -1 | tr -d %; }
clear 2>/dev/null
echo "${B}🔍 ПРОВЕРКА MACBOOK${N}  около 5 минут, ничего не трогайте"; echo "$L"
w "Собираю данные"
HW=$(system_profiler SPHardwareDataType SPPowerDataType 2>/dev/null)
CH=$(sysctl -n machdep.cpu.brand_string); NC=$(sysctl -n hw.ncpu); MB=$(sysctl -n hw.memsize)
GC=$(system_profiler SPDisplaysDataType 2>/dev/null | awk -F': *' '/Number of Cores/{print $2;exit}')
DI=$(diskutil info disk0 2>/dev/null); NM=$(v "Model Name")
P0=$(bat); pmset -g batt | grep -q "Battery Power" && ONB=1 || ONB=0
c; h "💻 ЧТО ЗА МАК (сверьте с объявлением)"
echo "  ${NM:-модель не удалось узнать}, $CH"
echo "  Ядра: $NC процессор, ${GC:-?} графика. Память: $((MB/1073741824)) ГБ. Диск: $(echo "$DI" | awk -F': *' '/Disk Size/{sub(/ \(.*/,"",$2);print $2;exit}')"
SN=$(v "Serial Number"); echo "  Серийник: ${SN:-не удалось узнать} (должен совпасть с дном и коробкой)"

h "🔒 БЕЗОПАСНОСТЬ"
PR=$(profiles status -type enrollment 2>/dev/null)
if echo "$PR" | grep -q ': *Yes'; then r 2 "Организация" "мак под управлением компании, не покупать"
elif echo "$PR" | grep -q ': *No'; then r 0 "Организация" "мак никем не управляется"
else r 4 "Организация" "не удалось узнать"; fi
if grep -v '^ *#' /etc/hosts | grep -qiE 'deviceenrollment|mdmenrollment|iprofiles|albert\.apple'; then r 2 "Обход блокировки" "серверы Apple заблокированы вручную, так прячут MDM"
elif ! CC=$(ls -a /var/db/ConfigurationProfiles/Settings 2>/dev/null); then r 4 "Обход блокировки" "не удалось узнать"
elif echo "$CC" | grep -qE 'cloudConfigRecordFound|cloudConfigHasActivationRecord'; then r 1 "Обход блокировки" "есть след записи организации, проверьте последней командой"
else r 0 "Обход блокировки" "следов нет"; fi
case "$(csrutil status 2>/dev/null)" in *"status: enabled"*) r 0 "Защита macOS" "включена";; *status:*) r 1 "Защита macOS" "выключена или изменена";; *) r 4 "Защита macOS" "не удалось узнать";; esac
case "$(v "Activation Lock")" in Disabled) r 0 "Привязка к iCloud" "отвязан";; Enabled) r 3 "Привязка к iCloud" "ещё привязан, до оплаты продавец должен отвязать";; *) r 4 "Привязка к iCloud" "не удалось узнать, проверьте в Настройках";; esac

h "🔥 КАК С НИМ ОБРАЩАЛИСЬ"
w "Читаю историю диска"
IO=$(ioreg -rn AppleSmartBattery -w0 2>/dev/null; ioreg -rn AppleSmartBatteryPack -w0 2>/dev/null)
g(){ echo "$IO" | grep -Eo "\"$1\"=[0-9]+" | head -1 | cut -d= -f2; }
AGE=$(g TotalOperatingTime); HOT=$(g MaximumTemperature); [ "${HOT:-0}" -gt 150 ] && HOT=$((HOT/10))
SC=$(command -v smartctl)
if [ -z "$SC" ]; then H=43f66ca1752c078cf5a4f9bb7943bcb27e3ddef33ca0479c69c4491c7f567978
  curl -fsSL -m 40 -H "Authorization: Bearer QQ==" -o "$T/s.tgz" "https://ghcr.io/v2/homebrew/core/smartmontools/blobs/sha256:$H" 2>/dev/null
  [ "$(shasum -a 256 "$T/s.tgz" 2>/dev/null | cut -c1-64)" = $H ] && tar -xzf "$T/s.tgz" -C "$T" && SC=$(find "$T" -name smartctl -type f | grep bin/ | head -1); fi
SM=$([ -n "$SC" ] && "$SC" -a disk0 2>/dev/null)
s(){ echo "$SM" | awk -F': *' -v k="$1" 'index($0,k)==1{sub(/\[.*/,"",$2);gsub(/[^0-9]/,"",$2);print $2;exit}'; }
PU=$(s "Percentage Used"); WU=$(s "Data Units Written"); PH=$(s "Power On Hours"); ER=$(s "Media and Data Integrity Errors")
c
if [ -n "$PU" ]; then TB=$(((WU*512+500000000)/1000000000))
  if [ "$PU" -gt 30 ]; then r 2 "Износ диска" "$PU%, записано $TB ТБ, очень много"
  elif [ "$PU" -gt 10 ]; then r 1 "Износ диска" "$PU%, записано $TB ТБ, работал много"
  else r 0 "Износ диска" "$PU%, записано $TB ТБ"; fi
  [ "$PU" -gt 5 ] && USED=1
  [ "${ER:-0}" -gt 0 ] && r 2 "Ошибки диска" "$ER, не покупать"
  if [ "${AGE:-0}" -gt 500 ] && [ -n "$PH" ]; then Q=$((PH*100/AGE))
    if [ $Q -gt 100 ]; then r 1 "Часы работы" "$PH ч, это больше возраста батареи: её меняли"
    elif [ $Q -gt 50 ]; then r 1 "Часы работы" "$PH ч, $Q% жизни под нагрузкой, похоже на работу сутками"; USED=1
    else r 0 "Часы работы" "$PH ч, $Q% времени, на работу сутками не похоже"; fi
  elif [ -n "$PH" ]; then echo "  ℹ️  Часы работы диска: $PH"; fi
elif [ -z "$SC" ]; then r 4 "Износ диска" "не удалось узнать: программа smartctl не скачалась, подключите Wi-Fi и повторите"
else r 4 "Износ диска" "не удалось узнать: smartctl не прочитал диск, нужны Apple Silicon и macOS 13 или новее"; fi
if [ "${HOT:-0}" -gt 0 ]; then [ "$HOT" -gt 52 ] && r 1 "Самый сильный нагрев батареи" "$HOT °C, хотя бы раз сильно перегревалась" || r 0 "Самый сильный нагрев батареи" "$HOT °C, норма"; else r 4 "Самый сильный нагрев батареи" "не удалось узнать"; fi
PN=$(find /Library/Logs/DiagnosticReports -iname '*panic*' 2>/dev/null | wc -l | tr -d ' ')
if ! ls /Library/Logs/DiagnosticReports >/dev/null 2>&1; then r 4 "Аварийные падения" "не удалось узнать, нужна учётная запись администратора"
elif [ "$PN" = 0 ]; then r 0 "Аварийные падения" "нет"; elif [ "$PN" -lt 3 ]; then r 1 "Аварийные падения" "$PN"; else r 2 "Аварийные падения" "$PN, возможен брак железа"; fi

h "⚙️  ЖЕЛЕЗО ПОД НАГРУЗКОЙ"
w "Процессор: 2 минуты на полную, вентилятор может зашуметь"
CPU=$(perl -MTime::HiRes=time -e '$n=shift;sub b{my($x,$f)=(1,1);for(1..60000){$x=($x*1103515245+12345)&0x7fffffff;$f=sqrt($f+($x&255))}"$x $f"}$r=b();
$t=time;$c=0;while(time-$t<3){b();$c++}$one=int($c/3);
for $w(1..6){@h=();for(1..$n){pipe(my $i,my $o);if(!fork){$t=time;$c=$e=0;while(time-$t<20){$e++ if b() ne $r;$c++}print $o "$c $e\n";exit}close $o;push @h,$i}
$s=0;for(@h){($c,$e)=split" ",readline $_;$s+=$c;$z+=$e;$c or $z++}1 while wait>0;$m||=$s}printf "%d %d %d %d",$z,100*$s/$m,$one,$m/20' "$NC" 2>/dev/null)
set -- $CPU; c; C1=$3; CM=$4; LO=85; case "$NM" in *Air*|*Neo*) LO=60;; esac
if [ -z "$4" ]; then r 4 "Процессор" "тест прервался, повторите"
elif [ "$1" -gt 0 ]; then r 2 "Процессор" "ошибок в расчётах: $1, не покупать"
elif [ "$2" -lt $((LO-20)) ]; then r 2 "Процессор" "ошибок нет, но от жара держит лишь $2% скорости, плохо с охлаждением"
elif [ "$2" -lt $LO ]; then r 1 "Процессор" "ошибок нет, от жара держит $2% скорости, возможно, пыль"
else r 0 "Процессор" "ошибок нет, держит $2% скорости"; fi

w "Диск: пишу и сверяю 4 ГБ"
FR=$(df -k /tmp | awk 'NR==2{print int($4/1048576)}')
if [ "$FR" -lt 8 ]; then r 4 "Диск" "свободно всего $FR ГБ, тест пропущен"; else
DK=$(perl -MTime::HiRes=time -e '$f=shift;$s=1<<26;open U,"/dev/urandom";read U,$b,$s;open $o,">",$f or die;fcntl $o,48,1;for $i(0..63){$d=$b^(chr($i)x$s);$t=time;$k=syswrite $o,$d;$W+=time-$t;$k==$s or $z++}$t=time;fcntl $o,51,0;$W+=time-$t;close $o;
open $o,"<",$f;fcntl $o,48,1;for $i(0..63){$d="";$t=time;1 while length($d)<$s&&sysread $o,$d,$s-length $d,length $d;push @q,time-$t;$z++ if $d ne ($b^(chr($i)x$s))}@q=sort{$a<=>$b}@q;printf "%d %d %d",$z,4096/$W,64/$q[32]' "$T/d" 2>/dev/null); rm -f "$T/d"
set -- $DK; c
if [ -z "$3" ]; then r 4 "Диск" "тест прервался, повторите"
elif [ "$1" -gt 0 ] || echo "$DI" | grep -q "SMART Status: *Failing"; then r 2 "Диск" "портит данные или умирает, не покупать"
elif [ "$2" -lt 500 ] || [ "$3" -lt 800 ]; then r 1 "Диск" "данные целы, но медленный: запись $2, чтение $3 МБ/с"
else r 0 "Диск" "данные целы, запись $2, чтение $3 МБ/с"; fi; fi

w "Оперативная память: заполняю и сверяю"
MM=$(perl -e '$s=1<<24;$n=int(shift()*.55/$s/4)||1;for(1..4){pipe(my $i,my $o);if(!fork){open U,"/dev/urandom";read U,$b,$s;$e=0;for $p(0,85,170){$m[$_]=$b^(chr(($_+$p)&255)x$s) for 0..$n-1;sleep 2;for(0..$n-1){$e++ if $m[$_] ne ($b^(chr(($_+$p)&255)x$s))}}print $o "$e\n";exit}close $o;push @h,$i}
for(@h){$l=readline $_;defined $l?($z+=$l):$d++}printf "%d %d",$z,$d' "$MB" 2>/dev/null)
set -- $MM; c
if [ "${1:-0}" -gt 0 ]; then r 2 "Оперативная память" "ошибок: $1, не покупать"
elif [ "${2:-1}" -gt 0 ]; then r 4 "Оперативная память" "тест прервался, закройте программы и повторите"
else r 0 "Оперативная память" "три прохода, ошибок нет"; fi

w "Графика: 45 секунд, смотрите в браузер, не сворачивайте"
: > "$T/g"; cat > "$T/p" <<'HTML'
<!doctype html><meta charset=utf-8><title>Графика</title><body style="margin:0;background:#111;color:#fff;font:22px -apple-system;text-align:center"><p id=m>Тест графики, 45 секунд. Не должно быть полос и квадратов.</p><canvas id=c width=1280 height=800 style="width:80vw"></canvas><script>
const M=document.getElementById('m'),X=document.getElementById('c'),g=X.getContext('webgl',{preserveDrawingBuffer:true}),out=q=>fetch('/r?'+q).catch(()=>{});
if(!g)out('0');else{const S=(t,s)=>{const o=g.createShader(t);g.shaderSource(o,s);g.compileShader(o);g.attachShader(p,o)},p=g.createProgram();
S(g.VERTEX_SHADER,'attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}');
S(g.FRAGMENT_SHADER,'precision highp float;uniform float t;void main(){vec2 z=(gl_FragCoord.xy/vec2(1280.,800.)-.5)*3.;float s=0.;for(int i=0;i<160;i++){z=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y)+vec2(.36*cos(t)-.4,.5*sin(t*.7));z/=1.+.05*dot(z,z);s+=exp(-length(z));}gl_FragColor=vec4(.5+.5*cos(s*.12+vec3(0.,2.,4.)+t),1.);}');
g.linkProgram(p);g.useProgram(p);g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),g.STATIC_DRAW);const a=g.getAttribLocation(p,'a');g.enableVertexAttribArray(a);g.vertexAttribPointer(a,2,g.FLOAT,false,0,0);
const u=g.getUniformLocation(p,'t'),D=t=>{g.uniform1f(u,t);g.drawArrays(g.TRIANGLES,0,3)},P=()=>{const b=new Uint8Array(4096e3);g.readPixels(0,0,1280,800,g.RGBA,g.UNSIGNED_BYTE,b);return new Uint32Array(b.buffer)},o=new Uint8Array(4);
D(1);const R=P(),T=performance.now();let n=1,k=0,e=0,w=[];const A=x=>Math.round(x.reduce((q,y)=>q+y,0)/x.length);
(function f(){const b=performance.now();for(let i=0;i<n;i++)D((b-T)/1500+i/1e4);g.readPixels(0,0,1,1,g.RGBA,g.UNSIGNED_BYTE,o);const d=Math.max(1,performance.now()-b),s=(b-T)/1e3;
if(s<5){if(d<50)n=Math.ceil(n*1.3)}else w.push(n/d*1e3);if(++k%8==0){D(1);const q=P();if(q.some((y,i)=>y!==R[i]))e++}
if(g.isContextLost()){out('1_1_1');return}
if(s<45)setTimeout(f,0);else{const j=Math.max(1,w.length>>2);out(e+'_'+A(w.slice(0,j))+'_'+A(w.slice(-j)));
let i=0;const C=['#fff','#f00','#0f0','#00f','#000'];M.textContent='Готово, вернитесь в Терминал. Клик по странице покажет цвета для проверки экрана.';
document.body.onclick=()=>{X.style.display='none';M.textContent='';document.body.style.background=C[i++%5];document.body.style.height='100vh';document.documentElement.requestFullscreen&&document.documentElement.requestFullscreen()}}})()}
</script>
HTML
perl -MIO::Socket::INET -e '($p,$f)=@ARGV;open F,$p;local $/;$h=<F>;$/="\n";$s=IO::Socket::INET->new(Listen=>9,LocalAddr=>"127.0.0.1") or exit;system "open","http://127.0.0.1:".$s->sockport."/";alarm 100;$SIG{CHLD}="IGNORE";$SIG{TERM}=$SIG{ALRM}=sub{exit 0};
while(1){$c=$s->accept or next;if(!fork){$SIG{ALRM}="DEFAULT";alarm 5;$q=<$c>;while(<$c>){last if /^\r?\n$/}if($q=~m{/r\?(\S+)}){open O,">",$f;print O $1;close O;print $c "HTTP/1.0 200 OK\r\n\r\n";close $c;kill "TERM",getppid;exit}print $c "HTTP/1.0 200 OK\r\nContent-Type: text/html\r\n\r\n$h";close $c;exit}close $c}' "$T/p" "$T/g" >/dev/null 2>&1
set -- $(tr _ ' ' < "$T/g" 2>/dev/null); c; G1=$2
if [ -z "$3" ]; then r 4 "Графика" "тест не завершился, повторите и не сворачивайте браузер"
elif [ "$1" -gt 0 ]; then r 2 "Графика" "ошибок в картинке: $1, не покупать"
else Q=$(($3*100/($2>0?$2:1))); [ $Q -gt 100 ] && Q=100
  if [ $Q -lt 50 ]; then r 1 "Графика" "ошибок нет, но от жара держит лишь $Q% скорости"; else r 0 "Графика" "ошибок нет, держит $Q% скорости"; fi; fi

h "🔋 БАТАРЕЯ"
CP=$(v "Maximum Capacity" | tr -dc 0-9); CY=$(v "Cycle Count"); CO=$(v "Condition"); P1=$(bat)
AG=""; [ "${AGE:-0}" -gt 0 ] && AG=", возраст $((AGE/8766)) г $((AGE%8766/730)) мес"
if [ -z "$CP" ] || [ -z "$CO" ]; then r 4 "Здоровье" "не удалось узнать"
elif [ "$CP" -lt 80 ] || [ "$CO" != Normal ]; then r 1 "Здоровье" "$CP%, $CY циклов$AG, нужна замена, просите скидку"
else r 0 "Здоровье" "$CP%, $CY циклов$AG"; fi
[ "${CP:-100}" -lt 90 ] && USED=1
if [ -z "$P0" ] || [ -z "$P1" ]; then r 4 "Под нагрузкой" "не удалось узнать"
elif [ $ONB = 1 ]; then [ $((P0-P1)) -gt 12 ] && r 2 "Под нагрузкой" "упала с $P0% до $P1%, просаживается" || r 0 "Под нагрузкой" "с $P0% до $P1%, норма"
else r 3 "Под нагрузкой" "мак был на зарядке, отключите и повторите"; fi

echo; echo "$L"
if [ $BAD = 1 ]; then echo "${B}❌ НЕ БРАТЬ${N}"; elif [ $UNK = 1 ]; then echo "${B}➖ ПРОВЕРЕНО НЕ ВСЁ, ПОВТОРИТЕ${N}"
elif [ $WRN = 1 ]; then echo "${B}⚠️  МОЖНО, НО УТОЧНИТЕ И ТОРГУЙТЕСЬ${N}"
elif [ $USED = 1 ]; then echo "${B}✅ ЖЕЛЕЗО ИСПРАВНО${N}, обычный износ для б/у"
else echo "${B}✅ ЖЕЛЕЗО ИСПРАВНО, ПОЧТИ КАК НОВЫЙ${N}"; fi
[ -n "$WHY" ] && echo "  Причины:$WHY"
echo "$L"; echo "👉 До оплаты: сброс мака при вас, Wi-Fi, затем команда:"
echo "   sudo profiles show -type enrollment"; echo "   Нужен ответ: Client is not DEP enabled"
echo "👀 Руками: экран, клавиши, звук, камера, порты, следы вскрытия"
echo "📊 Баллы: ядро ${C1:-?}, процессор ${CM:-?}, графика ${G1:-?}"; echo
}
main </dev/null
