## SLiM 6.0 recipe 5.5: Rescaling population sizes to improve simulation performance II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_5_II_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", -0.1)
        initializeGenomicElementType("g1", c(m1, m2), c(0.8, 0.2))
        initializeGenomicElement(g1, 0, 9999)
        initializeRecombinationRate(1e-07)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(5000, early(), {
        p1.setSubpopulationSize(100)
    }),

    slim_block(5500, early(), {
        p1.setSubpopulationSize(500)
    }),

    slim_block(6000, late(), {
        p1.outputSample(10)
    })
)

attr(recipe_5_5_II_script, "original_slim") <- slimr::slim_get_recipe("5.5_II")
