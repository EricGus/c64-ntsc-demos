import sys
from px import img
for f in sys.argv[1:]:
    w,h,p=img(f); b=bytes(3); ys=[y for y in range(h) if p[y][w//2]==b and p[y][90]==b]; print(f.split('_')[-1][:-4],(ys[0],ys[-1],len(ys)) if ys else None, 'border',p[h//2][5].hex(),p[3][5].hex(),p[h-3][5].hex())
