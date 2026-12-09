## SLiM 6.0 recipe 13.2: A trait without a direct effect on fitness
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_2_script <- slim_script(

    slim_block(initialize(), {
        initializeTrait("trait1", "multiplicative", directFitnessEffect = F)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "e", 0.01)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.01))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(20000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_13_2_script, "original_slim") <- slimr::slim_get_recipe("13.2")
