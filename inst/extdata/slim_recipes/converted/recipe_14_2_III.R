## SLiM 6.0 recipe 14.2: Mortality-based fitness III
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_2_III_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(late(), {
        sample(sim.subpopulations.individuals, 100) %.% fitnessScaling = asFloat(0)
    }),

    slim_block(10000, late(), {
        sim.outputFull()
    })
)

attr(recipe_14_2_III_script, "original_slim") <- slimr::slim_get_recipe("14.2_III")
