"""Plot HYDE-version Anthrome agreement for all available time slices."""

from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DATA = (
    ROOT
    / "2021_FIGURE_REPRODUCTION"
    / "HISTORICAL_HYDE32_VS_HYDE35"
    / "data"
    / "global_old_new_agreement_ALL_AVAILABLE.csv"
)
FIGURES = ROOT / "figures"


def main() -> None:
    data = pd.read_csv(DATA)
    if len(data) != 75 or data["time_slice"].isna().any():
        raise ValueError("Expected all 75 available historical time slices.")

    x = range(len(data))
    tick_positions = list(range(0, len(data), 10))

    fig, ax = plt.subplots(figsize=(12, 5), layout="constrained")
    ax.plot(x, data["agreement_percent"], color="#303030", linewidth=1.8)
    ax.scatter(x, data["agreement_percent"], color="#303030", s=16, zorder=3)
    ax.set(
        title="Global Anthrome classification agreement by HYDE version",
        xlabel="Historical time slice",
        ylabel="Agreement (%)",
        ylim=(0, 100),
    )
    ax.set_xticks(tick_positions, data["time_slice"].iloc[tick_positions])
    ax.grid(axis="y", color="#dddddd", linewidth=0.8)
    ax.spines[["top", "right"]].set_visible(False)
    fig.savefig(
        FIGURES / "Historical_HYDE32_vs_HYDE35_Agreement.png",
        dpi=300,
        facecolor="white",
    )
    plt.close(fig)


if __name__ == "__main__":
    main()
