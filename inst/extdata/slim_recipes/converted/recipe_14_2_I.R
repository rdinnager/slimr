## SLiM 6.0 recipe 14.2: Mortality-based fitness I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_2_I_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", -0.005)
        m2.convertToSubstitution = F
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(mutationEffect(m2), {
        if (runif(1) < effect) return(asFloat(1)) else return(asFloat(0))
    }),

    slim_block(10000, late(), {
        sim.outputMutations(sim.mutationsOfType(m2))
    })
)

attr(recipe_14_2_I_script, "original_slim") <- slimr::slim_get_recipe("14.2_I")
