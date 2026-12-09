## SLiM 6.0 recipe 10.6: Varying the dominance coefficient among mutations
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_10_6_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-08)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.05)
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.01))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(mutation(m2), {
        mut.setDominanceForTrait(NULL, runif(1))
        return(T)
    }),

    slim_block(100000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_10_6_script, "original_slim") <- slimr::slim_get_recipe("10.6")
