## SLiM 6.0 recipe 4.2.5: Basic output, Automatic logging with LogFile
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_4_2_5_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 999999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
        sim.addSubpop("p2", 1000)
        p1.setMigrationRates(p2, 0.001)
        p2.setMigrationRates(p1, 0.001)
        log = community.createLogFile("sim_log.txt", logInterval = 10)
        log.addCycle()
        log.addCustomColumn("FST", "calcFST(p1.haplosomes, p2.haplosomes);")
    }),

    slim_block(20000, late(), {
        
    })
)

attr(recipe_4_2_5_script, "original_slim") <- slimr::slim_get_recipe("4.2.5")
