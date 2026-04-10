# Standard Genetic Codon Table
# Maps all 64 trinucleotide codons to single-letter amino acid codes
# * = Stop codon

CODON_TABLE <- c(
  # Phenylalanine (F)
  TTT = "F", TTC = "F",
  # Leucine (L)
  TTA = "L", TTG = "L", CTT = "L", CTC = "L", CTA = "L", CTG = "L",
  # Isoleucine (I)
  ATT = "I", ATC = "I", ATA = "I",
  # Methionine / Start (M)
  ATG = "M",
  # Valine (V)
  GTT = "V", GTC = "V", GTA = "V", GTG = "V",
  # Serine (S)
  TCT = "S", TCC = "S", TCA = "S", TCG = "S", AGT = "S", AGC = "S",
  # Proline (P)
  CCT = "P", CCC = "P", CCA = "P", CCG = "P",
  # Threonine (T)
  ACT = "T", ACC = "T", ACA = "T", ACG = "T",
  # Alanine (A)
  GCT = "A", GCC = "A", GCA = "A", GCG = "A",
  # Tyrosine (Y)
  TAT = "Y", TAC = "Y",
  # Stop codons
  TAA = "*", TAG = "*", TGA = "*",
  # Histidine (H)
  CAT = "H", CAC = "H",
  # Glutamine (Q)
  CAA = "Q", CAG = "Q",
  # Asparagine (N)
  AAT = "N", AAC = "N",
  # Lysine (K)
  AAA = "K", AAG = "K",
  # Aspartate (D)
  GAT = "D", GAC = "D",
  # Glutamate (E)
  GAA = "E", GAG = "E",
  # Cysteine (C)
  TGT = "C", TGC = "C",
  # Tryptophan (W)
  TGG = "W",
  # Arginine (R)
  CGT = "R", CGC = "R", CGA = "R", CGG = "R", AGA = "R", AGG = "R",
  # Glycine (G)
  GGT = "G", GGC = "G", GGA = "G", GGG = "G"
)
