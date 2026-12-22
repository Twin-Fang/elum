# 렌더 PNG 여러 장을 가로 한 장으로 (검토용): python3 sheet.py <출력> <파일...>
import sys
from PIL import Image

out, *paths = sys.argv[1:]
height = 1600
images = [Image.open(p).convert('RGB') for p in paths]
images = [i.resize((int(i.width * height / i.height), height)) if i.height > height else i for i in images]
sheet = Image.new('RGB', (sum(i.width for i in images) + 20 * len(images), height), 'white')
x = 0
for image in images:
    sheet.paste(image, (x, 0))
    x += image.width + 20
sheet.resize((int(sheet.width * 0.6), int(height * 0.6))).save(out)
