## SLiM 6.0 recipe 8.3.2: Clonal haploids and chromosome types
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_3_2_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationType("m1", asFloat(1), "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeChromosome(1, type = "H")
        initializeGenomicElement(g1, 0, 100000 - 1)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(asFloat(0))
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        p1.setCloningRate(asFloat(1))
    }),

    slim_block(10000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_3_2_script, "original_slim") <- slimr::slim_get_recipe("8.3.2")
