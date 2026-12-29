# Regenerates resources/fonts. Setup: pip install fonttools brotli pillow; npm install @fontsource/jost @fontsource/barlow-condensed
# Run from the folder holding node_modules: python3 tools/make_fonts.py resources/fonts/
# Turns open-licensed TTF glyphs into Garmin bitmap fonts (.fnt + 8-bit png).
# Digits and capitals sit exactly mid-line, so vertical centering is exact.
import io, sys
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont

SRC = 'node_modules/@fontsource/'
OUT = sys.argv[1]
DIGITS = '0123456789'
UPPER = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
LOWER = 'abcdefghijklmnopqrstuvwxyz'
FONTS = [
    ('Time', 'jost', 500, 92, DIGITS + ':'),
    ('TimeThin', 'jost', 300, 92, DIGITS + ':'),
    ('F30', 'barlow-condensed', 600, 30, DIGITS + ',.%-\u00b0 '),
    ('F28', 'barlow-condensed', 600, 28, DIGITS + LOWER + ' \u00b7-'),
    ('F24', 'barlow-condensed', 600, 24, DIGITS + UPPER + LOWER + ' ,/-'),
    ('F20', 'barlow-condensed', 600, 20, DIGITS + UPPER + ' %-'),
]
xml = '<fonts>\n'
for fid, fam, weight, px, chars in FONTS:
    t = TTFont(f'{SRC}{fam}/files/{fam}-latin-{weight}-normal.woff2')
    t.flavor = None
    buf = io.BytesIO()
    t.save(buf)
    buf.seek(0)
    f = ImageFont.truetype(buf, px)
    cap = -f.getbbox('0', anchor='ls')[1]
    big = fid.startswith('Time')
    line = cap + 8 if big else round(cap * 1.9)
    base = round((line + cap) / 2)
    glyphs = []
    x = y = 1
    W = 512 if big else 256
    row = 0
    for c in chars:
        l, top, r, bot = f.getbbox(c, anchor='ls')
        w, h = max(r - l, 1), max(bot - top, 1)
        if x + w + 2 > W:
            x = 1
            y += row + 2
            row = 0
        glyphs.append([c, x, y, w, h, l, base + top, round(f.getlength(c)), top])
        x += w + 2
        row = max(row, h)
    H = y + row + 1
    im = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(im)
    for c, gx, gy, w, h, l, yo, adv, top in glyphs:
        d.text((gx - l, gy - top), c, font=f, fill=255, anchor='ls')
    # Equal-width digits keep numbers from shifting as they change
    dw = max(g[7] for g in glyphs if g[0].isdigit())
    name = fid.lower()
    im.save(f'{OUT}{name}.png')
    with open(f'{OUT}{name}.fnt', 'w') as o:
        o.write(f'info face="{fid}" size={px} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0\n')
        o.write(f'common lineHeight={line} base={base} scaleW={W} scaleH={H} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0\n')
        o.write(f'page id=0 file="{name}.png"\nchars count={len(glyphs)}\n')
        for c, gx, gy, w, h, l, yo, adv, top in sorted(glyphs, key=lambda g: ord(g[0])):
            if c.isdigit():
                l += (dw - adv) // 2
                adv = dw
            if c == ':' and big:
                yo = base - cap + (cap - h) // 2  # center the colon on the digits
            o.write(f'char id={ord(c)} x={gx} y={gy} width={w} height={h} xoffset={l} yoffset={yo} xadvance={adv} page=0 chnl=15\n')
    xml += f'    <font id="{fid}" filename="{name}.fnt" antialias="true"/>\n'
    print(fid, 'cap', cap, 'line', line, 'digit', dw, im.size)
open(OUT + 'fonts.xml', 'w').write(xml + '</fonts>\n')
