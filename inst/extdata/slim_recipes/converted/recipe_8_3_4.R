## SLiM 6.0 recipe 8.3.4: Sex-chromosome evolution and null haplosomes
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_3_4_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("X_LEN", 156040895)
        defineConstant("Y_LEN", 57227415)
        initializeSex()
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeChromosome(1, X_LEN, type = "X", symbol = "X")
        initializeGenomicElement(g1)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
        initializeChromosome(2, Y_LEN, type = "Y", symbol = "Y")
        initializeGenomicElement(g1)
        initializeMutationRate(1e-07)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(10000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_3_4_script, "original_slim") <- slimr::slim_get_recipe("8.3.4")
