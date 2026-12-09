## SLiM 6.0 recipe 10.1: Temporally varying selection
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_10_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.1)
        initializeGenomicElementType("g1", c(m1, m2), c(0.995, 0.005))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(2000, 3999, mutationEffect(m2), {
        return(asFloat(1))
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_10_1_script, "original_slim") <- slimr::slim_get_recipe("10.1")
