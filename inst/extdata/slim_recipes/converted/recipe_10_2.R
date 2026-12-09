## SLiM 6.0 recipe 10.2: Spatially varying selection
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_10_2_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "e", 0.1)
        initializeGenomicElementType("g1", c(m1, m2), c(0.99, 0.01))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 500)
        p1.setMigrationRates(p2, 0.1)
        p2.setMigrationRates(p1, 0.5)
    }),

    slim_block(mutationEffect(m2, p2), {
        return(1/effect)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_10_2_script, "original_slim") <- slimr::slim_get_recipe("10.2")
