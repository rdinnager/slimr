## SLiM 6.0 recipe 8.3.6: A model of bryophytes with UV sex determination
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_3_6_script <- slim_script(

    slim_block(initialize(), {
        initializeSex()
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        for (id in slimr_zip(1:3, type = c("H", "W", "Y"), symbol = c("A", "U", "V"))) {
            initializeChromosome(id, 10000000, type = type, symbol = symbol)
            initializeMutationRate(1e-07)
            initializeGenomicElement(g1)
            initializeRecombinationRate(1e-08)
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(20000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_3_6_script, "original_slim") <- slimr::slim_get_recipe("8.3.6")
