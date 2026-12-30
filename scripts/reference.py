"""Render the checked 100 ns excerpt from the bench's 1 ps Icarus VCD."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

signals, start, marker, title, note = [["clk","reset","valid","sample","total","expected"],0,46,"Registered accumulator   /   functional check","A valid input updates the sum after the rising edge. FFFF + 1 wraps to 0000. STA checks the feedback path separately."]
events = {name: [] for name in signals}
stack, ids, widths = [], {}, {}
time = 0
with open('build/trace.vcd') as f:
    for line in f:
        t = line.split()
        if not t:
            continue
        if t[0] == '$scope':
            stack.append(t[2])
        elif t[0] == '$upscope':
            stack.pop()
        elif t[0] == '$var' and stack == ['tb'] and t[4] in events:
            ids.setdefault(t[3], []).append(t[4])
            widths[t[4]] = int(t[2])
        elif line.startswith('#'):
            time = int(line[1:]) / 1000
            if time > start + 100:
                break
        elif line[0] in '01xzb':
            key = t[-1] if line[0] == 'b' else t[0][1:]
            for name in ids.get(key, []):
                value = t[0][1:] if line[0] == 'b' else t[0][0]
                events[name].append((time, value))
assert all(events.values()) and time >= start + 100

h = 192 + 52*len(signals)
im = Image.new("RGB", (1470, h), "#0b1526")
d = ImageDraw.Draw(im)
def label(x, y, value, size=19, color="#e0efff", anchor="lm"):
    font = ImageFont.truetype("DejaVuSansMono.ttf", size)
    d.text((x, y), value, font=font, fill=color, anchor=anchor)

def X(t):
    return 245 + 11.7*(t-start)

label(32, 35, title, 27)
label(32, 75, note, 18, "#93c5fd")
for t in range(start, start+101, 10):
    d.line((X(t), 124, X(t), h-40), "#273951", 2)
    label(X(t), 111, str(t), 16, "#a8bbd6", "mm")
label(32, 111, "Time (ns)", 16, "#a8bbd6")
for row, name in enumerate(signals):
    y = 153 + 52*row
    label(32, y, name)
    data = events[name] + [(start+100, "")]
    for (a, v), (b, _) in zip(data, data[1:]):
        x, z = X(max(a,start)), X(min(b,start+100))
        if x >= z:
            continue
        color = "#47e6bc" if set(v) <= set("01") else "#fb8294"
        if widths[name] == 1:
            y1 = y + {"1":-13, "0":13}.get(v,0)
            d.line((x,y1,z,y1), color, 3)
            if b < start+100:
                d.line((z,y-13,z,y+13), color, 2)
        else:
            value = format(int(v,2),"X") if set(v) <= set("01") else "X"
            for delta in (-16,16):
                d.line([(x,y),(x+5,y+delta),(z-5,y+delta),(z,y)], color, 2)
            if z-x > len(value)*10+9:
                label((x+z)/2,y,value,16,anchor="mm")
d.line((X(marker),124,X(marker),h-40),"#ffc45c",2)
label(32,h-21,"Checked simulation   /   Hex buses   /   Marker %d ns" % marker,16,"#ffc45c")
im.save("build/report/simulation.png")
