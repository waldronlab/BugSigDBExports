# Lineage forms written by bugsigdb.org's export, as fixed inline fixtures:
# d__ domain and k__ kingdom (current), viruses with no domain, eukaryotes
# with no kingdom, a subfamily written as s__, the k__Bacillati|p__... form of
# releases up to v1.4.0, and empty entries in the taxon lists.
# Run from the repository root: Rscript -e 'testthat::test_dir("inst/tests")'

library(testthat)
scripts <- file.path(testthat::test_path(), "..", "scripts")
source(file.path(scripts, "release_qc.R"))

bact <- c("d__Bacteria|k__Bacillati|p__Bacillota|c__Clostridia|o__Lachnospirales|f__Lachnospiraceae|g__Anaerostipes|s__Anaerostipes hadrus",
          "2|1783272|1239|186801|3085636|186803|207244|649756")
virus <- c("k__Heunggongvirae|p__Uroviricota|c__Caudoviricetes|f__Peduoviridae|g__Valbvirus|s__Valbvirus ValB1MD2",
           "2731360|2731618|2731619|2946167|2948942|2956629")
virsub <- c("k__Heunggongvirae|p__Uroviricota|c__Caudoviricetes|o__Crassvirales|f__Intestiviridae|s__Crudevirinae|g__Carjivirus",
            "2731360|2731618|2731619|1978007|2942964|2942972|2948652")
euk <- c("d__Eukaryota|p__Euglenozoa|c__Kinetoplastea|o__Trypanosomatida|f__Trypanosomatidae|s__Leishmaniinae|g__Leishmania",
         "2759|33682|5653|2704949|5654|1286322|5658")
old <- c("k__Bacillati|p__Bacillota|c__Clostridia|o__Lachnospirales|f__Lachnospiraceae|g__Anaerostipes|s__Anaerostipes hadrus",
         "1783272|1239|186801|3085636|186803|207244|649756")

test_that("taxonLeaf strips the rank prefix from every lineage form", {
    expect_equal(taxonLeaf(c(bact[1], virus[1], virsub[1], euk[1], old[1], "d__Bacteria")),
                 c("Anaerostipes hadrus", "Valbvirus ValB1MD2", "Carjivirus",
                   "Leishmania", "Anaerostipes hadrus", "Bacteria"))
})

# The hourly and release exports build the GMT files with the installed
# bugsigdbr, so a release would ship wrong GMT files if it can't read these.
# This test is meant to stop release-bugsigdb.yml until Bioconductor devel
# has bugsigdbr 1.21.1 or later (waldronlab/bugsigdbr#84, #77).
signatures <- function(lin, ...)
{
    bsdb <- data.frame(Study = "Study 1", Experiment = "Experiment 1",
                       `Signature page name` = "Signature 1", Condition = "c",
                       `Group 1 name` = "a", `Group 0 name` = "b",
                       `Abundance in Group 1` = "increased", check.names = FALSE)
    # as dump_release.R splits them, with an empty entry at each end
    bsdb[["MetaPhlAn taxon names"]] <- strsplit(paste0(",", paste(lin[1, ], collapse = ",,"), ","), ",")
    bsdb[["NCBI Taxonomy IDs"]] <- strsplit(paste0(";", paste(lin[2, ], collapse = ";;"), ";"), ";")
    .rmEmpty <- function(x) x[x != ""]
    bsdb[["MetaPhlAn taxon names"]] <- lapply(bsdb[["MetaPhlAn taxon names"]], .rmEmpty)
    bsdb[["NCBI Taxonomy IDs"]] <- lapply(bsdb[["NCBI Taxonomy IDs"]], .rmEmpty)
    bugsigdbr::getSignatures(bsdb, ...)[[1]]
}

test_that("bugsigdbr rolls every lineage form up to the genus", {
    skip_if_not_installed("bugsigdbr")
    lin <- cbind(bact, virus, virsub, euk, old)
    expect_equal(signatures(lin, tax.id.type = "taxname", tax.level = "genus",
                            exact.tax.level = FALSE),
                 c("Anaerostipes", "Valbvirus", "Carjivirus", "Leishmania"))
    expect_equal(signatures(lin, tax.id.type = "ncbi", tax.level = "genus",
                            exact.tax.level = FALSE),
                 c("207244", "2948942", "2948652", "5658"))
    expect_equal(signatures(lin, tax.id.type = "ncbi", tax.level = "genus"),
                 c("2948652", "5658"))
    expect_equal(signatures(lin, tax.id.type = "taxname", tax.level = "species"),
                 c("Anaerostipes hadrus", "Valbvirus ValB1MD2"))
})
