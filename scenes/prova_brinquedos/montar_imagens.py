"""Joins the raw renders into the five pictures of the proof and writes the captions."""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FONT = Path(__file__).resolve().parents[2] / "assets/fonts/fredoka_semibold.ttf"
CREAM = (255, 240, 212)
INK = (16, 18, 34)


def write(image: Image.Image, text: str, x: int, y: int, size: int) -> None:
    font = ImageFont.truetype(str(FONT), size)
    ImageDraw.Draw(image).text((x, y), text, font=font, fill=CREAM, anchor="mm", stroke_width=size // 9, stroke_fill=INK)


def main(raw: Path, out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    socks = Image.open(raw / "meias.png").convert("RGB")
    for name, x in (("Comum", 348), ("General", 757), ("Furada", 1172), ("De bebê", 1588)):
        write(socks, name, x, 1030, 50)
    socks.save(out / "1_quatro_meias.png", optimize=True)
    for photo, name in (("comeco", "2_comeco_de_partida"), ("horda", "3_horda_cheia"), ("urso", "4_luta_contra_o_urso")):
        Image.open(raw / f"{photo}.png").convert("RGB").save(out / f"{name}.png", optimize=True)
    gap = 12
    panels = [Image.open(raw / f"{photo}.png").convert("RGB") for photo in ("antes", "durante", "depois")]
    wide, high = panels[0].size
    cut = Image.new("RGB", (wide * 3 + gap * 2, high), INK)
    for n, (panel, name) in enumerate(zip(panels, ("Antes", "Durante", "Depois"))):
        cut.paste(panel, (n * (wide + gap), 0))
        write(cut, name, n * (wide + gap) + wide // 2, high - 80, 72)
    cut.save(out / "5_fio_cortado.png", optimize=True)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
