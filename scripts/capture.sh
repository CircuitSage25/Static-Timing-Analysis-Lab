set -euo pipefail
gtkwave -r waves/view.rc build/trace.vcd waves/view.gtkw >build/view.log 2>&1 &
pid=$!
trap 'kill -KILL "$pid" 2>/dev/null || true' EXIT
sleep 4
cat build/view.log
window=$(xdotool search --onlyvisible --name 'GTKWave' | head -n1)
test -n "$window"
xdotool getwindowgeometry "$window"
eval "$(xdotool getwindowgeometry --shell "$window")"
test "$WIDTH" -gt 1000
test "$HEIGHT" -gt 200
/usr/bin/python3 - "$X" "$Y" "$WIDTH" "$HEIGHT" <<'PY'
from PIL import ImageGrab
import sys
x,y,w,h=map(int,sys.argv[1:])
ImageGrab.grab(bbox=(x,y,x+w,y+h), xdisplay="").save('build/report/gtkwave.png')
PY
identify build/report/gtkwave.png
test "$(stat -c %s build/report/gtkwave.png)" -gt 8000
