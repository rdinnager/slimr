## SLiM 6.0 recipe 19.5: Modeling elevated CpG mutation rates and equilibrium nucleotide frequencies
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_5_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 100000)
        defineConstant("mu", 7.5e-06)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        mm = mm16To256(mmJukesCantor(mu/3))
        xcg = c("ACG", "CCG", "GCG", "TCG")
        xcg_codons = nucleotidesToCodons(paste0(xcg))
        mm[xcg_codons, 3] = mm[xcg_codons, 3] * 20
        cgx = c("CGA", "CGC", "CGG", "CGT")
        cgx_codons = nucleotidesToCodons(paste0(cgx))
        mm[cgx_codons, 0] = mm[cgx_codons, 0] * 20
        initializeGenomicElementType("g1", m1, asFloat(1), mutationMatrix = mm)
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
    }),

    slim_block(1, 10000000, early(), {
        if (sim.cycle%%10000 == 1) {
            cat(sim.cycle + ": ")
            print(nucleotideFrequencies(sim.chromosomes.ancestralNucleotides()))
        }
    })
)

attr(recipe_19_5_script, "original_slim") <- slimr::slim_get_recipe("19.5")
