# Генератор спрайтов: сетка 16x16 (король 24x24), общая палитра, тёмный контур 1 px. Запуск: python3 tools/make_art.py
import os, random, math
from PIL import Image
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art') + os.sep
os.makedirs(A, exist_ok=True)
def H(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5)) + (255,)
K = H('#120d18')
def new(n=16): return Image.new('RGBA', (n, n), (0, 0, 0, 0))
def R(im, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1): im.putpixel((x, y), H(c))
def ol(im):
    n = im.size[0]; s = im.copy()
    for y in range(n):
        for x in range(n):
            if s.getpixel((x, y))[3] == 0 and any(0 <= x+a < n and 0 <= y+b < n and s.getpixel((x+a, y+b))[3] > 0 for a, b in ((1,0),(-1,0),(0,1),(0,-1))): im.putpixel((x, y), K)
    return im
def save(im, name, o=True): (ol(im) if o else im).save(A + name + '.png')
def knight(f):
    im = new(); R(im,3,6,12,13,'#b02a30'); R(im,5,7,10,12,'#8d93a0'); R(im,5,10,10,10,'#4a4a55'); R(im,4,8,4,11,'#8d93a0'); R(im,11,8,11,11,'#8d93a0')
    R(im,5,2,10,7,'#a9afbc'); R(im,5,2,6,3,'#d5dae4'); R(im,6,4,9,5,'#1b1722'); R(im,7,1,8,1,'#b02a30'); R(im,5,13,6,14-f,'#5b606c'); R(im,9,13,10,13+f,'#5b606c'); return im
def skel(f):
    im = new(); R(im,5,2,10,7,'#e9dcb5'); R(im,6,4,6,5,'#1b1722'); R(im,9,4,9,5,'#1b1722'); R(im,7,6,8,6,'#cdbd8c'); R(im,4,8,11,9,'#b02a30'); R(im,10,10,11,11,'#b02a30')
    R(im,6,10,9,12,'#cdbd8c'); R(im,6,11,9,11,'#8a7c58'); R(im,4,10,5,12,'#e9dcb5'); R(im,6,13,6,14-f,'#e9dcb5'); R(im,9,13,9,13+f,'#e9dcb5'); return im
def mage(f):
    im = new(); R(im,4,6,11,14,'#3b2266'); R(im,3,12+f,12,14,'#2f1a52'); R(im,5,2,10,7,'#4a2a7a'); R(im,6,1,9,1,'#4a2a7a'); R(im,6,4,9,6,'#0f0a18')
    R(im,6,5,6,5,'#d27cff'); R(im,9,5,9,5,'#d27cff'); R(im,12,8,13,9,'#d27cff'); R(im,11,8,11,9,'#4a2a7a'); return im
def king(f):
    im = new(24); R(im,3,8,20,21,'#6b4a12'); R(im,7,10,16,19,'#c8962c'); R(im,7,14,16,14,'#8a5f16'); R(im,3,9,7,12,'#e0a82e'); R(im,16,9,20,12,'#e0a82e')
    R(im,8,4,15,10,'#e9dcb5'); R(im,9,7,10,8,'#1b1722'); R(im,13,7,14,8,'#1b1722'); R(im,8,2,15,3,'#e0a82e'); R(im,8,1,8,1,'#e0a82e'); R(im,11,1,12,1,'#e0a82e')
    R(im,15,1,15,1,'#e0a82e'); R(im,11,2,12,2,'#c070ff'); R(im,8,20,10,22-f,'#8a5f16'); R(im,13,20,15,21+f,'#8a5f16'); return im
def wall():
    im = new(); R(im,0,0,15,15,'#2a2433')
    for y in (0,5,10,15): R(im,0,y,15,y,'#1b1622')
    for y, xs in ((1,(3,11)),(6,(7,15)),(11,(3,11))):
        for x in xs: R(im,x,y,x,y+3,'#1b1622')
    R(im,0,1,15,1,'#3d3548'); return im
def floor_(v):
    random.seed(v + 5); im = new(); R(im,0,0,15,15,'#2b2236'); R(im,0,15,15,15,'#231b2d'); R(im,15,0,15,15,'#231b2d')
    for _ in range(14): im.putpixel((random.randrange(14), random.randrange(14)), H(random.choice(['#35293f', '#241c2e'])))
    if v: R(im,4,5,9,5,'#1d1626'); R(im,9,6,10,9,'#1d1626')
    return im
def door():
    im = new(); R(im,0,0,15,15,'#7a4b2c')
    for x in (3,7,11): R(im,x,0,x,15,'#4f2f1c')
    R(im,0,3,15,4,'#3a3a46'); R(im,0,11,15,12,'#3a3a46'); R(im,11,7,12,8,'#e0a82e'); return im
def crate():
    im = new(); R(im,1,1,14,14,'#7a4b2c'); R(im,1,1,14,2,'#a8693a')
    for i in range(2, 14): im.putpixel((i, i), H('#4f2f1c')); im.putpixel((15 - i, i), H('#4f2f1c'))
    for a, b, c, d in ((1,1,1,14),(14,1,14,14),(1,14,14,14)): R(im,a,b,c,d,'#4f2f1c')
    return im
def chest():
    im = new(); R(im,2,5,13,13,'#3a2d4a'); R(im,2,4,13,7,'#4a3a5e')
    for a, b, c, d in ((2,4,2,13),(13,4,13,13),(2,13,13,13),(2,8,13,8),(2,4,13,4)): R(im,a,b,c,d,'#e0a82e')
    R(im,7,8,8,10,'#f6d365'); return im
def potion(c, hl):
    im = new(); R(im,7,1,8,2,'#a8693a'); R(im,7,3,8,4,'#b9bfcc'); R(im,6,5,9,5,c); R(im,5,6,10,12,c); R(im,6,13,9,13,c); R(im,6,7,6,8,hl); return im
def coin():
    im = new(); R(im,5,3,10,12,'#e0a82e'); R(im,6,2,9,13,'#e0a82e'); R(im,6,4,9,11,'#f6d365'); R(im,8,4,9,11,'#e0a82e'); return im
def bolt():
    im = new(); R(im,2,7,10,8,'#a9afbc'); R(im,11,6,13,9,'#f4ead2'); R(im,2,6,3,9,'#b02a30'); return im
def orb():
    im = new()
    for y in range(16):
        for x in range(16):
            r = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** .5
            if r < 4.2: im.putpixel((x, y), H('#f0d0ff' if r < 2 else '#c070ff'))
    return im
def weapon():
    im = new(); R(im,2,7,10,8,'#7a4b2c'); R(im,9,3,10,12,'#a9afbc'); R(im,11,7,13,8,'#f4ead2'); R(im,3,7,5,7,'#a8693a'); return im
for f in (0, 1):
    save(knight(f), f'knight{f}'); save(skel(f), f'skel{f}'); save(mage(f), f'mage{f}'); save(king(f), f'king{f}')
save(wall(), 'wall', False); save(floor_(0), 'floor0', False); save(floor_(1), 'floor1', False); save(door(), 'door', False)
save(crate(), 'crate'); save(chest(), 'chest'); save(potion('#d83a3a', '#ff9a9a'), 'hp'); save(potion('#3a8dde', '#9ad0ff'), 'mp')
save(coin(), 'coin'); save(bolt(), 'bolt'); save(orb(), 'orb'); save(weapon(), 'crossbow')
def sword():
    im = new(); R(im,1,7,3,8,'#7a4b2c'); R(im,4,5,5,10,'#e0a82e'); R(im,6,7,14,8,'#d5dae4'); R(im,6,7,13,7,'#f4ead2'); R(im,14,7,14,8,'#ffffff'); return im
def slash():
    im = new()
    for y in range(16):
        for x in range(16):
            dx, dy = x - 1.5, y - 7.5; r = (dx * dx + dy * dy) ** .5; a = math.atan2(dy, dx)
            if 6 <= r <= 8.5 and abs(a) < 1.0: im.putpixel((x, y), H('#f4ead2' if r < 7.5 else '#aab4bf'))
    return im
def spikes(up):
    im = new(); R(im,1,1,14,14,'#2a2433')
    for cx, cy in ((4,4),(11,4),(4,11),(11,11)):
        if up: R(im,cx-1,cy-2,cx,cy+1,'#b9bfcc'); R(im,cx-1,cy-2,cx-1,cy-1,'#f4ead2')
        else: R(im,cx-1,cy-1,cx,cy,'#120d18')
    return im
def portal():
    im = new()
    for y in range(16):
        for x in range(16):
            r = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** .5
            if r < 7.2: im.putpixel((x, y), H('#c070ff' if r > 5.5 else '#5a9bd6' if r > 3.8 else '#a0d8ff' if r > 2 else '#ffffff'))
    return im
def heart(c):
    im = new()
    for x0, x1, y0, y1 in ((2,6,3,4),(9,13,3,4),(1,14,5,8),(2,13,9,9),(3,12,10,10),(4,11,11,11),(5,10,12,12),(6,9,13,13)): R(im,x0,y0,x1,y1,c)
    return im
save(sword(), 'sword'); save(slash(), 'slash', False); save(spikes(0), 'spikes0', False); save(spikes(1), 'spikes1', False)
save(portal(), 'portal'); save(heart('#c2323a'), 'heart'); save(heart('#3a3346'), 'heart_e'); save(door().rotate(90), 'door_v', False)
def slashf(i):
    r0, r1, sp = ((6, 8, .55), (6, 9, 1.0), (7.5, 9, 1.15))[i]
    im = new()
    for y in range(16):
        for x in range(16):
            dx, dy = x - 1.5, y - 7.5; r = (dx * dx + dy * dy) ** .5; a = math.atan2(dy, dx)
            if r0 <= r <= r1 and abs(a) < sp: im.putpixel((x, y), H('#ffffff' if (i == 1 and r > 8) else '#f4ead2' if i < 2 else '#aab4bf'))
    return im
for i in range(3): save(slashf(i), f'slash{i}', False)
def wp(parts):
    im = new()
    for x0, y0, x1, y1, c in parts: R(im, x0, y0, x1, y1, c)
    return im
W = '#7a4b2c'; G = '#e0a82e'
save(wp([(1,7,3,8,W),(4,5,5,10,G),(6,7,14,8,'#b9c4d9'),(8,7,8,7,'#5a9bd6'),(10,8,10,8,'#5a9bd6'),(12,7,12,7,'#5a9bd6')]), 'gram')
save(wp([(1,7,3,8,W),(4,5,5,10,G),(6,7,14,8,'#e0602e'),(6,7,13,7,'#ff9a3a'),(14,7,14,8,'#ffd86b')]), 'laev')
save(wp([(1,7,10,8,W),(10,6,10,9,G),(11,6,12,9,'#b9bfcc'),(13,7,14,8,'#f4ead2')]), 'gung')
save(wp([(1,7,3,8,W),(4,5,5,10,'#c0a030'),(6,7,12,8,'#8fd05a'),(13,7,13,7,'#e8ffcf')]), 'fang')
save(wp([(1,7,8,8,W),(8,4,13,11,'#8d93a0'),(8,4,13,5,'#b9bfcc'),(10,7,11,8,'#5a9bd6')]), 'mjol')
save(wp([(9,3,10,12,W),(11,2,11,3,W),(11,12,11,13,W),(5,3,5,12,'#d5dae4'),(5,7,13,7,'#f4ead2'),(14,6,14,8,'#ffffff')]), 'ullr')
save(wp([(1,7,11,8,W),(13,5,13,10,'#f6d365'),(11,7,14,8,'#f6d365'),(13,7,13,8,'#ffffff')]), 'staff')
save(wp([(3,6,12,14,W),(5,2,10,7,'#8a5f3a'),(6,4,9,6,'#1b1722'),(6,5,6,5,'#f6d365'),(9,5,9,5,'#f6d365'),(11,10,13,13,'#c8962c')]), 'merchant')
# ---- 0.1.4: тайлы миров, враги и боссы миров, оружие миров ----
def tintf(name, dark, light, out):
    im = Image.open(A + name + '.png').convert('RGBA'); px = im.load(); d, l = H(dark)[:3], H(light)[:3]
    for y in range(16):
        for x in range(16):
            r, g, b, a = px[x, y]; k = min(1.0, max(0.0, (0.3 * r + 0.59 * g + 0.11 * b - 14) / 56.0))
            px[x, y] = tuple(int(d[i] + (l[i] - d[i]) * k) for i in range(3)) + (a,)
    im.save(A + out + '.png')
for w, (dk, lt) in enumerate([(None, None), ('#1a2b40', '#4f7396'), ('#2b1412', '#7a3a2c'), ('#15261a', '#4c6234')], 1):
    for n in ('wall', 'floor0', 'floor1'):
        if w == 1: Image.open(A + n + '.png').save(A + f't1_{n}.png')
        else: tintf(n, dk, lt, f't{w}_{n}')
def sp(parts, n=16):
    im = new(n)
    for x0, y0, x1, y1, c in parts: R(im, x0, y0, x1, y1, c)
    return im
def both(name, fn):
    for f in (0, 1): save(fn(f), f'{name}{f}')
both('wolf', lambda f: sp([(1,7,2,8,'#6f7683'),(3,7,12,11,'#8d93a0'),(11,5,14,9,'#aab4bf'),(12,4,13,4,'#8d93a0'),(13,6,13,6,'#c8575f'),(4,12,5,14-f,'#6f7683'),(10,12,11,13+f,'#6f7683')]))
both('draugr', lambda f: sp([(5,2,10,7,'#7a9bb0'),(6,4,6,5,'#9ad0ff'),(9,4,9,5,'#9ad0ff'),(4,8,11,12,'#3b4f66'),(1,8,4,13,'#7a4b2c'),(2,10,3,11,'#e0a82e'),(5,13,6,14-f,'#2a3a4a'),(9,13,10,13+f,'#2a3a4a')]))
both('imp', lambda f: sp([(2,6,4,9,'#8a2a20'),(11,6,13,9,'#8a2a20'),(5,6,10,12,'#c8503a'),(5,2,10,6,'#d8603f'),(5,1,5,1,'#f6d365'),(10,1,10,1,'#f6d365'),(6,4,6,4,'#ffe27a'),(9,4,9,4,'#ffe27a'),(5,13,6,14-f,'#8a2a20'),(9,13,10,13+f,'#8a2a20')]))
def bomber(f):
    im = new()
    for y in range(16):
        for x in range(16):
            if ((x - 7.5) ** 2 + (y - 8.5) ** 2) ** .5 < 5.2: im.putpixel((x, y), H('#2a2a33' if (x + y) % 7 else '#3a3a46'))
    R(im, 7, 2, 8, 4, '#7a4b2c'); R(im, 7, 1, 8, 1, '#ff9a3a' if f else '#ffd86b'); R(im, 6, 8, 6, 9, '#ff5a3a'); R(im, 9, 8, 9, 9, '#ff5a3a'); R(im, 5, 14, 6, 14, '#1b1722'); R(im, 9, 14, 10, 14, '#1b1722')
    return im
both('bomber', bomber)
both('root', lambda f: sp([(6,5,9,13,'#6b4a2a'),(3,2+f,12,6,'#5f9a4a'),(5,1,10,2,'#7ab85a'),(6,8,6,9,'#ffe27a'),(9,8,9,9,'#ffe27a'),(4,13,11,14,'#4f3520')]))
both('fenrir', lambda f: sp([(1,10,3,12,'#6f7683'),(3,9,18,17,'#6f7683'),(4,9,17,11,'#8d93a0'),(16,6,22,13,'#8d93a0'),(18,4,20,6,'#6f7683'),(21,8,21,8,'#ff4a3a'),(19,12,22,13,'#f4ead2'),(4,18,6,22-f,'#555b66'),(9,18,11,21+f,'#555b66'),(13,18,15,22-f,'#555b66'),(17,18,19,21+f,'#555b66')], 24))
both('surtr', lambda f: sp([(3,9,7,13,'#8a2a20'),(16,9,20,13,'#8a2a20'),(7,8,16,19,'#5a1a14'),(8,3,15,9,'#2a1210'),(9,6,10,7,'#ffd86b'),(13,6,14,7,'#ffd86b'),(8,1,9,2,'#ff9a3a'),(11,1,12,2,'#ffd86b'),(14,1,15,2,'#ff9a3a'),(8,20,10,22-f,'#3a1410'),(13,20,15,21+f,'#3a1410')], 24))
both('nidhogg', lambda f: sp([(2,4,8,10,'#14281c'),(4,9,19,18,'#1d3a2a'),(14,3,22,9,'#2f5a3c'),(15,1,16,3,'#e0a82e'),(20,1,21,3,'#e0a82e'),(19,5,19,6,'#ffcf3a'),(17,8,22,9,'#f4ead2'),(1,16,4,19,'#1d3a2a'),(6,19,8,22-f,'#14281c'),(14,19,16,21+f,'#14281c')], 24))
save(wp([(1,7,9,8,W),(9,3,9,6,'#c0a0e0'),(10,3,14,4,'#a47ccc'),(13,5,14,6,'#a47ccc')]), 'kosa')
save(wp([(1,7,9,8,W),(8,4,13,11,'#aac8e0'),(12,4,13,11,'#e8f4ff')]), 'skadi')
save(wp([(1,7,11,8,W),(12,5,14,10,'#9ad0ff'),(13,6,13,9,'#ffffff')]), 'ymir')
save(wp([(1,7,3,8,W),(4,5,5,10,G),(6,7,14,8,'#ff5a2e'),(6,7,13,7,'#ffd86b')]), 'surt')
save(wp([(9,3,10,12,'#5a1a14'),(11,2,11,3,'#5a1a14'),(11,12,11,13,'#5a1a14'),(5,3,5,12,'#ff9a3a'),(5,7,13,7,'#ffd86b'),(14,6,14,8,'#ff5a2e')]), 'muspel')
save(wp([(1,7,3,8,W),(4,5,5,10,'#1d3a2a'),(6,7,14,8,'#8fd05a'),(14,7,14,7,'#e8ffcf'),(8,6,8,6,'#8fd05a')]), 'nidh')
save(wp([(1,7,11,8,'#5a4a2a'),(12,4,14,11,'#4c6234'),(13,3,13,12,'#8fd05a'),(11,7,14,8,'#c8e0a0')]), 'ash')
