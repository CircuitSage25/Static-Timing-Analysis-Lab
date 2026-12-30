set -euo pipefail
gtkwave -r waves/view.rc build/trace.vcd waves/view.gtkw >build/view.log 2>&1 &
pid=$!
trap 'kill -KILL "$pid" 2>/dev/null || true' EXIT
for attempt in {1..20}; do
    sleep 1
    window=$(xdotool search --onlyvisible --name 'trace[.]vcd' | tail -n1 || true)
    if [[ -n "$window" ]]; then
        eval "$(xdotool getwindowgeometry --shell "$window")"
        if (( WIDTH > 1000 && HEIGHT > 200 )); then break; fi
    fi
done
cat build/view.log
test "${WIDTH:-0}" -gt 1000
test "${HEIGHT:-0}" -gt 200
sleep 2
/usr/bin/python3 - "$X" "$Y" "$WIDTH" "$HEIGHT" <<'PY'
from PIL import ImageGrab
import sys
x,y,w,h=map(int,sys.argv[1:])
ImageGrab.grab(bbox=(x,y,x+w,y+h), xdisplay="").save('build/report/gtkwave.png')
PY
identify build/report/gtkwave.png
test "$(stat -c %s build/report/gtkwave.png)" -gt 8000
