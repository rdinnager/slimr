## SLiM 6.0 recipe 5.1.1: Subpopulation size, Instantaneous changes
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_1_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
    }),

    slim_block(1000, early(), {
        p1.setSubpopulationSize(100)
    }),

    slim_block(2000, early(), {
        p1.setSubpopulationSize(1000)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_1_1_script, "original_slim") <- slimr::slim_get_recipe("5.1.1")
