## SLiM 6.0 recipe 10.4.1: Fitness as a function of population composition, Frequency-dependent selection III
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_10_4_1_III_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.1)
        initializeGenomicElementType("g1", c(m1, m2), c(999, 1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    }),

    slim_block(mutationEffect(m2), {
        dominance = asInteger(homozygous) * 0.5 + 0.5
        return(asFloat(1) + sim.mutationFrequencies(p1, mut) * dominance)
    })
)

attr(recipe_10_4_1_III_script, "original_slim") <- slimr::slim_get_recipe("10.4.1_III")
