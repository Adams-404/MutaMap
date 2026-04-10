# 🧬 MutaMap

> **Visualize mutation pressure on any DNA sequence**

MutaMap is a DNA Sequence Mutation Analyzer built entirely in **R + Shiny**. Paste any DNA sequence, set a mutation rate, and run multi-round simulations to discover which positions are most vulnerable to point mutations — and whether those mutations are silent or functionally impactful.

---

## ✨ Features

- **Multi-run simulation** — runs up to 100 independent mutation trials and aggregates frequency per position
- **Synonymous / Non-synonymous classification** — uses the full standard genetic codon table (all 64 codons) to determine amino acid impact
- **Interactive lollipop hotspot chart** — built with `ggplot2` + `plotly`, color-coded by mutation type
- **Sequence statistics panel** — GC content, hotspot position, mutation counts, syn/non-syn donut chart
- **Color-coded sequence viewer** — compare original vs mutated sequence base by base
- **Export** — download a full mutation report as CSV or copy the mutated sequence to clipboard
- **Dark themed UI** — `#0f1117` background, `#00f5a0` accent, fully responsive

---

## 📁 Project Structure

```
MutaMap/
├── app.R              # Shiny UI + Server
├── mutation_engine.R  # Simulation logic (validate, mutate, classify, aggregate)
├── codon_table.R      # Full 64-codon standard genetic code as named R vector
└── www/
    └── custom.css     # Dark theme styles
```

---

## 🚀 Getting Started

### 1. Install dependencies

```r
install.packages(c(
  "shiny",
  "shinydashboard",
  "shinycssloaders",
  "shinyFeedback",
  "ggplot2",
  "plotly",
  "dplyr"
))
```

### 2. Clone the repo

```bash
git clone https://github.com/Adams-404/MutaMap.git
cd MutaMap
```

### 3. Run the app

```r
shiny::runApp(".")
```

---

## 🔬 How It Works

1. The input DNA sequence is validated — whitespace stripped, converted to uppercase, non-ATGC characters rejected.
2. For each base, a random number is tested against the mutation rate. If it passes, the base is swapped to a randomly selected alternative (never the same base).
3. The codon containing the mutated base is looked up in the standard genetic codon table:
   - Same amino acid → **Synonymous** (silent mutation, yellow)
   - Different amino acid → **Non-synonymous** (functional mutation, red)
4. The simulation runs N times (default 50). Mutation frequency per position is aggregated to surface true hotspots.
5. Results are visualized as a lollipop chart, stats panel, and color-coded sequence viewer.

---

## 🧪 Simulation Parameters

| Parameter       | Range     | Default | Description                          |
|----------------|-----------|---------|--------------------------------------|
| Mutation Rate   | 1% – 30%  | 10%     | Probability of mutation per base     |
| Simulation Runs | 10 – 100  | 50      | Number of independent simulation rounds |

---

## 📊 Output

| Output              | Description                                              |
|--------------------|----------------------------------------------------------|
| Lollipop Chart      | Mutation frequency per position, colored by mutation type |
| Stats Panel         | Length, GC%, hotspot position, syn/non-syn ratio         |
| Sequence Viewer     | Side-by-side original vs mutated sequence (color-coded)  |
| CSV Report          | Position, original base, mutant base, type, frequency    |

---

## 🛠 Tech Stack

| Tool                  | Role                        |
|----------------------|-----------------------------|
| `shiny`              | Web app framework           |
| `shinydashboard`     | Layout and sidebar          |
| `shinycssloaders`    | Loading spinners            |
| `shinyFeedback`      | Input validation feedback   |
| `ggplot2`            | Lollipop chart base         |
| `plotly`             | Interactive chart rendering |
| `dplyr`              | Data wrangling              |

---

## 🧬 Codon Table

MutaMap implements the full [NCBI Standard Genetic Code](https://www.ncbi.nlm.nih.gov/Taxonomy/Utils/wprintgc.cgi) — all 64 trinucleotide codons mapped to single-letter amino acid codes, including the 3 stop codons (`TAA`, `TAG`, `TGA`).

---

## 📄 License

MIT License — free to use, modify, and distribute.

---

<p align="center">Built with R 🧬 by <a href="https://github.com/Adams-404">Adams-404</a></p>
