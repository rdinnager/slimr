## SLiM 6.0 recipe 8.1.2: Reproduction, Sex ratios II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_1_2_II_script <- slim_script(

    slim_block(initialize(), {
        initializeSex()
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, Inf, early(), {
        p1.setSexRatio(runif(1, 0.3, 0.7))
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_1_2_II_script, "original_slim") <- slimr::slim_get_recipe("8.1.2_II")
