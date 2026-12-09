## SLiM 6.0 recipe 5.2.4: Population structure, Joining subpopulations
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_2_4_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 1000)
    }),

    slim_block(1000, early(), {
        sim.addSubpop("p3", 300)
        p3.setMigrationRates(c(p1, p2), c(0.75, 0.25))
    }),

    slim_block(1000, late(), {
        p3.setMigrationRates(c(p1, p2), c(asFloat(0), asFloat(0)))
        p1.setSubpopulationSize(0)
        p2.setSubpopulationSize(0)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_2_4_script, "original_slim") <- slimr::slim_get_recipe("5.2.4")
