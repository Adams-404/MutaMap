# mutation_engine.R
# All simulation logic for MutaMap
# Source this file into app.R server

source("codon_table.R")

BASES <- c("A", "T", "G", "C")

# ── Helpers ────────────────────────────────────────────────────────────────────

# Validate and clean a raw sequence string
clean_sequence <- function(raw) {
  s <- toupper(gsub("\\s+", "", raw))
  invalid <- gsub("[ATGC]", "", s)
  if (nchar(invalid) > 0) stop(paste0("Invalid characters found: ", invalid))
  if (nchar(s) < 3)       stop("Sequence must be at least 3 bases long.")
  s
}

# Get codon position (1-based codon index) for a given base position
get_codon_index <- function(pos) ceiling(pos / 3)

# Extract the codon string for a given base position in a sequence vector
get_codon_str <- function(seq_vec, pos) {
  codon_start <- ((pos - 1) %/% 3) * 3 + 1
  codon_end   <- min(codon_start + 2, length(seq_vec))
  paste(seq_vec[codon_start:codon_end], collapse = "")
}

# Classify a mutation as synonymous or non-synonymous
classify_mutation <- function(seq_vec, pos, new_base) {
  mutated_vec        <- seq_vec
  mutated_vec[pos]   <- new_base
  original_codon     <- get_codon_str(seq_vec, pos)
  mutated_codon      <- get_codon_str(mutated_vec, pos)

  # If codon is incomplete (< 3 bases), skip classification
  if (nchar(original_codon) < 3 || nchar(mutated_codon) < 3) return("synonymous")

  orig_aa <- CODON_TABLE[original_codon]
  mut_aa  <- CODON_TABLE[mutated_codon]

  if (is.na(orig_aa) || is.na(mut_aa)) return("unknown")
  if (orig_aa == mut_aa) "synonymous" else "non-synonymous"
}

# ── Single Run ─────────────────────────────────────────────────────────────────

# Run one round of mutation simulation on a character vector of bases
run_single_simulation <- function(seq_vec, mutation_rate) {
  n       <- length(seq_vec)
  result  <- data.frame(
    position      = integer(0),
    original_base = character(0),
    mutant_base   = character(0),
    mutation_type = character(0),
    stringsAsFactors = FALSE
  )

  for (i in seq_len(n)) {
    if (runif(1) < mutation_rate) {
      new_base <- sample(setdiff(BASES, seq_vec[i]), 1)
      mut_type <- classify_mutation(seq_vec, i, new_base)
      result   <- rbind(result, data.frame(
        position      = i,
        original_base = seq_vec[i],
        mutant_base   = new_base,
        mutation_type = mut_type,
        stringsAsFactors = FALSE
      ))
    }
  }
  result
}

# ── Aggregate 50 Runs ──────────────────────────────────────────────────────────

run_simulation <- function(sequence_str, mutation_rate, n_runs = 50) {
  seq_vec  <- strsplit(sequence_str, "")[[1]]
  n        <- length(seq_vec)

  all_runs <- lapply(seq_len(n_runs), function(i) {
    df      <- run_single_simulation(seq_vec, mutation_rate)
    if (nrow(df) > 0) {
      df$run <- i
    } else {
      df$run <- integer(0)
    }
    df
  })

  all_df <- do.call(rbind, all_runs)

  # ── Frequency table per position ──────────────────────────────────────────
  if (nrow(all_df) == 0) {
    freq_df <- data.frame(
      position      = seq_len(n),
      frequency     = 0,
      original_base = seq_vec,
      top_mutant    = NA_character_,
      mutation_type = "none",
      stringsAsFactors = FALSE
    )
  } else {
    # Most common mutant base per position
    top_mutant <- tapply(all_df$mutant_base, all_df$position, function(x) {
      names(sort(table(x), decreasing = TRUE))[1]
    })

    # Most common mutation type per position
    top_type <- tapply(all_df$mutation_type, all_df$position, function(x) {
      names(sort(table(x), decreasing = TRUE))[1]
    })

    freq_table <- table(all_df$position)

    mutated_positions <- as.integer(names(freq_table))

    freq_df <- data.frame(
      position      = seq_len(n),
      frequency     = 0,
      original_base = seq_vec,
      top_mutant    = NA_character_,
      mutation_type = "none",
      stringsAsFactors = FALSE
    )

    freq_df$frequency[mutated_positions]     <- as.integer(freq_table)
    freq_df$top_mutant[mutated_positions]    <- top_mutant[as.character(mutated_positions)]
    freq_df$mutation_type[mutated_positions] <- top_type[as.character(mutated_positions)]
  }

  # ── Last-run mutated sequence for viewer ─────────────────────────────────
  last_run      <- all_runs[[n_runs]]
  mutated_vec   <- seq_vec
  for (i in seq_len(nrow(last_run))) {
    mutated_vec[last_run$position[i]] <- last_run$mutant_base[i]
  }

  list(
    freq_df       = freq_df,
    original_vec  = seq_vec,
    mutated_vec   = mutated_vec,
    all_mutations = all_df,
    n_runs        = n_runs
  )
}

# ── Statistics ─────────────────────────────────────────────────────────────────

compute_stats <- function(sim_result, sequence_str) {
  seq_vec <- strsplit(sequence_str, "")[[1]]
  n       <- length(seq_vec)
  gc      <- round(sum(seq_vec %in% c("G", "C")) / n * 100, 1)

  freq_df         <- sim_result$freq_df
  mutated_pos     <- freq_df[freq_df$frequency > 0, ]
  n_mutated       <- nrow(mutated_pos)
  hotspot_pos     <- if (n_mutated > 0) mutated_pos$position[which.max(mutated_pos$frequency)] else NA
  hotspot_freq    <- if (n_mutated > 0) max(mutated_pos$frequency) else 0

  all_mut         <- sim_result$all_mutations
  n_syn           <- sum(all_mut$mutation_type == "synonymous")
  n_nonsyn        <- sum(all_mut$mutation_type == "non-synonymous")

  list(
    seq_length   = n,
    gc_content   = gc,
    n_mutated    = n_mutated,
    hotspot_pos  = hotspot_pos,
    hotspot_freq = hotspot_freq,
    n_syn        = n_syn,
    n_nonsyn     = n_nonsyn
  )
}

# ── Export CSV ─────────────────────────────────────────────────────────────────

build_export_df <- function(sim_result) {
  sim_result$freq_df[, c("position", "original_base", "top_mutant", "mutation_type", "frequency")]
}
