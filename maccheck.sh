main(){
T=$(mktemp -d /tmp/mc.XXXXXX); SP=""; TK=""; trap '[ -n "$TK" ] && kill $TK 2>/dev/null; [ -n "$SP" ] && kill $SP 2>/dev/null; rm -rf "$T"' EXIT; trap 'exit 1' INT TERM
caffeinate -dims -w $$ 2>/dev/null &
LC_ALL=en_US.UTF-8
B=""; N=""; D=""; GR=""; YE=""; RE=""; PI=""; CN=""
if [ -t 1 ]; then e=$(printf '\033['); B="${e}1m"; N="${e}0m"; D="${e}90m"; GR="${e}32m"; YE="${e}33m"; RE="${e}31m"; PI="${e}35m"; CN="${e}36m"; fi
BAD=0; WRN=0; UNK=0; USED=0; MAN=0; IC=0; LG=0; LW=""; WHY=""; OP=""; HC=""; TK=""; DT=""; n0=0; n1=0; n2=0; n3=0; n4=0
rep(){ local o="" j=0; while [ $j -lt $2 ]; do o="$o$1"; j=$((j+1)); done; echo "$o"; }
# br: шкала из 10 делений
br(){ local x=$((($1+5)/10)); [ $x -gt 10 ] && x=10; [ $x -lt 1 ] && [ $1 -gt 0 ] && x=1; echo "[$(rep ■ $x)$(rep · $((10-x)))]"; }
# tw: перенос длинного текста, ширина, отступ, текст
tw(){ local W=$1 I="$2" o="" x; set -f; for x in $3; do if [ -n "$o" ] && [ $((${#o}+1+${#x})) -gt $W ]; then echo "$o"; printf '%s' "$I"; o="$x"; else o="${o:+$o }$x"; fi; done; set +f; echo "$o"; }
ic(){ case $1 in 0) i="✅"; K=$GR;; 1) i="⚠️ "; K=$YE;; 2) i="❌"; K=$RE;; 3) i="👉"; K=$CN;; 4) i="➖"; K=$D;; esac; }
row(){ local l="$2" z=$((22-${#2})); [ $z -lt 1 ] && z=1; printf '%s' "  ${D}├─${N} $i ${HC}$l${N}$(rep ' ' $z)"; tw 48 "  ${D}│${N}$(rep ' ' 27)" "$3"; }
# r: 0 хорошо, 1 внимание, 2 плохо, 3 сделать руками, 4 не проверено; четвёртый аргумент рисует шкалу
r(){ ic $1; DT="$DT${K}●${N} "; case $1 in 0) n0=$((n0+1));; 1) n1=$((n1+1)); WRN=1;; 2) n2=$((n2+1)); BAD=1;; 3) n3=$((n3+1));; 4) n4=$((n4+1)); UNK=1;; esac
  case $1 in 1|2|4) WHY="$WHY$i|$2: $3
";; esac; row "$1" "$2" "${4:+$(br $4) }$3"; }
# q: пригодность на 4-5 лет, на оценку железа не влияет
q(){ ic $1; [ $1 != 4 ] && [ $1 -gt $LG ] && LG=$1
  [ $1 != 0 ] && LW="$LW$i|$2: $3
"; row "$1" "$2" "$3"; }
why(){ local x y; echo "$1" | while IFS='|' read -r x y; do [ -n "$y" ] && { printf '%s' "     $x "; tw 66 "        " "$y"; }; done; }
# a: ответ из браузера, название, если хорошо, оценка проблемы, если плохо
a(){ case "$1" in 0) r 0 "$2" "$3";; 1) r $4 "$2" "$5";; *) MAN=1; r 3 "$2" "не проверено, посмотрите сами до оплаты";; esac; }
ym(){ echo "$(($1/8766)) г $(($1%8766/731)) мес"; }
bot(){ [ -n "$OP" ] && echo "  ${D}└$(rep ─ 74)┘${N}"; OP=""; }
h(){ bot; HC="$3"; echo; echo "  ${D}┌───${N} $1 ${B}$3$2${N} ${D}$(rep ─ $((66-${#2})))┐${N}"; OP=1; }
note(){ echo "  ${D}├─${N} $1"; }
# big: крупное слово итога
big(){ local x; echo; while IFS= read -r x; do echo "     $2$x$N"; done <<< "$1"; echo; }
v(){ echo "$HW" | awk -F': *' -v k="$1" 'index($0,k){print $2;exit}'; }
# w: что идёт сейчас и сколько секунд примерно займёт
w(){ if [ -t 1 ]; then ( k=0; while :; do p=$((k*100/$2)); [ $p -gt 95 ] && p=95; printf '\r\033[K\033[?7l  ⏳ %s%s%s %s\033[?7h' "$GR" "$(br $p)" "$N" "$1"; sleep 1; k=$((k+1)); done ) & TK=$!; else echo "  ⏳ $1"; fi; }
c(){ if [ -n "$TK" ]; then kill $TK 2>/dev/null; wait $TK 2>/dev/null; TK=""; printf '\r\033[K'; fi; }
bat(){ pmset -g batt | grep -Eo '[0-9]+%' | head -1 | tr -d %; }
clear 2>/dev/null
echo; w "Собираю данные о маке" 6
HW=$(system_profiler SPHardwareDataType SPPowerDataType 2>/dev/null)
CH=$(sysctl -n machdep.cpu.brand_string); NC=$(sysctl -n hw.ncpu); MB=$(sysctl -n hw.memsize)
GC=$(system_profiler SPDisplaysDataType 2>/dev/null | awk -F': *' '/Number of Cores/{print $2;exit}')
DI=$(diskutil info disk0 2>/dev/null); NM=$(v "Model Name")
P0=$(bat); pmset -g batt | grep -q "Battery Power" && ONB=1 || ONB=0
DG=$(echo "$DI" | sed -n 's/.*Disk Size:.*(\([0-9]*\) Bytes.*/\1/p'); DG=$((${DG:-0}/1000000000)); [ $DG = 0 ] && DG="?"
GB=$((MB/1073741824)); DU=$(df -k /System/Volumes/Data 2>/dev/null | awk 'NR==2{print int($5)}'); SN=$(v "Serial Number"); c
A=(); while IFS= read -r x; do A[${#A[@]}]="$x"; done <<'ART'
 --------------------------
 *+--::--=--:::-=-=-::-=-=*
 *=:..:--:.:+##**+**##+:.-*
 *-.::--:.*#+:       -*#*.+
 *=:--:. ##:        +#=:##.
 *=-::. +#=  .    :##:  =#+
 *=:... *#- .#*- +#+    -#*
 *=..::::#*   =###:     *#:
 *-.:--: =#*.  .:     .*#=:
 *=--::...:*#*=::.::=*###**
 *+++++++++=--=*###*=--+###=
                         -###-
-****************************#=
==============================
ART
f(){ echo "${D}├─${N} ${GR}$1${N}$2"; }
X=("" "${B}ПРОВЕРКА MACBOOK${N} ${D}перед покупкой${N}" "" "${D}┌────────────${N} ${GR}Что за мак${N} ${D}────────────┐${N}"
"$(f "МОДЕЛЬ    " "${NM:-не удалось узнать}")" "$(f "ЧИП       " "$CH")" "$(f "ЯДРА      " "$NC процессор, ${GC:-?} графика")" "$(f "ПАМЯТЬ    " "$GB ГБ")"
"$(f "ДИСК      " "$DG ГБ${DU:+ $(br $DU) занято $DU%}")" "$(f "СИСТЕМА   " "macOS $(sw_vers -productVersion 2>/dev/null)")" "$(f "СЕРИЙНИК  " "${B}${SN:-не удалось узнать}${N}")" "${D}└────────────────────────────────────┘${N}"
"${YE}Сверьте с объявлением, дном и коробкой${N}")
k=0; while [ $k -lt ${#A[@]} ] || [ $k -lt ${#X[@]} ]; do printf '  %s%-32s%s %s\n' "$PI" "${A[$k]}" "$N" "${X[$k]}"; k=$((k+1)); done
echo; echo "  ${D}5 минут идут тесты, ничего не трогайте. Потом осмотр в браузере.${N}"

h "🔒" "Безопасность" "$GR"
PR=$(profiles status -type enrollment 2>/dev/null)
if echo "$PR" | grep -q ': *Yes'; then r 2 "Организация" "мак под управлением компании, не покупать"
elif echo "$PR" | grep -q ': *No'; then r 0 "Организация" "мак никем не управляется"
else r 4 "Организация" "не удалось узнать"; fi
if grep -v '^ *#' /etc/hosts | grep -qiE 'deviceenrollment|mdmenrollment|iprofiles|albert\.apple'; then r 2 "Обход блокировки" "серверы Apple заблокированы вручную, так прячут MDM"
elif ! CC=$(ls -a /var/db/ConfigurationProfiles/Settings 2>/dev/null); then r 4 "Обход блокировки" "не удалось узнать"
elif echo "$CC" | grep -qE 'cloudConfigRecordFound|cloudConfigHasActivationRecord'; then r 1 "Обход блокировки" "есть след записи организации, проверьте последней командой"
else r 0 "Обход блокировки" "следов нет"; fi
case "$(csrutil status 2>/dev/null)" in *"status: enabled"*) r 0 "Защита macOS" "включена";; *status:*) r 1 "Защита macOS" "выключена или изменена";; *) r 4 "Защита macOS" "не удалось узнать";; esac
case "$(v "Activation Lock")" in Disabled) r 0 "Привязка к iCloud" "отвязан";; Enabled) IC=1; r 3 "Привязка к iCloud" "ещё привязан, до оплаты продавец должен отвязать";; *) IC=1; r 4 "Привязка к iCloud" "не удалось узнать, проверьте в Настройках";; esac

CO=$(ls /Library/LaunchDaemons /Library/LaunchAgents 2>/dev/null | grep -iE 'jamf|kandji|mosyle|intune|airwatch|addigy|jumpcloud|crowdstrike' | head -1)
[ -n "$CO" ] && r 1 "Программы компании" "найдена $CO, спросите, не рабочий ли это мак" || r 0 "Программы компании" "не найдены"

h "🔥" "Как с ним обращались" "$YE"
w "Читаю историю диска" 5
IO=$(ioreg -rn AppleSmartBattery -w0 2>/dev/null; ioreg -rn AppleSmartBatteryPack -w0 2>/dev/null)
g(){ echo "$IO" | grep -Eo "\"$1\" ?= ?[0-9]+" | head -1 | cut -d= -f2 | tr -d ' '; }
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
  if [ "$PU" -gt 30 ]; then r 2 "Износ диска" "$PU%, записано $TB ТБ, очень много" $PU
  elif [ "$PU" -gt 10 ]; then r 1 "Износ диска" "$PU%, записано $TB ТБ, работал много" $PU
  else r 0 "Износ диска" "$PU%, записано $TB ТБ" $PU; fi
  [ "$PU" -gt 5 ] && USED=1
  [ "${ER:-0}" -gt 0 ] && r 2 "Ошибки диска" "$ER, не покупать"
  if echo "$SM" | grep -q 'test result: FAILED' || echo "$SM" | grep 'Critical Warning' | grep -qv '0x00'; then r 2 "Самодиагностика диска" "диск сообщает о неисправности, не покупать"; fi
  if [ "${AGE:-0}" -gt 500 ] && [ -n "$PH" ]; then Q=$((PH*100/AGE))
    if [ $Q -gt 100 ]; then r 1 "Часы работы" "$PH ч, это больше возраста батареи: её меняли"
    elif [ $Q -gt 50 ]; then r 1 "Часы работы" "$PH ч, $Q% жизни под нагрузкой, похоже на работу сутками"; USED=1
    else r 0 "Часы работы" "$PH ч, $Q% времени, на работу сутками не похоже"; fi
  elif [ -n "$PH" ]; then note "ℹ️  Часы работы диска: $PH"; fi
elif [ -z "$SC" ]; then r 4 "Износ диска" "не удалось узнать: программа smartctl не скачалась, подключите Wi-Fi и повторите"
else r 4 "Износ диска" "не удалось узнать: smartctl не прочитал диск, нужны Apple Silicon и macOS 13 или новее"; fi
if [ "${HOT:-0}" -gt 0 ]; then [ "$HOT" -gt 52 ] && r 1 "Пик нагрева батареи" "$HOT °C, хотя бы раз сильно перегревалась" || r 0 "Пик нагрева батареи" "$HOT °C, норма"; else r 4 "Пик нагрева батареи" "не удалось узнать"; fi
PN=$(find /Library/Logs/DiagnosticReports -iname '*panic*' 2>/dev/null | wc -l | tr -d ' ')
if ! ls /Library/Logs/DiagnosticReports >/dev/null 2>&1; then r 4 "Аварийные падения" "не удалось узнать, нужна учётная запись администратора"
elif [ "$PN" = 0 ]; then r 0 "Аварийные падения" "нет"; elif [ "$PN" -lt 3 ]; then r 1 "Аварийные падения" "$PN"; else r 2 "Аварийные падения" "$PN, возможен брак железа"; fi

h "📡" "Видит ли мак свои устройства" "$CN"
w "Ищу камеру, звук и связь" 4
CA=$(system_profiler SPCameraDataType 2>/dev/null); AU=$(system_profiler SPAudioDataType 2>/dev/null); WF=$(system_profiler SPAirPortDataType 2>/dev/null); BT=$(system_profiler SPBluetoothDataType 2>/dev/null)
bi(){ echo "$AU" | awk -v k="$1" '/^        [^ ].*:$/{o=0} index($0,k){o=1} /Transport: Built-in/&&o{f=1} END{exit !f}'; }
c
if echo "$CA" | grep -qE 'FaceTime|MacBook'; then r 0 "Камера" "есть"; elif [ -n "$CA" ]; then r 1 "Камера" "встроенная не найдена, проверьте в Photo Booth"; else r 4 "Камера" "не удалось узнать"; fi
if [ -z "$AU" ]; then r 4 "Звук" "не удалось узнать"
else bi "Input Channels" && r 0 "Микрофон" "есть" || r 2 "Микрофон" "мак его не видит"; bi "Output Channels" && r 0 "Динамики" "есть" || r 2 "Динамики" "мак их не видит"; fi
if echo "$WF" | grep -q 'Card Type'; then r 0 "Wi-Fi" "есть"; elif [ -n "$WF" ]; then r 2 "Wi-Fi" "мак его не видит"; else r 4 "Wi-Fi" "не удалось узнать"; fi
if echo "$BT" | grep -qE 'Chipset|State: O'; then r 0 "Bluetooth" "есть"; elif [ -n "$BT" ]; then r 2 "Bluetooth" "мак его не видит"; else r 4 "Bluetooth" "не удалось узнать"; fi

h "🔧" "Железо под нагрузкой" "$PI"
w "Процессор: 2 минуты на полную, вентилятор может зашуметь" 125
CPU=$(perl -MTime::HiRes=time -e '$n=shift;sub b{my($x,$f)=(1,1);for(1..60000){$x=($x*1103515245+12345)&0x7fffffff;$f=sqrt($f+($x&255))}"$x $f"}$r=b();
$t=time;$c=0;while(time-$t<3){b();$c++}$one=int($c/3);
for $w(1..6){@h=();for(1..$n){pipe(my $i,my $o);if(!fork){$t=time;$c=$e=0;while(time-$t<20){$e++ if b() ne $r;$c++}print $o "$c $e\n";exit}close $o;push @h,$i}
$s=0;for(@h){($c,$e)=split" ",readline $_;$s+=$c;$z+=$e;$c or $z++}1 while wait>0;$m||=$s}printf "%d %d %d %d",$z,100*$s/$m,$one,$m/20' "$NC" 2>/dev/null)
set -- $CPU; c; V=${2:-0}; [ $V -gt 100 ] && V=100; C1=$3; CM=$4; LO=85; case "$NM" in *Air*|*Neo*) LO=60;; esac
if [ -z "$4" ]; then r 4 "Процессор" "тест прервался, повторите"
elif [ "$1" -gt 0 ]; then r 2 "Процессор" "ошибок в расчётах: $1, не покупать"
elif [ "$2" -lt $((LO-20)) ]; then r 2 "Процессор" "ошибок нет, но от жара держит лишь $V% скорости, плохо с охлаждением" $V
elif [ "$2" -lt $LO ]; then r 1 "Процессор" "ошибок нет, от жара держит $V% скорости, возможно, пыль" $V
else r 0 "Процессор" "ошибок нет, держит $V% скорости" $V; fi

w "Диск: пишу и сверяю 4 ГБ" 12
FR=$(df -k /tmp | awk 'NR==2{print int($4/1048576)}')
if [ "$FR" -lt 8 ]; then r 4 "Диск" "свободно всего $FR ГБ, тест пропущен"; else
DK=$(perl -MTime::HiRes=time -e '$f=shift;$s=1<<26;open U,"/dev/urandom";read U,$b,$s;open $o,">",$f or die;fcntl $o,48,1;for $i(0..63){$d=$b^(chr($i)x$s);$t=time;$k=syswrite $o,$d;$W+=time-$t;$k==$s or $z++}$t=time;fcntl $o,51,0;$W+=time-$t;close $o;
open $o,"<",$f;fcntl $o,48,1;for $i(0..63){$d="";$t=time;1 while length($d)<$s&&sysread $o,$d,$s-length $d,length $d;push @q,time-$t;$z++ if $d ne ($b^(chr($i)x$s))}@q=sort{$a<=>$b}@q;printf "%d %d %d",$z,4096/$W,64/$q[32]' "$T/d" 2>/dev/null); rm -f "$T/d"
set -- $DK; c
if [ -z "$3" ]; then r 4 "Диск" "тест прервался, повторите"
elif [ "$1" -gt 0 ] || echo "$DI" | grep -q "SMART Status: *Failing"; then r 2 "Диск" "портит данные или умирает, не покупать"
elif [ "$2" -lt 500 ] || [ "$3" -lt 800 ]; then r 1 "Диск" "данные целы, но медленный: запись $2, чтение $3 МБ/с"
else r 0 "Диск" "данные целы, запись $2, чтение $3 МБ/с"; fi; fi

w "Оперативная память: заполняю и сверяю" 25
MM=$(perl -e '$s=1<<24;$n=int(shift()*.55/$s/4)||1;for(1..4){pipe(my $i,my $o);if(!fork){open U,"/dev/urandom";read U,$b,$s;$e=0;for $p(0,85,170){$m[$_]=$b^(chr(($_+$p)&255)x$s) for 0..$n-1;sleep 2;for(0..$n-1){$e++ if $m[$_] ne ($b^(chr(($_+$p)&255)x$s))}}print $o "$e\n";exit}close $o;push @h,$i}
for(@h){$l=readline $_;defined $l?($z+=$l):$d++}printf "%d %d",$z,$d' "$MB" 2>/dev/null)
set -- $MM; c
if [ "${1:-0}" -gt 0 ]; then r 2 "Оперативная память" "ошибок: $1, не покупать"
elif [ "${2:-1}" -gt 0 ]; then r 4 "Оперативная память" "тест прервался, закройте программы и повторите"
else r 0 "Оперативная память" "три прохода, ошибок нет"; fi

w "Графика: 45 секунд, смотрите в браузер, не сворачивайте" 48
: > "$T/g"; cat > "$T/p" <<'HTML'
<!doctype html><meta charset=utf-8><title>Проверка MacBook</title><style>*{box-sizing:border-box}button{font:600 17px ui-monospace,Menlo,monospace;padding:12px 18px;margin:6px;border:1px solid #3a4a3f;border-radius:10px;background:#17201a;color:#d8f5df;cursor:pointer}button:hover{border-color:#6fdc8c}button:disabled{opacity:.35;cursor:default}#s{max-width:900px;margin:24px auto;line-height:1.5;font-size:18px}#s:not(:empty){border:1px solid #3a4a3f;border-radius:16px;padding:20px 28px;background:#121713}h1{color:#6fdc8c;font-size:30px;margin:6px 0}hr{border:0;border-top:1px solid #2a352d;margin:20px 0}#g{height:6px;max-width:900px;margin:16px auto;border-radius:3px;background:#223}#g i{display:block;height:6px;border-radius:3px;background:#6fdc8c;width:0;transition:width .3s}.k{display:inline-block;min-width:36px;padding:8px 6px;margin:3px;border-radius:7px;border:1px solid #5a3550;background:#2a1a26;color:#f5a9d6;font-size:14px}.y{background:#1d4a2b;border-color:#6fdc8c;color:#fff}#o{position:fixed;inset:0;display:none;cursor:none;z-index:9}#o span{position:absolute;left:50%;bottom:8%;transform:translateX(-50%);padding:12px 20px;border-radius:12px;background:#000c;color:#fff;white-space:nowrap;transition:opacity .6s}</style><body style="margin:0;padding:12px;background:#0b0e0c;color:#e6efe8;font:20px ui-monospace,Menlo,monospace;text-align:center"><p id=m>Тест графики, 45 секунд. Не должно быть полос и квадратов.</p><div id=g><i id=j></i></div><div id=s></div><canvas id=c width=1280 height=800 style="width:80vw"></canvas><script>
const M=document.getElementById('m'),X=document.getElementById('c'),g=X.getContext('webgl',{preserveDrawingBuffer:true}),out=q=>fetch('/r?'+q).catch(()=>{});
if(!g){out('0');Z()}else{const S=(t,s)=>{const o=g.createShader(t);g.shaderSource(o,s);g.compileShader(o);g.attachShader(p,o)},p=g.createProgram();
S(g.VERTEX_SHADER,'attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}');
S(g.FRAGMENT_SHADER,'precision highp float;uniform float t;void main(){vec2 z=(gl_FragCoord.xy/vec2(1280.,800.)-.5)*3.;float s=0.;for(int i=0;i<160;i++){z=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y)+vec2(.36*cos(t)-.4,.5*sin(t*.7));z/=1.+.05*dot(z,z);s+=exp(-length(z));}gl_FragColor=vec4(.5+.5*cos(s*.12+vec3(0.,2.,4.)+t),1.);}');
g.linkProgram(p);g.useProgram(p);g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),g.STATIC_DRAW);const a=g.getAttribLocation(p,'a');g.enableVertexAttribArray(a);g.vertexAttribPointer(a,2,g.FLOAT,false,0,0);
const u=g.getUniformLocation(p,'t'),D=t=>{g.uniform1f(u,t);g.drawArrays(g.TRIANGLES,0,3)},P=()=>{const b=new Uint8Array(4096e3);g.readPixels(0,0,1280,800,g.RGBA,g.UNSIGNED_BYTE,b);return new Uint32Array(b.buffer)},o=new Uint8Array(4);
D(1);const R=P(),T=performance.now();let n=1,k=0,e=0,w=[];const A=x=>Math.round(x.reduce((q,y)=>q+y,0)/x.length);
(function f(){const b=performance.now();for(let i=0;i<n;i++)D((b-T)/1500+i/1e4);g.readPixels(0,0,1,1,g.RGBA,g.UNSIGNED_BYTE,o);const d=Math.max(1,performance.now()-b),s=(b-T)/1e3;
if(s<5){if(d<50)n=Math.ceil(n*1.3)}else w.push(n/d*1e3);if(++k%8==0){D(1);const q=P();if(q.some((y,i)=>y!==R[i]))e++}
if(g.isContextLost()){out('1_1_1');Z();return}
if(s<45)setTimeout(f,0);else{const j=Math.max(1,w.length>>2);out(e+'_'+A(w.slice(0,j))+'_'+A(w.slice(-j)));
Z()}})()}
function Z(){X.style.display='none';let n=0,stop=()=>{};const V=[],s=document.getElementById('s'),
el=(t,x,f)=>{const e=document.createElement(t);e.innerHTML=x;if(f)e.onclick=f;return e},
Q=[['Экран','Были пятна, полосы, точки или тёмные углы? Проверяйте на экране самого мака, не на внешнем мониторе.',b=>{
 const o=el('div',''),t=el('span','← → листать цвета. Пробел или Enter: выйти'),C=['#fff','#f00','#0f0','#00f','#808080','#000'],R=document.documentElement;let i=0,on=false,h;o.id='o';o.append(t);document.body.append(o);
 const full=()=>{if(R.requestFullscreen&&!document.fullscreenElement){const q=R.requestFullscreen();if(q)q.catch(()=>{})}},
 show=()=>{o.style.background=C[i];o.style.display='block'},
 open=()=>{i=0;on=true;if(document.activeElement)document.activeElement.blur();t.style.opacity=1;clearTimeout(h);h=setTimeout(()=>{t.style.opacity=0},5000);show();full()},
 move=d=>{i=(i+d+C.length)%C.length;show();full()},
 close=()=>{on=false;o.style.display='none';if(document.fullscreenElement)document.exitFullscreen()},
 f=e=>{if(!on)return;const k=e.code;if(k=='ArrowRight'||k=='ArrowLeft'){e.preventDefault();move(k=='ArrowRight'?1:-1)}else if(k=='Space'||k=='Enter'||k=='NumpadEnter'){e.preventDefault();if(!e.repeat)close()}},
 u=e=>{if(e.code=='Space'&&document.activeElement==document.body)e.preventDefault()};
 o.onclick=()=>move(1);addEventListener('keydown',f);addEventListener('keyup',u);const p=el('p',''),B=el('button','Показать цвета ещё раз',()=>nat()),nat=()=>{B.disabled=true;p.textContent='Цвета открываются на весь экран. ← → листать, пробел или Enter: выйти.';fetch('/c').then(x=>x.text()).catch(()=>'0').then(x=>{B.disabled=false;p.textContent=x=='external'?'⚠️ Цвета были на внешнем мониторе. Откройте крышку мака и покажите ещё раз.':'';if(x!='builtin'&&x!='external')open()})};b.append(p,B);nat();
 return()=>{clearTimeout(h);removeEventListener('keydown',f);removeEventListener('keyup',u);o.remove()}}],
['Клавиатура','Нажмите каждую клавишу на самом маке. Нажатая станет зелёной. Верхний ряд, fn и Caps Lock проверьте отдельно: яркость, громкость, лампочка.',(b,ok)=>{
 const K='Escape:esc,Backquote:ё,Digit1:1,Digit2:2,Digit3:3,Digit4:4,Digit5:5,Digit6:6,Digit7:7,Digit8:8,Digit9:9,Digit0:0,Minus:-,Equal:=,Backspace:⌫|Tab:⇥,KeyQ:Q,KeyW:W,KeyE:E,KeyR:R,KeyT:T,KeyY:Y,KeyU:U,KeyI:I,KeyO:O,KeyP:P,BracketLeft:[,BracketRight:],Backslash:\\|KeyA:A,KeyS:S,KeyD:D,KeyF:F,KeyG:G,KeyH:H,KeyJ:J,KeyK:K,KeyL:L,Semicolon:;,Quote:\',Enter:⏎|ShiftLeft:⇧ слева,KeyZ:Z,KeyX:X,KeyC:C,KeyV:V,KeyB:B,KeyN:N,KeyM:M,Comma:запятая,Period:точка,Slash:/,ShiftRight:⇧ справа|ControlLeft:⌃,AltLeft:⌥ слева,MetaLeft:⌘ слева,Space:пробел,MetaRight:⌘ справа,AltRight:⌥ справа,ArrowLeft:←,ArrowUp:↑,ArrowDown:↓,ArrowRight:→',m={};let left=0;
 K.split('|').forEach(l=>{const d=el('div','');l.split(',').forEach(x=>{const j=x.indexOf(':'),k=el('span','');k.textContent=x.slice(j+1);k.className='k';m[x.slice(0,j)]=k;left++;d.append(k)});b.append(d)});
 const c=el('p','');b.append(c);const show=()=>{c.textContent=left?'Осталось клавиш: '+left:'Все клавиши отвечают';ok.disabled=left>0};show();
 const f=e=>{e.preventDefault();const k=m[e.code];if(k&&k.className=='k'){k.className='k y';left--;show()}};addEventListener('keydown',f);return()=>removeEventListener('keydown',f)}],
['Трекпад и Touch ID','Трекпад должен нажиматься по всей площади, двумя пальцами листать страницу. Touch ID: Системные настройки, «Touch ID и пароль», добавьте палец.',()=>()=>{}],
['Звук','Отключите наушники и Bluetooth-колонки. Звук должен быть чистым, без хрипа, с нужной стороны.',b=>{let A;const P=(pan,a,z,d)=>{A=A||new(window.AudioContext||window.webkitAudioContext)();A.resume();const o=A.createOscillator(),v=A.createGain(),p=A.createStereoPanner();v.gain.value=.4;p.pan.value=pan;o.frequency.setValueAtTime(a,A.currentTime);o.frequency.exponentialRampToValueAtTime(z,A.currentTime+d);o.connect(v);v.connect(p);p.connect(A.destination);o.start();o.stop(A.currentTime+d)};
 b.append(el('button','Левый',()=>P(-1,440,441,1.5)),el('button','Правый',()=>P(1,440,441,1.5)),el('button','Оба, от низких к высоким',()=>P(0,90,6000,6)));return()=>{if(A)A.close()}}],
['Камера и микрофон','Нажмите «Включить» и разрешите доступ. Изображение должно быть чётким, полоска должна двигаться от голоса. Запись не ведётся.',b=>{let S,A,go=true;const v=el('video',''),l=el('div',''),p=el('p','');v.muted=true;v.playsInline=true;v.style.cssText='width:420px;border-radius:10px;display:none';l.style.cssText='height:14px;width:0;background:#3c8;margin:10px auto';
 b.append(el('button','Включить',async()=>{try{S=await navigator.mediaDevices.getUserMedia({video:true,audio:true});if(!go){S.getTracks().forEach(x=>x.stop());return}v.srcObject=S;v.style.display='inline';v.play();p.textContent='Камера: '+S.getVideoTracks()[0].label+'. Микрофон: '+S.getAudioTracks()[0].label;A=new(window.AudioContext||window.webkitAudioContext)();const n=A.createAnalyser(),u=new Uint8Array(n.fftSize);A.createMediaStreamSource(S).connect(n);(function d(){if(!go)return;n.getByteTimeDomainData(u);l.style.width=Math.min(420,Math.max(...u.map(x=>Math.abs(x-128)))*8)+'px';requestAnimationFrame(d)})()}catch(e){p.textContent='Браузер не дал доступ. Проверьте в программах Photo Booth и «Диктофон», потом ответьте здесь.'}}),el('br',''),v,l,p);return()=>{go=false;if(S)S.getTracks().forEach(x=>x.stop());if(A)A.close()}}],
['Порты','Вставьте зарядку по очереди в каждый порт и подождите пару секунд. В каждом должна появиться надпись «Питание есть».',b=>{const p=el('h2','…');b.append(p);const f=()=>fetch('/p').then(x=>x.text()).then(x=>{p.textContent=x=='1'?'🔌 Питание есть':'Питания нет'}).catch(()=>{p.textContent='Не удалось узнать, смотрите на значок батареи'});f();const h=setInterval(f,1500);return()=>clearInterval(h)}],
['Корпус','Серийник на дне и коробке совпадает с отчётом в Терминале? Нет следов влаги, сорванных винтов, щелей и вздутия, крышка держится ровно?',()=>()=>{}]];
function N(){stop();document.getElementById('j').style.width=n*100/Q.length+'%';s.innerHTML='';if(n==Q.length){fetch('/m?'+V.join('_')).then(()=>{M.textContent='Готово, вернитесь в Терминал: там итог.'}).catch(()=>{M.textContent='Терминал не ответил. Посмотрите итог там.'});return}
 M.textContent='Осмотр руками, шаг '+(n+1)+' из '+Q.length;const q=Q[n],b=el('div',''),A=v=>()=>{V.push(v);n++;N()},ok=el('button','✅ Всё в порядке',A(0));s.append(el('h1',q[0]),el('p',q[1]),b,el('hr',''),ok,el('button','❌ Есть проблема',A(1)),el('button','Пропустить',A(2)));stop=q[2](b,ok)}N()}
</script>
HTML
# цвета для проверки экрана: своё окно поверх всего, без браузера
cat > "$T/c.js" <<'JXA'
ObjC.import('AppKit');ObjC.import('CoreGraphics');ObjC.bindFunction('CGDisplayIsBuiltin',['int',['unsigned int']]);
function run(){const app=$.NSApplication.sharedApplication,ws=$.NSWorkspace.sharedWorkspace,was=ws.frontmostApplication;app.setActivationPolicy(1);app.finishLaunching;
let S=$.NSScreen.mainScreen,built=false;const L=$.NSScreen.screens;for(let i=0;i<L.count;i++){const x=L.objectAtIndex(i),id=x.deviceDescription.objectForKey('NSScreenNumber').unsignedIntValue;if($.CGDisplayIsBuiltin(id)){S=x;built=true}}
ObjC.registerSubclass({name:'MCWindow',superclass:'NSWindow',methods:{canBecomeKeyWindow:{types:['bool',[]],implementation:()=>true}}});
const F=S.frame,w=$.MCWindow.alloc.initWithContentRectStyleMaskBackingDefer(F,0,2,false),C=[[1,1,1],[1,0,0],[0,1,0],[0,0,1],[.5,.5,.5],[0,0,0]];let i=0;
const show=()=>{w.backgroundColor=$.NSColor.colorWithSRGBRedGreenBlueAlpha(C[i][0],C[i][1],C[i][2],1);w.display};
w.level=1000;const t=$.NSTextField.labelWithString('  ← → листать цвета.  Пробел или Enter: выйти  ');t.font=$.NSFont.systemFontOfSize(20);t.textColor=$.NSColor.whiteColor;t.backgroundColor=$.NSColor.blackColor;t.drawsBackground=true;t.sizeToFit;
t.setFrameOrigin($.NSMakePoint((F.size.width-t.frame.size.width)/2,F.size.height*.08));w.contentView.addSubview(t);
show();w.makeKeyAndOrderFront(null);app.activateIgnoringOtherApps(true);$.NSCursor.hide;
const T0=Date.now();let on=true,seen=false;
while(on&&Date.now()-T0<6e5){if(Date.now()-T0>5000)t.hidden=true;
if(app.isActive)seen=true;else if(!seen){if(Date.now()-T0>2000)break;app.activateIgnoringOtherApps(true);w.makeKeyAndOrderFront(null)}
const e=app.nextEventMatchingMaskUntilDateInModeDequeue(4294967295,$.NSDate.dateWithTimeIntervalSinceNow(.2),$.NSDefaultRunLoopMode,true);if(e.isNil())continue;
if(e.type==10){const k=e.keyCode;if(k==124)i=(i+1)%6;else if(k==123)i=(i+5)%6;else if((k==49||k==36||k==76)&&!e.isARepeat)on=false;show()}
else if(e.type==1){app.activateIgnoringOtherApps(true);w.makeKeyAndOrderFront(null);i=(i+1)%6;show()}else app.sendEvent(e)}
$.NSCursor.unhide;w.orderOut(null);if(!was.isNil())was.activateWithOptions(2);return seen?(built?'builtin':'external'):'nofocus'}
JXA
perl -MIO::Socket::INET -e '($p,$f,$m,$j)=@ARGV;open F,$p;local $/;$h=<F>;$/="\n";$s=IO::Socket::INET->new(Listen=>9,LocalAddr=>"127.0.0.1") or exit;system "open","http://127.0.0.1:".$s->sockport."/";alarm 1100;$SIG{CHLD}="IGNORE";$SIG{TERM}=$SIG{ALRM}=sub{exit 0};
while(1){$c=$s->accept or next;if(!fork){$SIG{ALRM}="DEFAULT";alarm 5;$q=<$c>;while(<$c>){last if /^\r?\n$/}$y="HTTP/1.0 200 OK\r\nCache-Control: no-store\r\nContent-Type: text/";
if($q=~m{ /([rm])\?([\d_]+) }){open O,">",$1 eq "r"?$f:$m;print O $2;close O;print $c "${y}plain\r\n\r\n"}elsif($q=~m{ /c }){alarm 0;$SIG{CHLD}="DEFAULT";$x=`osascript -l JavaScript $j 2>/dev/null`;print $c "${y}plain\r\n\r\n",$x=~/(builtin|external)/?$1:0}elsif($q=~m{ /p }){print $c "${y}plain\r\n\r\n",(`pmset -g batt`=~/AC Power/?1:0)}else{print $c "${y}html\r\n\r\n$h"}close $c;exit}close $c}' "$T/p" "$T/g" "$T/m" "$T/c.js" >/dev/null 2>&1 &
SP=$!; k=0; while [ ! -s "$T/g" ] && [ $k -lt 100 ] && kill -0 $SP 2>/dev/null; do sleep 1; k=$((k+1)); done; P1=$(bat)
set -- $(tr _ ' ' < "$T/g" 2>/dev/null); c; G1=$2
if [ -z "$3" ]; then r 4 "Графика" "тест не завершился, повторите и не сворачивайте браузер"
elif [ "$1" -gt 0 ]; then r 2 "Графика" "ошибок в картинке: $1, не покупать"
else Q=$(($3*100/($2>0?$2:1))); [ $Q -gt 100 ] && Q=100
  if [ $Q -lt 50 ]; then r 1 "Графика" "ошибок нет, но от жара держит лишь $Q% скорости" $Q; else r 0 "Графика" "ошибок нет, держит $Q% скорости" $Q; fi; fi

h "🔋" "Батарея" "$GR"
CP=$(v "Maximum Capacity" | tr -dc 0-9); CY=$(v "Cycle Count"); CO=$(v "Condition"); PF=$(g PermanentFailureStatus)
AG=""; [ "${AGE:-0}" -gt 0 ] && AG=", возраст $((AGE/8766)) г $((AGE%8766/730)) мес"
if [ -z "$CP" ] || [ -z "$CO" ]; then r 4 "Здоровье" "не удалось узнать"
elif [ "$CP" -lt 80 ] || [ "$CO" != Normal ]; then r 1 "Здоровье" "$CP%, $CY циклов$AG, нужна замена, просите скидку" $CP
else r 0 "Здоровье" "$CP%, $CY циклов$AG" $CP; fi
[ "${PF:-0}" -gt 0 ] && r 2 "Электроника батареи" "сообщает о неисправности, нужна замена"
[ "${CP:-100}" -lt 90 ] && USED=1
if [ -z "$P0" ] || [ -z "$P1" ]; then r 4 "Под нагрузкой" "не удалось узнать"
elif [ $ONB = 1 ]; then [ $((P0-P1)) -gt 12 ] && r 2 "Под нагрузкой" "упала с $P0% до $P1%, просаживается" || r 0 "Под нагрузкой" "с $P0% до $P1%, норма"
else r 3 "Под нагрузкой" "мак был на зарядке, отключите и повторите"; fi

h "👀" "Осмотр руками" "$CN"
if [ -s "$T/g" ]; then
  note "${B}Вернитесь в браузер и пройдите 7 шагов.${N} Пропустить: введите здесь q и Enter"
  TT=0; if { : </dev/tty; } 2>/dev/null; then TT=1; perl -MPOSIX -e 'tcflush(0,TCIFLUSH)' </dev/tty 2>/dev/null; fi
  k=0; while [ ! -s "$T/m" ] && [ $k -lt 900 ] && kill -0 $SP 2>/dev/null; do
    if [ $TT = 1 ]; then x=""; read -t 1 x </dev/tty 2>/dev/null; case "$x" in q|Q|й|Й) break;; esac; else sleep 1; fi; k=$((k+1)); done
fi
if [ -s "$T/m" ]; then set -- $(tr _ ' ' < "$T/m")
  a "$1" "Экран" "чистый" 2 "есть дефект, ремонт очень дорогой"
  a "$2" "Клавиатура" "все клавиши отвечают" 1 "есть проблема, узнайте цену ремонта"
  a "$3" "Трекпад и Touch ID" "работают" 1 "есть проблема, узнайте цену ремонта"
  a "$4" "Звук" "чистый" 1 "есть проблема, узнайте цену ремонта"
  a "$5" "Камера и микрофон" "работают" 1 "есть проблема, узнайте цену ремонта"
  a "$6" "Порты" "заряжают" 1 "есть проблема, возможен ремонт платы"
  a "$7" "Корпус и серийник" "в порядке" 2 "следы вскрытия, влаги или чужой серийник"
else MAN=1; r 3 "Осмотр" "не пройден: экран, клавиши, Touch ID, звук, камера, порты, корпус"; fi

h "📅" "Хватит ли на 4-5 лет" "$YE"
HC="$YE"; case "$CH" in *Intel*) q 2 "Процессор" "Intel, новых macOS для него не будет";; "Apple M1"*) q 1 "Процессор" "$CH, обновления macOS закончатся раньше, чем у более новых";; Apple*) q 0 "Процессор" "$CH, запас есть";; *) q 4 "Процессор" "не удалось узнать";; esac
[ $GB -lt 16 ] && q 1 "Память" "$GB ГБ, на такой срок мало, добавить нельзя" || q 0 "Память" "$GB ГБ"
if [ "$DG" = "?" ]; then q 4 "Место" "не удалось узнать"; elif [ $DG -lt 400 ]; then q 1 "Место" "$DG ГБ, хватит, если не хранить много файлов, увеличить нельзя"; else q 0 "Место" "$DG ГБ"; fi
if [ -z "$CP" ] || [ "${AGE:-0}" -lt 2000 ]; then q 4 "Батарея" "мало данных для прогноза"
elif [ "$CP" -le 80 ]; then q 1 "Батарея" "пора менять, вычтите замену из цены"
elif [ "$CP" -ge 98 ]; then q 0 "Батарея" "почти не изношена"
else BL=$(((CP-80)*AGE/(100-CP))); [ $BL -lt 35064 ] && q 1 "Батарея" "до замены примерно $(ym $BL), если пользоваться так же" || q 0 "Батарея" "до замены больше 4 лет, если пользоваться так же"; fi
if [ -z "$PU" ] || [ "${AGE:-0}" -lt 2000 ]; then q 4 "Ресурс диска" "мало данных для прогноза"
elif [ "$PU" -lt 1 ]; then q 0 "Ресурс диска" "почти не израсходован"
else DL=$(((100-PU)*AGE/PU/8766)); if [ $DL -lt 5 ]; then q 2 "Ресурс диска" "при таком темпе примерно на $DL г"; elif [ $DL -lt 10 ]; then q 1 "Ресурс диска" "при таком темпе примерно на $DL лет"; else q 0 "Ресурс диска" "при таком темпе больше 10 лет"; fi; fi

bot; HC=""
if [ $BAD = 1 ]; then VC=$RE; VT="❌ НЕ БРАТЬ"; VW="  ██████  ██████████    ████    ████████
██            ██      ██    ██  ██    ██
██            ██      ██    ██  ██    ██
██            ██      ██    ██  ██    ██
  ██████      ██        ████    ██    ██"
elif [ $UNK = 1 ]; then VC=$CN; VT="➖ ПРОВЕРЕНО НЕ ВСЁ, ПОВТОРИТЕ"; VW="██████    ██████    ██████
      ██        ██        ██
  ████      ████      ████

  ██        ██        ██"
elif [ $WRN = 1 ]; then VC=$YE; VT="⚠️  МОЖНО, НО УТОЧНИТЕ И ТОРГУЙТЕСЬ"; VW="██████████    ████    ██████    ████████
    ██      ██    ██  ██    ██  ██
    ██      ██    ██  ██████    ██
    ██      ██    ██  ██        ██
    ██        ████    ██        ██"
else VC=$GR; VW="████████    ████      ██████    ████████  ██    ██
██        ██    ██    ██  ██    ██        ██    ██
██        ██    ██    ██  ██    ██████    ████████
██        ██    ██  ██████████  ██        ██    ██
██          ████    ██      ██  ████████  ██    ██"
  if [ $MAN = 1 ]; then VT="✅ ТЕСТЫ ПРОЙДЕНЫ, остался осмотр руками"; elif [ $USED = 1 ]; then VT="✅ ЖЕЛЕЗО ИСПРАВНО, обычный износ для б/у"; else VT="✅ ЖЕЛЕЗО ИСПРАВНО, ПОЧТИ КАК НОВЫЙ"; fi; fi
echo; echo "  $VC$(rep ━ 76)$N"
big "$VW" "$VC"
echo "     ${B}$VT${N}"; echo
echo "     $DT"; echo "     ✅ $n0   ⚠️  $n1   ❌ $n2   👉 $n3   ➖ $n4"
echo "  $VC$(rep ━ 76)$N"
[ -n "$WHY" ] && { echo; echo "  ${B}Почему так:${N}"; why "$(echo "$WHY" | grep "^❌"; echo "$WHY" | grep -v "^❌")"; }
if [ $BAD = 0 ]; then echo
  case $LG in 0) x="${GR}подходит";; 1) x="${YE}с оговорками";; 2) x="${RE}не советую";; esac; echo "  ${B}📅 На 4-5 лет: $x${N}"
  why "$LW"
  echo; echo "  ${B}💳 ПОКА НЕ ПЛАТИТЕ. Сначала:${N}"; k=1; st(){ printf '%s' "     ${GR}$k.${N} "; tw 68 "        " "$1"; k=$((k+1)); }
  [ $UNK = 1 ] && st "Повторите проверку, чтобы не осталось ➖"
  [ $MAN = 1 ] && st "Осмотрите руками всё, что отмечено 👉"
  [ $IC = 1 ] && st "Продавец при вас выходит из iCloud"
  st "Продавец стирает мак: Системные настройки, Основные, Перенос или сброс"
  st "Включите мак с Wi-Fi. Он не должен просить чужой Apple ID или показывать удалённое управление"
  st "Вставьте в Терминал: ${B}sudo profiles show -type enrollment${N}"; echo "        Нужен ответ: ${GR}Client is not DEP enabled${N}"
  echo; echo "  ${GR}Всё сошлось и цена устраивает? Тогда можно платить.${N}"; fi
echo
echo "  ${D}📊 Баллы: ядро ${C1:-?}, процессор ${CM:-?}, графика ${G1:-?}${N}"; echo
}
main </dev/null
