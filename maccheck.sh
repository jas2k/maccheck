main(){
T=$(mktemp -d /tmp/mc.XXXXXX); SP=""; TK=""; trap '[ -n "$TK" ] && kill $TK 2>/dev/null; [ -n "$SP" ] && kill $SP 2>/dev/null; rm -rf "$T"' EXIT; trap 'exit 1' INT TERM
caffeinate -dims -w $$ 2>/dev/null &
LC_ALL=en_US.UTF-8
B=""; N=""; D=""; GR=""; YE=""; RE=""; PI=""; CN=""
if [ -t 1 ]; then e=$(printf '\033['); B="${e}1m"; N="${e}0m"; D="${e}90m"; GR="${e}32m"; YE="${e}33m"; RE="${e}31m"; PI="${e}35m"; CN="${e}36m"; fi
BAD=0; WRN=0; UNK=0; USED=0; MAN=0; IC=0; DEP=1; LG=0; LW=""; WHY=""; OP=""; HC=""; TK=""; DT=""; n0=0; n1=0; n2=0; n3=0; n4=0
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
elif echo "$PR" | grep -q ': *No'; then r 0 "Организация" "сейчас маком никто не управляет"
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
<!doctype html><html lang=ru><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>Проверка MacBook</title><style>
:root{color-scheme:dark;--base:#000;--tile:#151517;--surface:#232327;--s2:#2c2c31;--sep:rgba(255,255,255,.06);--ink:#f3f3f3;--dim:#9a9a9a;--faint:#616161;--cta:#f3f3f3;--ctaink:#111;--raised:#121214;--well:#0c0c0d;--ok:#33c37e;--bad:#ff4d4f;--ava:linear-gradient(180deg,#1c1c1c,#4a4a4a);--spot:radial-gradient(closest-side,rgba(255,255,255,.11),rgba(255,255,255,.03) 60%,transparent)}
@media(prefers-color-scheme:light){:root{color-scheme:light;--base:#f2f2f7;--tile:#fff;--surface:#ebebf0;--s2:#e0e0e6;--sep:rgba(0,0,0,.06);--ink:#0b0b0c;--dim:#6c6c70;--faint:#a1a1a6;--cta:#111113;--ctaink:#fff;--raised:#fff;--well:#f0f0f3;--ok:#1d9e5f;--bad:#e5383b;--ava:linear-gradient(180deg,#fff,#dcdce1);--spot:radial-gradient(closest-side,rgba(0,0,0,.06),rgba(0,0,0,.02) 60%,transparent)}}
*{box-sizing:border-box;margin:0;scrollbar-width:none}*::-webkit-scrollbar{display:none}
body{background:var(--base);color:var(--ink);font:15px/1.5 -apple-system,BlinkMacSystemFont,"SF Pro Text","SF Pro Display",sans-serif;-webkit-font-smoothing:antialiased;user-select:none;min-height:100vh;display:flex;flex-direction:column}
button{font:inherit;color:inherit;border:0;cursor:pointer;transition:transform .15s,opacity .15s}button:active{transform:scale(.98)}button:disabled{opacity:.5;cursor:default;transform:none}button:focus-visible{outline:2px solid var(--dim);outline-offset:3px}
header{position:sticky;top:0;z-index:3;display:flex;align-items:center;gap:12px;padding:12px 16px;width:100%;max-width:760px;margin:auto;margin-bottom:0;margin-top:0;background:var(--base)}
header b{flex:1;text-align:center;font-size:16px;font-weight:600}header i{width:44px}.rb{width:44px;height:44px;border-radius:50%;background:var(--raised);display:grid;place-items:center}
main{flex:1;width:100%;max-width:600px;margin:0 auto;padding:4px 16px 20px}main.wide{max-width:760px}
.up{animation:up .28s cubic-bezier(.22,1,.36,1) both}@keyframes up{from{opacity:0;transform:translateY(6px)}}
.nav{display:flex;justify-content:space-between;max-width:568px;margin:0 auto 18px}.nav div{flex:1;min-width:0;display:flex;flex-direction:column;align-items:center;gap:6px;font-size:12px;font-weight:500;color:var(--dim)}
.nav span{position:relative;width:60px;height:60px;border-radius:50%;background:var(--tile);display:grid;place-items:center;font-size:27px;transition:background .2s}.nav .on{color:var(--ink)}.nav .on span{background:var(--s2)}
.nav em{position:absolute;right:-1px;bottom:-1px;width:21px;height:21px;border-radius:50%;border:2px solid var(--base);background:var(--cta);color:var(--ctaink);font:700 11px/17px -apple-system;text-align:center}.nav .b em{background:var(--bad);color:#fff}.nav .z em{background:var(--s2);color:var(--dim)}
.hero{text-align:center;padding:2px 4px 18px}.ava{width:96px;height:96px;border-radius:50%;background:var(--ava);display:grid;place-items:center;margin:0 auto 12px;font-size:50px}
h1{font-size:28px;line-height:1.1;font-weight:700;letter-spacing:-.035em}.hero p{color:var(--dim);margin-top:6px}
.tile{background:var(--tile);border-radius:22px;padding:16px}.tile+.tile,.lab+.tile{margin-top:10px}.lab:empty{display:none}.lab{font-size:13px;color:var(--dim);margin:18px 7px 0}
.row{display:flex;align-items:center;gap:14px;min-height:44px;padding:6px 0;font-size:15px}.row+.row{border-top:1px solid var(--sep)}.row u{text-decoration:none;flex:none;width:40px;height:40px;display:grid;place-items:center;background:var(--spot);font-size:21px}.row b{flex:1;font-weight:600}.row s{text-decoration:none;color:var(--dim)}
.act{display:flex;gap:10px;flex-wrap:wrap}.act button{flex:1;min-width:130px;height:46px;border-radius:16px;background:var(--well);font-weight:600;white-space:nowrap;padding:0 14px}
footer{position:sticky;bottom:0;width:100%;max-width:600px;margin:0 auto;padding:12px 16px 16px;background:linear-gradient(transparent,var(--base) 22%);display:flex;gap:8px}
footer button{height:54px;border-radius:20px;font-size:16px;font-weight:600;padding:0 18px;background:var(--tile);white-space:nowrap}footer .p{flex:1;background:var(--cta);color:var(--ctaink)}
.bar{height:6px;border-radius:3px;background:var(--surface);overflow:hidden;margin-top:14px}.bar i{display:block;height:100%;width:0;border-radius:3px;background:var(--cta);transition:width .5s linear}
#c{display:block;width:100%;border-radius:14px}video{display:none;width:100%;border-radius:14px;transform:scaleX(-1)}
.kb{display:flex;flex-direction:column;gap:6px}.kb div{display:flex;gap:6px}.k{flex:1 1 0;min-width:0;height:44px;border-radius:10px;background:var(--surface);color:var(--dim);display:grid;place-items:center;font-size:14px;font-weight:600;transition:background .12s,color .12s}.k.y{background:var(--cta);color:var(--ctaink)}.k.n{opacity:.35}.kb .v{display:flex;flex-direction:column;gap:2px;flex:1 1 0}.v .k{height:21px;flex:none;font-size:11px;border-radius:7px}
.pw{text-align:center;padding:14px 0}.pw b{display:block;font-size:22px;font-weight:600}.pw p{color:var(--dim)}
#o{position:fixed;inset:0;display:none;cursor:none;z-index:9}#o span{position:absolute;left:50%;bottom:8%;transform:translateX(-50%);padding:12px 20px;border-radius:20px;background:#000c;color:#fff;white-space:nowrap;transition:opacity .6s}
@media(max-width:520px){.nav span{width:44px;height:44px;font-size:20px}.nav div{font-size:10px}.k{height:38px;font-size:12px}footer{flex-wrap:wrap}footer .p{flex:1 0 100%}footer button{flex:1}}
@media(prefers-reduced-motion:reduce){.up{animation:none}}
</style><body><header><button class=rb id=bk aria-label=Назад style="visibility:hidden"><svg width=20 height=20 viewBox="0 0 24 24" fill=none stroke=currentColor stroke-width=2.4 stroke-linecap=round stroke-linejoin=round><path d="M15 5l-7 7 7 7"/></svg></button><b>Проверка MacBook</b><i></i></header>
<main id=w><section id=t class=up><div class=hero><div class=ava>🎮</div><h1>Тест графики</h1><p>45 секунд. Не сворачивайте окно. На картинке не должно быть полос и квадратов.</p></div><div class=tile><canvas id=c width=1280 height=800></canvas><div class=bar><i id=tb></i></div></div></section><div id=s></div></main><footer id=ft hidden></footer><script>
const X=document.getElementById('c'),g=X.getContext('webgl',{preserveDrawingBuffer:true}),out=q=>fetch('/r?'+q).catch(()=>{});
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
const TI=setInterval(()=>{document.getElementById('tb').style.width=Math.min(100,performance.now()/450)+'%'},500);
function Z(){clearInterval(TI);document.getElementById('t').remove();let n=0,stop=()=>{};const V=[],I=x=>document.getElementById(x),s=I('s'),ft=I('ft'),bk=I('bk'),
el=(t,x,f,c)=>{const e=document.createElement(t);e.innerHTML=x;if(f)e.onclick=f;if(c)e.className=c;return e},
rows=(b,a)=>a.forEach(x=>b.append(el('div','<u>'+x[0]+'</u><b>'+x[1]+'</b><s>'+(x[2]||'')+'</s>',null,'row'))),
Q=[['💻','Экран','Экран','Были пятна, полосы, точки или тёмные углы? Смотрите на экране самого мака, не на внешнем мониторе.',b=>{
 const o=el('div',''),t=el('span','← → листать цвета. Пробел или Enter: выйти'),C=['#fff','#f00','#0f0','#00f','#808080','#000'],R=document.documentElement;let i=0,on=false,h;o.id='o';o.append(t);document.body.append(o);
 const full=()=>{if(R.requestFullscreen&&!document.fullscreenElement){const q=R.requestFullscreen();if(q)q.catch(()=>{})}},
 show=()=>{o.style.background=C[i];o.style.display='block'},
 open=()=>{i=0;on=true;if(document.activeElement)document.activeElement.blur();t.style.opacity=1;clearTimeout(h);h=setTimeout(()=>{t.style.opacity=0},5000);show();full()},
 move=d=>{i=(i+d+C.length)%C.length;show();full()},
 close=()=>{on=false;o.style.display='none';if(document.fullscreenElement)document.exitFullscreen()},
 f=e=>{if(!on)return;const k=e.code;if(k=='ArrowRight'||k=='ArrowLeft'){e.preventDefault();move(k=='ArrowRight'?1:-1)}else if(k=='Space'||k=='Enter'||k=='NumpadEnter'){e.preventDefault();if(!e.repeat)close()}},
 u=e=>{if(e.code=='Space'&&document.activeElement==document.body)e.preventDefault()};
 o.onclick=()=>move(1);addEventListener('keydown',f);addEventListener('keyup',u);
 rows(b,[['⬅️','Листать цвета','← →'],['⏎','Выйти','пробел или Enter']]);const p=el('p','',null,'lab'),a=el('div','',null,'act'),B=el('button','Показать цвета ещё раз',()=>nat()),
 nat=()=>{B.disabled=true;B.textContent='Цвета открыты на весь экран';fetch('/c').then(x=>x.text()).catch(()=>'0').then(x=>{B.disabled=false;B.textContent='Показать цвета ещё раз';p.textContent=x=='external'?'Цвета были на внешнем мониторе. Откройте крышку мака и покажите ещё раз.':'';if(x!='builtin'&&x!='external')open()})};
 a.style.marginTop='10px';a.append(B);b.append(a,p);nat();
 return()=>{clearTimeout(h);removeEventListener('keydown',f);removeEventListener('keyup',u);o.remove()}}],
['⌨️','Клавиши','Клавиатура','Нажмите каждую клавишу на самом маке. Нажатая загорится.',(b,ok)=>{
 const K=[['Escape:esc:1.5','-:верхний ряд, fn и caps проверьте отдельно:13'],['Backquote:`','Digit1:1','Digit2:2','Digit3:3','Digit4:4','Digit5:5','Digit6:6','Digit7:7','Digit8:8','Digit9:9','Digit0:0','Minus:−','Equal:=','Backspace:⌫:1.5'],
 ['Tab:⇥:1.5','KeyQ:Q','KeyW:W','KeyE:E','KeyR:R','KeyT:T','KeyY:Y','KeyU:U','KeyI:I','KeyO:O','KeyP:P','BracketLeft:[','BracketRight:]','Backslash:\\'],
 ['-:caps:1.8','KeyA:A','KeyS:S','KeyD:D','KeyF:F','KeyG:G','KeyH:H','KeyJ:J','KeyK:K','KeyL:L','Semicolon:;','Quote:\'','Enter:⏎:1.8'],
 ['ShiftLeft:⇧:2.3','KeyZ:Z','KeyX:X','KeyC:C','KeyV:V','KeyB:B','KeyN:N','KeyM:M','Comma:,','Period:.','Slash:/','ShiftRight:⇧:2.3'],
 ['-:fn','ControlLeft:⌃','AltLeft:⌥','MetaLeft:⌘:1.3','Space:пробел:5.4','MetaRight:⌘:1.3','AltRight:⌥','ArrowLeft:←','^','ArrowRight:→']],m={},kb=el('div','',null,'kb');let left=0;
 const key=x=>{const a=x.split(':'),k=el('span','',null,a[0]=='-'?'k n':'k');k.textContent=a[1];k.style.flexGrow=a[2]||1;if(a[0]!='-'){m[a[0]]=k;left++}return k};
 K.forEach(l=>{const d=el('div','');l.forEach(x=>{if(x=='^'){const v=el('span','',null,'v');v.append(key('ArrowUp:↑'),key('ArrowDown:↓'));d.append(v)}else d.append(key(x))});kb.append(d)});b.append(kb);
 const c=el('div','',null,'bar'),j=el('i','');c.append(j);const all=left,show=()=>{j.style.width=(all-left)*100/all+'%';ok.disabled=left>0;ok.textContent=left?'Осталось клавиш: '+left:'Всё в порядке'};b.append(c);show();
 const f=e=>{e.preventDefault();const k=m[e.code];if(k&&k.className=='k'){k.className='k y';left--;show()}};addEventListener('keydown',f);return()=>removeEventListener('keydown',f)},1],
['👆','Трекпад','Трекпад и Touch ID','Проверьте руками и ответьте внизу.',b=>{rows(b,[['👆','Нажимается по всей площади','углы и центр'],['✌️','Листает двумя пальцами','вверх и вниз'],['🔐','Touch ID узнаёт палец','Настройки, «Touch ID и пароль»']]);return()=>{}}],
['🔊','Звук','Звук','Отключите наушники и колонки. Звук должен быть чистым, без хрипа.',b=>{let A;const P=(pan,a,z,d)=>{A=A||new(window.AudioContext||window.webkitAudioContext)();A.resume();const o=A.createOscillator(),v=A.createGain(),p=A.createStereoPanner();v.gain.value=.4;p.pan.value=pan;o.frequency.setValueAtTime(a,A.currentTime);o.frequency.exponentialRampToValueAtTime(z,A.currentTime+d);o.connect(v);v.connect(p);p.connect(A.destination);o.start();o.stop(A.currentTime+d)},
 a=el('div','',null,'act');a.append(el('button','Левый',()=>P(-1,440,441,1.5)),el('button','Правый',()=>P(1,440,441,1.5)),el('button','Оба сразу',()=>P(0,90,6000,6)));b.append(a);return()=>{if(A)A.close()}}],
['📷','Камера','Камера и микрофон','Изображение должно быть чётким, полоска должна двигаться от голоса.',b=>{let S,A,go=true;const v=el('video',''),c=el('div','',null,'bar'),l=el('i',''),p=el('p','Нажмите «Включить» и разрешите доступ. Запись не ведётся.',null,'lab'),a=el('div','',null,'act');p.style.margin='10px 4px 0';c.append(l);l.style.transition='none';v.muted=true;v.playsInline=true;c.hidden=true;
 a.append(el('button','Включить',async()=>{try{S=await navigator.mediaDevices.getUserMedia({video:true,audio:true});if(!go){S.getTracks().forEach(x=>x.stop());return}a.remove();v.srcObject=S;v.style.display='block';c.hidden=false;v.play();p.textContent=S.getVideoTracks()[0].label+' · '+S.getAudioTracks()[0].label;A=new(window.AudioContext||window.webkitAudioContext)();const n=A.createAnalyser(),u=new Uint8Array(n.fftSize);A.createMediaStreamSource(S).connect(n);(function d(){if(!go)return;n.getByteTimeDomainData(u);l.style.width=Math.min(100,Math.max(...u.map(x=>Math.abs(x-128)))*2)+'%';requestAnimationFrame(d)})()}catch(e){p.textContent='Браузер не дал доступ. Проверьте в программах Photo Booth и «Диктофон», потом ответьте здесь.'}}));b.append(v,c,a,p);return()=>{go=false;if(S)S.getTracks().forEach(x=>x.stop());if(A)A.close()}}],
['🔌','Порты','Порты','Вставьте зарядку по очереди в каждый порт и подождите пару секунд.',b=>{const d=el('div','<b>…</b><p></p>',null,'pw');b.append(d);const f=()=>fetch('/p').then(x=>x.text()).then(x=>{d.firstChild.textContent=x=='1'?'⚡️ Зарядка идёт':'Зарядки нет';d.lastChild.textContent=x=='1'?'Этот порт работает, пробуйте следующий':'Вставьте кабель'}).catch(()=>{d.firstChild.textContent='Не удалось узнать';d.lastChild.textContent='Смотрите на значок батареи'});f();const h=setInterval(f,1500);return()=>clearInterval(h)}],
['🔍','Корпус','Корпус и серийник','Осмотрите мак со всех сторон.',b=>{rows(b,[['🔢','Серийник совпадает','дно, коробка, Терминал'],['💧','Нет следов влаги','порты и клавиши'],['🔩','Винты целые','не сорваны'],['📐','Крышка ровная','нет щелей и вздутия']]);return()=>{}}]],
W=['готово','есть проблема','пропущено'],
nav=()=>{const d=el('div','',null,'nav');Q.forEach((q,i)=>{const r=V[i],x=el('div','<span>'+q[0]+(i<V.length?'<em>'+'✓!–'[r]+'</em>':'')+'</span>'+q[1],null,(i==n?'on ':'')+(i<V.length?' bz'.charAt(r):''));d.append(x)});return d};
function N(){stop();stop=()=>{};s.innerHTML='';ft.innerHTML='';bk.style.visibility=n&&n<Q.length?'visible':'hidden';scrollTo(0,0);I('w').className='';
 if(n==Q.length){ft.hidden=true;const h=el('div','<div class=ava>⏳</div><h1>Отправляю ответы</h1><p>Секунду</p>',null,'hero up'),g=el('div','',null,'tile up');rows(g,Q.map((q,i)=>[q[0],q[2],W[V[i]]]));s.append(h,g);
  fetch('/m?'+V.join('_')).then(()=>{h.innerHTML='<div class=ava>'+(V.includes(1)?'📝':'✅')+'</div><h1>Осмотр пройден</h1><p>Вернитесь в Терминал: там итог и что делать дальше.</p>'}).catch(()=>{h.innerHTML='<div class=ava>🤔</div><h1>Терминал не ответил</h1><p>Посмотрите итог в Терминале или запустите проверку ещё раз.</p>'});return}
 const q=Q[n],b=el('div','',null,'tile'),d=el('div','',null,'up'),A=v=>()=>{V.push(v);n++;N()},ok=el('button','Всё в порядке',A(0),'p');if(q[5])I('w').className='wide';
 d.append(el('div',(q[5]?'':'<div class=ava>'+q[0]+'</div>')+'<h1>'+q[2]+'</h1><p>'+q[3]+'</p>',null,'hero'),b);s.append(nav(),d);
 ft.hidden=false;ft.append(ok,el('button','Есть проблема',A(1)),el('button','Пропустить',A(2)));stop=q[4](b,ok)}
bk.onclick=()=>{if(n&&n<Q.length){n--;V.length=n;N()}};N()}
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

h "🏢" "Спросить у Apple" "$PI"
note "Последний вопрос: записан ли мак за компанией. Это знает только Apple."
note "Нужны Wi-Fi и пароль от этого мака. Скрипт пароль не видит."
x="н"; if { : </dev/tty; } 2>/dev/null; then
  perl -MPOSIX -e 'tcflush(0,TCIFLUSH)' </dev/tty 2>/dev/null
  printf '%s' "  ${D}├─${N} ${B}Нажмите Enter, чтобы проверить.${N} Пропустить: н и Enter. "; if read -t 300 y </dev/tty 2>/dev/null; then x="$y"; else echo; fi
fi
case "$x" in н*|Н*|n*|N*) r 3 "Запись за компанией" "вы пропустили вопрос, ответа пока нет";;
*)
  sudo -n true 2>/dev/null && k=1 || k=0
  EN=$(sudo -p "  Пароль от мака (символы не видны), потом Enter: " profiles show -type enrollment 2>&1 </dev/null); [ $k = 0 ] && sudo -k 2>/dev/null
  case "$EN" in
    *"not DEP enabled"*) DEP=0; r 0 "Запись за компанией" "не записан, Apple подтвердила";;
    *OrganizationName*|*ConfigurationURL*) DEP=2; ON=$(echo "$EN" | sed -n 's/.*OrganizationName = "\{0,1\}\([^";]*\).*/\1/p' | head -1); case "$ON" in *\\U*) ON="";; esac
      r 2 "Запись за компанией" "мак записан за организацией${ON:+ $ON}, она может его заблокировать, не покупать";;
    *"too soon"*|*"ry again later"*) r 3 "Запись за компанией" "Apple не ответила: проверьте Wi-Fi и повторите через несколько минут";;
    *) r 3 "Запись за компанией" "не удалось узнать: проверьте пароль и Wi-Fi, нужен администратор мака";;
  esac;;
esac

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
if [ $BAD = 1 ]; then VC=$RE; VT="❌ НЕ БРАТЬ"; VS="Есть серьёзная проблема. Лучше поискать другой мак."
elif [ $UNK = 1 ]; then VC=$CN; VT="➖ ПРОВЕРЕНО НЕ ВСЁ, ПОВТОРИТЕ"; VS="Часть данных не прочиталась, решать пока рано."
elif [ $WRN = 1 ]; then VC=$YE; VT="⚠️  МОЖНО, НО УТОЧНИТЕ И ТОРГУЙТЕСЬ"; VS="Серьёзных проблем нет, но есть замечания. Спросите о них продавца и просите скидку."
else VC=$GR; VS="Тесты не нашли проблем."
   if [ $MAN = 1 ]; then VT="✅ ТЕСТЫ ПРОЙДЕНЫ, остался осмотр руками"; elif [ $USED = 1 ]; then VT="✅ ЖЕЛЕЗО ИСПРАВНО, обычный износ для б/у"; else VT="✅ ЖЕЛЕЗО ИСПРАВНО, ПОЧТИ КАК НОВЫЙ"; fi; fi
echo; echo "  $VC$(rep ━ 76)$N"
echo "  ${B}$VT${N}"; printf '  '; tw 74 "  " "$VS"; echo
echo "  $DT"; echo "  ✅ $n0   ⚠️  $n1   ❌ $n2   👉 $n3   ➖ $n4"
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
  if [ $DEP = 1 ]; then st "Узнайте у Apple, не записан ли мак за компанией. Вставьте в Терминал:"; echo "        ${B}sudo profiles show -type enrollment${N}"
  printf '        '; tw 68 "        " "Он попросит пароль от этого мака, при вводе символы не видны."
  echo "        ✅ Client is not DEP enabled: не записан, всё хорошо"
  echo "        ❌ Название организации: не берите, мак могут заблокировать"; fi
  echo; echo "  ${GR}Всё сошлось и цена устраивает? Тогда можно платить.${N}"; fi
echo
echo "  ${D}📊 Баллы: ядро ${C1:-?}, процессор ${CM:-?}, графика ${G1:-?}${N}"; echo
}
main </dev/null
