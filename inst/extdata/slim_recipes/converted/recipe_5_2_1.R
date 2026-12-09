## SLiM 6.0 recipe 5.2.1: Population structure, Adding subpopulations
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_2_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 100)
        sim.addSubpop("p3", 1000)
        p1.setMigrationRates(c(p2, p3), c(0.2, 0.1))
        p2.setMigrationRates(c(p1, p3), c(0.8, 0.01))
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_2_1_script, "original_slim") <- slimr::slim_get_recipe("5.2.1")
