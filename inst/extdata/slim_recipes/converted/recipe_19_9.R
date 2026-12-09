## SLiM 6.0 recipe 19.9: Defining sequence-based fitness effects at the amino acid level
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_9_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 10000)
        defineConstant("TAA", nucleotidesToCodons("TAA"))
        defineConstant("TAG", nucleotidesToCodons("TAG"))
        defineConstant("TGA", nucleotidesToCodons("TGA"))
        defineConstant("STOP", c(TAA, TAG, TGA))
        defineConstant("NONSTOP", (0:63)[match(0:63, STOP) < 0])
        codons = sample(NONSTOP, 194, replace = T)
        seq1 = randomNucleotides(253)
        seq2 = paste0(codonsToNucleotides(codons, format = "char")[0:417])
        seq3 = randomNucleotides(200)
        seq4 = paste0(codonsToNucleotides(codons, format = "char")[418:581])
        seq5 = randomNucleotides(L - 1035)
        seq = seq1 + seq2 + seq3 + seq4 + seq5
        catn("Initial AA sequence: " + codonsToAminoAcids(codons))
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(seq)
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(2.5e-06))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(fitnessEffect(), {
        for (g in individual.haplosomes) {
            seq = g.nucleotides(253, 670) + g.nucleotides(871, 1034)
            codons = nucleotidesToCodons(seq)
            if (sum(match(codons, STOP) >= 0)) return(asFloat(0))
        }
        return(asFloat(1))
    }),

    slim_block(100000, late(), {
        catn(sim.substitutions.size() + " fixed mutations.")
        as1 = sim.chromosomes.ancestralNucleotides(253, 670, "integer")
        as2 = sim.chromosomes.ancestralNucleotides(871, 1034, "integer")
        as = c(as1, as2)
        codons = nucleotidesToCodons(as)
        catn("Final AA sequence: " + codonsToAminoAcids(codons))
    })
)

attr(recipe_19_9_script, "original_slim") <- slimr::slim_get_recipe("19.9")
