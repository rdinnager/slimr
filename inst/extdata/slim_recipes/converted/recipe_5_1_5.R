## SLiM 6.0 recipe 5.1.5: Subpopulation size, Context-dependent changes (Muller's Ratchet)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_1_5_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "e", -0.01)
        m2.convertToSubstitution = F
        initializeGenomicElementType("g1", c(m1, m2), c(1, 1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100)
    }),

    slim_block(early(), {
        meanFitness = mean(p1.cachedFitness(NULL))
        newSize = asInteger(100 * meanFitness)
        p1.setSubpopulationSize(newSize)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_1_5_script, "original_slim") <- slimr::slim_get_recipe("5.1.5")
