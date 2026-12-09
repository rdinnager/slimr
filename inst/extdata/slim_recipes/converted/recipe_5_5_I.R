## SLiM 6.0 recipe 5.5: Rescaling population sizes to improve simulation performance I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_5_I_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-08)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", -0.01)
        initializeGenomicElementType("g1", c(m1, m2), c(0.8, 0.2))
        initializeGenomicElement(g1, 0, 9999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 5000)
    }),

    slim_block(50000, early(), {
        p1.setSubpopulationSize(1000)
    }),

    slim_block(55000, early(), {
        p1.setSubpopulationSize(5000)
    }),

    slim_block(60000, late(), {
        p1.outputSample(10)
    })
)

attr(recipe_5_5_I_script, "original_slim") <- slimr::slim_get_recipe("5.5_I")
