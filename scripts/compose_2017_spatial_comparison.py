"""Compose the validated 2017 DGG change map with publication labels."""

from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.patches import Patch
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (
    ROOT
    / "2021_FIGURE_REPRODUCTION"
    / "2017_HYDE32_VS_HYDE35"
    / "assets"
    / "2017_GLOBAL_CHANGE_MAP_SOURCE.png"
)
OUTPUT = ROOT / "figures" / "2017_HYDE32_vs_HYDE35_Spatial_Comparison.png"


def main() -> None:
    with Image.open(SOURCE) as source:
        rgba = source.convert("RGBA")
        bbox = rgba.getchannel("A").getbbox()
        if bbox is None:
            raise ValueError("The spatial map source has no visible cells.")
        rgba = rgba.crop(bbox)
        background = Image.new("RGBA", rgba.size, "white")
        background.alpha_composite(rgba)
        map_image = background.convert("RGB")

    fig = plt.figure(figsize=(16, 8), facecolor="white")
    ax = fig.add_axes([0.025, 0.12, 0.95, 0.85])
    ax.imshow(map_image, interpolation="nearest")
    ax.set_axis_off()

    fig.legend(
        handles=[
            Patch(facecolor="#D9D9D9", edgecolor="none", label="Same classification"),
            Patch(facecolor="#D73027", edgecolor="none", label="Different classification"),
        ],
        loc="lower center",
        bbox_to_anchor=(0.5, 0.015),
        ncol=2,
        frameon=False,
        fontsize=12,
        handlelength=1.8,
        columnspacing=2.5,
    )
    fig.savefig(OUTPUT, dpi=300, facecolor="white")
    plt.close(fig)


if __name__ == "__main__":
    main()
