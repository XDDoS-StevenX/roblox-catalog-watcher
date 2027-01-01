"""The price card: python tarjeta.py price_crop.png item420.png limited-u.png out.png
price_crop: 160x165 cut of the Roblox page enlarged 3 times (the Robux symbol above the price), the rest are Roblox's own pictures."""
import sys
from PIL import Image
price, item, label = [Image.open(f).convert("RGBA") for f in sys.argv[1:4]]
im = Image.new("RGBA", (810, 330), "white")
left = Image.new("RGBA", (330, 330), "#ecedf1")
left.alpha_composite(item.resize((275, 275), Image.LANCZOS), (27, -8 + 8))
label = label.resize((240, round(240 * label.height / label.width)), Image.LANCZOS)
left.alpha_composite(label, (45, 330 - label.height - 8))
im.paste(left, (0, 0))
symbol = price.crop((18, 8, 80, 74)).resize((92, 98), Image.LANCZOS)
number = price.crop((6, 88, 146, 158)).resize((245, 122), Image.LANCZOS)
im.paste(symbol, (395, 165 - 49))
im.paste(number, (501, 165 - 61))
im.convert("RGB").save(sys.argv[4])
