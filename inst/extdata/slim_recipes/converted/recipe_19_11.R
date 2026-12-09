## SLiM 6.0 recipe 19.11: Modeling GC-biased gene conversion (gBGC)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_11_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 100000)
        defineConstant("alpha", 2.5e-06)
        initializeSLiMOptions(nucleotideBased = T)
        initializeAncestralNucleotides(randomNucleotides(L))
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(alpha))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-05)
        initializeGeneConversion(0.7, 1500, 0.8, 0.1)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, 500001, early(), {
        if (sim.cycle%%1000 == 1) {
            cat(sim.cycle + ": ")
            print(nucleotideFrequencies(sim.chromosomes.ancestralNucleotides()))
        }
    })
)

attr(recipe_19_11_script, "original_slim") <- slimr::slim_get_recipe("19.11")
