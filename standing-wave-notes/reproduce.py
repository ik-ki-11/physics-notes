"""Reproduce the unit sphere examples. Python 3.9+.

python3 reproduce.py                 # checks, standard library only
python3 reproduce.py --figures       # also draw PNGs with Pillow + a CJK font
python3 reproduce.py --figures --font /path/to/a/Chinese-font.ttf

Angles in the formulas are in radians. The plot labels use degrees.
"""
import argparse
import math
from pathlib import Path
from random import Random


def quadrupole(n):
    """Nine flattened entries preserve the Frobenius norm, including both off-diagonals."""
    return tuple((x*y - (i == j)/3)/math.sqrt(2)
                 for i, x in enumerate(n) for j, y in enumerate(n))


def readout(n, eta):
    return (tuple(math.sqrt(eta)*x for x in n)
            + tuple(math.sqrt(1-eta)*x for x in quadrupole(n)))


def distance(theta, eta):
    return math.hypot(2*math.sqrt(eta)*math.sin(theta/2),
                      math.sqrt(1-eta)*math.sin(theta))


def verify():
    rng = Random(20261224)

    def unit():
        v = [rng.gauss(0, 1) for _ in range(3)]
        return tuple(x/math.hypot(*v) for x in v)

    def close(a, b):
        if not math.isclose(a, b, rel_tol=1e-11, abs_tol=1e-11):
            raise ArithmeticError((a, b))

    north, south, equator = (0, 0, 1), (0, 0, -1), (1, 0, 0)
    biggest = 0.0
    for _ in range(1000):
        u, v, eta = unit(), unit(), rng.random()
        c = sum(x*y for x, y in zip(u, v))
        theta = math.acos(max(-1, min(1, c)))
        actual = math.dist(readout(u, eta), readout(v, eta))
        theory = distance(theta, eta)
        close(actual, theory)
        biggest = max(biggest, abs(actual-theory))

    for eta in [0, 0.01, 1/3, 0.5, 1]:
        a, b, c = [readout(n, eta) for n in (north, south, equator)]
        close(math.dist(a, b), 2*math.sqrt(eta))
        half_perimeter = (math.dist(a, b)+math.dist(b, c)+math.dist(c, a))/2
        close(half_perimeter, math.sqrt(eta)+math.sqrt(1+eta))
        print(f"eta={eta:.6f}   D(90)={math.dist(a,c):.6f}"
              f"   D(180)={math.dist(a,b):.6f}   H(ABC)={half_perimeter:.6f}")

    close(distance(math.pi, 1/3), distance(math.pi/2, 1/3))
    for third in (south, (0, 1, 0)):
        a, b, c = [readout(n, 1/3) for n in (north, equator, third)]
        edges = (math.dist(a, b), math.dist(b, c), math.dist(c, a))
        for d in edges:
            close(d, 2/math.sqrt(3))
        close(sum(edges)/2, math.sqrt(3))

    # For eta < 1/2, the maximum is attained strictly before the south pole.
    for eta in (0, 0.01, 1/3, 0.49):
        peak = math.acos(-eta/(1-eta))
        if not distance(peak, eta) > distance(math.pi, eta):
            raise ArithmeticError("Missing maximum before the south pole")
    for eta in (0.5, 0.7, 1):
        samples = [distance(k*math.pi/180, eta) for k in range(181)]
        if any(a >= b for a, b in zip(samples, samples[1:])):
            raise ArithmeticError("Distance should be strictly increasing")

    for t in [0.05, 0.1, 0.16]:
        # A pair of closed error balls touch at equality. Their midpoint is a witness.
        a, b = readout(north, t*t), readout(south, t*t)
        mid = [(x+y)/2 for x, y in zip(a, b)]
        close(math.dist(a, mid), t)
        close(math.dist(b, mid), t)
    print(f"1000 random pairs verified; largest absolute discrepancy {biggest:.2e}")


def figures(font_path):
    from PIL import Image, ImageDraw, ImageFont
    from functools import lru_cache

    candidates = [
        '/System/Library/Fonts/STHeiti Medium.ttc',
        '/System/Library/Fonts/Hiragino Sans GB.ttc',
        '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
        '/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc',
        'C:/Windows/Fonts/msyh.ttc',
    ]
    if not font_path:
        font_path = next((p for p in candidates if Path(p).is_file()), None)
    if not font_path:
        raise SystemExit("Choose a Chinese font file with --font.")
    dest = Path(__file__).resolve().parent/'figures'
    dest.mkdir(exist_ok=True)
    ink, muted, line = '#172D43', '#445C70', '#D9E3E6'
    blue, rust, green = '#1D5AA6', '#B94D23', '#00766E'
    paper = '#FCFBF6'
    s = 3

    @lru_cache(None)
    def font(size):
        return ImageFont.truetype(str(font_path), size*s)

    def label(x, y, text, size=19, color=ink, anchor='mm'):
        draw.text((round(s*x), round(s*y)), text, font=font(size), fill=color, anchor=anchor)

    def stroke(points, color=ink, width=1):
        draw.line([(round(x*s), round(y*s)) for x, y in points],
                  fill=color, width=max(1, round(width*s)), joint='curve')

    def disc(x, y, r, fill, edge=None, width=1):
        draw.ellipse(tuple(round(s*p) for p in (x-r, y-r, x+r, y+r)),
                     fill=fill, outline=edge, width=round(width*s))

    def grid(left, top, right, bottom, xticks, yticks, xlabels, ylabels):
        for i, tick in enumerate(yticks):
            y = bottom-i*(bottom-top)/(len(yticks)-1)
            stroke([(left, y), (right, y)], line)
            label(left-14, y, tick, 16, muted, 'rm')
        for j, tick in enumerate(xticks):
            x = left+j*(right-left)/(len(xticks)-1)
            stroke([(x, top), (x, bottom)], line)
            label(x, bottom+22, tick, 16, muted)
        stroke([(left, top), (left, bottom), (right, bottom)], muted, 1.2)
        label(left, top-28, ylabels, 18, ink, 'lm')
        label((left+right)/2, bottom+56, xlabels, 18, ink)

    def new(height, title, sub):
        nonlocal im, draw
        im = Image.new('RGB', (1120*s, height*s), paper)
        draw = ImageDraw.Draw(im)
        label(35, 38, title, 29, ink, 'lm')
        label(36, 81, sub, 18, muted, 'lm')
        stroke([(36, 110), (1084, 110)], line)

    def save(name):
        im.resize((2240, im.height*2//s), Image.Resampling.LANCZOS).save(dest/name)

    def sphere(cx, cy, r, mode):
        # Orthographic view along y. Show z or (3z^2-1)/2, normalized to +1 at the north pole.
        rr, px = r*s, im.load()
        for row in range(-rr, rr+1):
            z = -row/rr
            f = z if mode == 1 else (3*z*z-1)/2
            color = (35, 105, 174) if f >= 0 else (215, 90, 36)
            for col in range(-rr, rr+1):
                x = col/rr
                if x*x+z*z > 1:
                    continue
                y = math.sqrt(max(0, 1-x*x-z*z))
                light = 0.79+0.17*y+0.04*(z-x)
                px[cx*s+col, cy*s+row] = tuple(
                    round((248+(c-248)*abs(f)**0.65)*light) for c in color)
        for v in (0, ) if mode == 1 else (-1/math.sqrt(3), 1/math.sqrt(3)):
            half = r*math.sqrt(1-v*v)
            left = cx-half
            while left < cx+half:
                stroke([(left, cy-r*v), (min(left+5, cx+half), cy-r*v)], muted, 1)
                left += 9
        disc(cx, cy, r, None, '#708A9C', 0.85)
        for sign in [-1, 1]:
            disc(cx, cy+sign*r, 5, ink, paper, 1.5)
        label(cx, cy-r-22, '北极  +1', 16, blue)
        label(cx, cy+r+23, '南极  −1' if mode == 1 else '南极  +1', 16, rust if mode == 1 else blue)

    im = draw = None
    new(535, '南北极相距半个大圆，驻波能分清它们吗？',
        '左图各取一支驻波显示正负振幅，虚线处振幅为零。右图用同一阶的整组读数计算距离。')
    for i, x in enumerate([131, 337], 1):
        label(x, 156, '一阶' if i == 1 else '二阶', 22)
        sphere(x, 301, 86, i)
        label(x, 461, '两极异号' if i == 1 else '两极同号', 19, muted)
    grid(537, 181, 1060, 432, [f'{i}°' for i in range(0, 181, 30)],
         ['0', '0.5', '1', '1.5', '2'], '球心夹角', '整组读数的距离')
    for eta, color, name, loc in [(1, blue, '一阶', 866), (0, rust, '二阶', 980)]:
        stroke([(loc, 153), (loc+32, 153)], color, 3.5)
        label(loc+42, 153, name, 17, color, 'lm')
        path = [(537+523*i/360, 432-125.5*distance(math.radians(i/2), eta))
                for i in range(361)]
        stroke(path, color, 3.6)
        for i in [180, 360]:
            disc(*path[i], 5.8, color, paper, 1.4)
    save('poles.png')

    eps = 0.1
    new(530, '读数带有误差，什么时候仍能分清两极？',
        '每次读数与真值的距离至多为 0.1。左图画出经过两个中心的截面，右图放大临界点附近的范围。')
    for t, y, caption in [(0.05, 210, '重叠'), (0.1, 322, '相切'), (0.16, 434, '分离')]:
        label(38, y-12, caption, 19, ink, 'lm')
        label(38, y+16, f't = {t:.2f}', 16, muted, 'lm')
        stroke([(141, y), (420, y)], line, 1)
        for dx, color in [(-t, blue), (t, rust)]:
            x = 279+475*dx
            disc(x, y, 475*eps, None, color, 2.5)
            disc(x, y, 4.5, color)
    label(227, 142, '两种可能读数的范围', 18)
    grid(537, 181, 1060, 431, ['0', '0.05', '0.10', '0.15', '0.20', '0.25'],
         ['0', '0.1', '0.2', '0.3', '0.4', '0.5'], '一阶振幅权重 t', '两极理想读数的间距')
    xpos, ypos = 537+523*eps/0.25, 431-2*eps*500
    for start in range(537, 1060, 12):
        stroke([(start, ypos), (start+6, ypos)], muted, 1.6)
    for y in range(round(ypos), 431, 9):
        stroke([(xpos, y), (xpos, y+5)], muted, 1.2)
    stroke([(537, 431), (xpos, ypos)], rust, 3.5)
    stroke([(xpos, ypos), (1060, 181)], green, 3.5)
    disc(xpos, ypos, 6, paper, ink, 2.5)
    label(xpos-13, ypos-22, '临界点', 18, ink, 'rm')
    label(1005, 269, '间距 = 2t', 18, green)
    label(1045, ypos+23, '误差直径 0.2', 17, muted, 'rm')
    save('noise.png')

    new(521, '球面上的三点摆法不同，为什么算出的 H 一样？',
        '一阶的平方权重取 1/3。保留 A、B 两点，把 C 从南极移到赤道上。下方角度均为两点间的球心角。')
    north, south, west, east = (0, 0, 1), (0, 0, -1), (1, 0, 0), (0, 1, 0)
    cy, radius = 312, 106
    tilt = math.radians(18)
    for cx, third, header in [(161, south, '甲 · 有一对对径点'), (490, east, '乙 · 没有对径点')]:
        def project(v):
            # Orthographic view looking down from 18 degrees above the equator.
            x, y, z = v
            h, depth = (y-x)/math.sqrt(2), (x+y)/math.sqrt(2)
            return cx + radius*h, cy + radius*(depth*math.sin(tilt)-z*math.cos(tilt))

        def arc(u, v, color):
            # Every colored arc is a quarter great circle.
            path = []
            for i in range(81):
                a = i*math.pi/160
                path.append(project([p*math.cos(a)+q*math.sin(a) for p, q in zip(u, v)]))
            stroke(path, color, 3.5)

        label(cx, 154, header, 21)
        disc(cx, cy, radius, '#EBF2F3', '#8AA4AD', 1.3)
        for lat in (-45, 0, 45):
            a = math.radians(lat)
            path = [project((math.cos(a)*math.cos(t), math.cos(a)*math.sin(t), math.sin(a)))
                    for t in [i*math.pi/100 for i in range(201)]]
            stroke(path, '#B5C8CF', 1)
        arc(north, west, blue)
        arc(west, third, blue)
        arc(north, east, rust)
        if third == south:
            # The full red meridian runs from north to south via the other equator point.
            arc(east, south, rust)
        for k, v, color, dx, dy in [('A', north, ink, 0, -22),
                                      ('B', west, ink, -18, 7),
                                      ('C', third, rust, 0 if third == south else 18,
                                       22 if third == south else 7)]:
            x, y = project(v)
            disc(x, y, 6.5, color, paper, 1.6)
            label(x+dx, y+dy, k, 18, color)
        angles = '90°   90°   180°' if third == south else '90°   90°   90°'
        label(cx, 474, angles, 21, muted)

    stroke([(674, cy), (755, cy)], green, 2.7)
    stroke([(744, cy-8), (756, cy), (744, cy+8)], green, 2.7)
    label(714, cy-28, '算距离', 17, green)
    label(921, 154, '甲、乙的读数三角形', 21)
    height = 111*math.sqrt(3)
    corners = [(921, 211), (810, 211+height), (1032, 211+height)]
    stroke(corners + [corners[0]], green, 3.5)
    for k, (x, y), dy in zip('ABC', corners, [-22, 22, 22]):
        disc(x, y, 6.5, green, paper, 1.6)
        label(x, y+dy, k, 18, ink)
    label(921, 336, 'H = √3', 25, green)
    label(921, 474, '三条边都长 2/√3', 21, muted)
    save('triangles.png')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--figures', action='store_true', help='draw figures (Pillow >= 9.1)')
    parser.add_argument('--font', help='path to a CJK font')
    args = parser.parse_args()
    verify()
    if args.figures:
        figures(args.font)
