## SLiM 6.0 recipe 19.8: Defining sequence-based fitness effects at the nucleotide level
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_19_8_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 10000)
        defineConstant("EFF", c(asFloat(1), 0.1, 1.5, asFloat(3)))
        initializeSLiMOptions(nucleotideBased = T)
        seq = randomNucleotides(100) + "A" + randomNucleotides(10000 - 101)
        initializeAncestralNucleotides(seq)
        initializeMutationTypeNuc("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1), mmJukesCantor(2.5e-07))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(late(), {
        if (sum(sim.mutations.position == 100) == 0) s1.active = 0
    }),

    slim_block("s1", fitnessEffect(), {
        nuc1 = individual.haploidGenome1.nucleotides(100, 100, format = "integer")
        nuc2 = individual.haploidGenome2.nucleotides(100, 100, format = "integer")
        return(EFF[nuc1] * EFF[nuc2])
    }),

    slim_block(10000, late(), {
        subs = sim.substitutions[sim.substitutions.position == 100]
        for (sub in subs) catn("Sub to " + sub.nucleotide + " in " + sub.fixationTick)
    })
)

attr(recipe_19_8_script, "original_slim") <- slimr::slim_get_recipe("19.8")
