"""Генератор иконки 1024x1024 для «Пациенты».

Запуск: python scripts/make_icon.py
"""

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon-1024.png"

SIZE = 1024
SS = 2
N = SIZE * SS
S = N / 1024.0


def main() -> None:
    y, x = np.mgrid[0:N, 0:N].astype(np.float32) / (N - 1)

    top = np.array([8, 13, 26], dtype=np.float32) / 255.0
    bottom = np.array([20, 62, 112], dtype=np.float32) / 255.0
    t = np.clip(x * 0.35 + y * 0.85, 0.0, 1.0)[..., None]
    rgb = top * (1 - t) + bottom * t

    glow = np.exp(-(((x - 0.80) ** 2 + (y - 0.12) ** 2) / 0.14))
    rgb += glow[..., None] * np.array([0.10, 0.24, 0.42], dtype=np.float32)

    img = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), "RGB").convert("RGBA")

    def s(value: float) -> int:
        return int(round(value * S))

    # мягкая тень под календарём
    shadow = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [s(176), s(236), s(848), s(876)], radius=s(92), fill=(0, 8, 24, 150)
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(s(26)))
    img = Image.alpha_composite(img, shadow)

    d = ImageDraw.Draw(img)

    # пружины календаря сверху
    d.rounded_rectangle([s(352), s(160), s(392), s(258)], radius=s(20), fill=(214, 228, 246, 255))
    d.rounded_rectangle([s(632), s(160), s(672), s(258)], radius=s(20), fill=(214, 228, 246, 255))

    # белое тело календаря
    d.rounded_rectangle([s(176), s(220), s(848), s(860)], radius=s(92), fill=(245, 248, 252, 255))

    # синяя шапка
    blue = (10, 132, 255, 255)
    d.rounded_rectangle([s(176), s(220), s(848), s(400)], radius=s(92), fill=blue)
    d.rectangle([s(176), s(320), s(848), s(400)], fill=blue)

    # точки-даты: синие — дни с приёмами
    selected = {
        (0, 2), (0, 4), (0, 6),
        (1, 0), (1, 3), (1, 5),
        (2, 0), (2, 2), (2, 4), (2, 6),
        (3, 1), (3, 3), (3, 5),
    }
    for row in range(4):
        for col in range(7):
            cx = 176 + 54 + col * 95
            cy = 490 + row * 96
            if (row, col) in selected:
                radius = 31
                fill = blue
            else:
                radius = 17
                fill = (213, 222, 235, 255)
            d.ellipse(
                [s(cx - radius), s(cy - radius), s(cx + radius), s(cy + radius)],
                fill=fill,
            )

    image = img.convert("RGB").resize((SIZE, SIZE), Image.LANCZOS)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    image.save(OUT, "PNG")
    print(f"OK: {OUT}")


if __name__ == "__main__":
    main()
