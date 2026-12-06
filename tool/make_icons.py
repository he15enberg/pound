"""Renders Pound icon assets from the logo kit geometry (pound-logo-kit.html, 100x100 box):
outer ring r40 stroke 2 @28%, inner ring r31 stroke 2.6 @55%, plate r20, dot r6 (accent).
Usage: python tool/make_icons.py assets/branding   then   dart run flutter_launcher_icons"""
import sys
from PIL import Image, ImageDraw

OUT = sys.argv[1]
SS = 4  # supersampling

def hexrgb(h): h = h.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def mark(size, scale, fg, ac, bg=None, hole_dot=False):
    S = size * SS
    img = Image.new('RGBA', (S, S), (*hexrgb(bg), 255) if bg else (0, 0, 0, 0))
    u = S / 100 * scale           # px per kit unit
    c = S / 2
    def layer(draw_fn):
        l = Image.new('RGBA', (S, S), (0, 0, 0, 0)); draw_fn(ImageDraw.Draw(l)); return l
    def ring(r, w, alpha):
        ro = (r + w / 2) * u
        return layer(lambda d: d.ellipse([c - ro, c - ro, c + ro, c + ro], outline=(*hexrgb(fg), round(255 * alpha)), width=max(1, round(w * u))))
    def disc(r, col):
        rr = r * u
        return layer(lambda d: d.ellipse([c - rr, c - rr, c + rr, c + rr], fill=(*hexrgb(col), 255)))
    for l in (ring(40, 2, .28), ring(31, 2.6, .55), disc(20, fg)):
        img = Image.alpha_composite(img, l)
    if hole_dot:
        rr = 6 * u
        ImageDraw.Draw(img).ellipse([c - rr, c - rr, c + rr, c + rr], fill=(0, 0, 0, 0))
    else:
        img = Image.alpha_composite(img, disc(6, ac))
    return img.resize((size, size), Image.LANCZOS)

DARK = dict(fg='#EDEDED', ac='#3DD68C')
LIGHT = dict(fg='#0A0A0A', ac='#16A34A')

mark(1024, .78, bg='#0A0A0A', **DARK).convert('RGB').save(f'{OUT}/icon.png')                 # launcher / iOS
# flutter_launcher_icons insets the foreground by 16% per side; 0.6 / 0.68 keeps the kit's 60% size
FG = 0.6 / 0.68
mark(1024, FG, **DARK).save(f'{OUT}/icon_foreground.png')                                   # adaptive fg
mark(1024, FG, fg='#000000', ac='#000000', hole_dot=True).save(f'{OUT}/icon_monochrome.png') # Android 13 themed
mark(512, 1.0, **DARK).save(f'{OUT}/mark_dark.png')                                          # docs / store
mark(512, 1.0, **LIGHT).save(f'{OUT}/mark_light.png')
Image.new('RGBA', (288, 288), (0, 0, 0, 0)).save(f'{OUT}/splash_blank.png')                 # blank native splash
print('ok')
