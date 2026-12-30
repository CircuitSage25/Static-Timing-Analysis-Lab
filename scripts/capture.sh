set -euo pipefail
gtkwave -r waves/view.rc build/trace.vcd waves/view.gtkw >build/view.log 2>&1 &
pid=$!
trap 'kill -KILL "$pid" 2>/dev/null || true' EXIT
sleep 4
cat build/view.log
window=$(xdotool search --onlyvisible --name 'GTKWave' | head -n1)
test -n "$window"
xdotool getwindowgeometry "$window"
timeout 10s /usr/bin/import -window "$window" -strip -depth 8 build/report/gtkwave.png
identify build/report/gtkwave.png
test "$(stat -c %s build/report/gtkwave.png)" -gt 8000
