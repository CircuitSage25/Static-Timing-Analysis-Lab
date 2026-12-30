set -euo pipefail
gtkwave -r waves/view.rc build/trace.vcd waves/view.gtkw >build/view.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
window=$(timeout 25 xdotool search --sync --onlyvisible --name 'GTKWave' | head -n1)
sleep 2
import -window "$window" -strip -depth 8 build/report/gtkwave.png
identify build/report/gtkwave.png
test "$(stat -c %s build/report/gtkwave.png)" -gt 8000
