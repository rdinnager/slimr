## SLiM 6.0 recipe 5.2.3: Population structure, Splitting subpopulations
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_2_3_script <- slim_script(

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

    slim_block(100, early(), {
        sim.addSubpopSplit("p2", 100, p1)
    }),

    slim_block(100, 150, early(), {
        migrationProgress = (sim.cycle - 100)/50
        p1.setMigrationRates(p2, 0.2 * migrationProgress)
        p2.setMigrationRates(p1, 0.8 * migrationProgress)
    }),

    slim_block(1000, early(), {
        sim.addSubpopSplit("p3", 10, p2)
    }),

    slim_block(1000, 1100, early(), {
        p3Progress = (sim.cycle - 1000)/100
        p3.setSubpopulationSize(asInteger(990 * p3Progress + 10))
        p1.setMigrationRates(p3, 0.1 * p3Progress)
        p2.setMigrationRates(p3, 0.01 * p3Progress)
    }),

    slim_block(2000, early(), {
        p2.setSubpopulationSize(0)
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_5_2_3_script, "original_slim") <- slimr::slim_get_recipe("5.2.3")
