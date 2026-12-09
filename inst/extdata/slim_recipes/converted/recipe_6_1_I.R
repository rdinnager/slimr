## SLiM 6.0 recipe 6.1: Genomic structure, Part I (Mutation types and fitness effects)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_6_1_I_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        initializeMutationType("m3", 0.1, "g", -0.03, 0.2)
        initializeMutationType("m4", 0.8, "e", 0.1)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 5000)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_6_1_I_script, "original_slim") <- slimr::slim_get_recipe("6.1_I")
