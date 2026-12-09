## SLiM 6.0 recipe 4.1.10: Using symbolic constants for model parameters
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_4_1_10_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("MU", 1e-07)
        defineConstant("L", 100000)
        defineConstant("R", 1e-08)
        defineConstant("N", 500)
        initializeMutationRate(MU)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(R)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", N)
    }),

    slim_block(20 * N, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_4_1_10_script, "original_slim") <- slimr::slim_get_recipe("4.1.10")
