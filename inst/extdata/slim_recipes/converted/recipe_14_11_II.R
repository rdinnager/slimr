## SLiM 6.0 recipe 14.11: Modeling opposite ends of a chromosome II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_11_II_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeGenomicElement(g1, 100000, 199999)
        rates = c(1.5e-07, 0.473642, 1.5e-07)
        ends = c(99999, 100000, 199999)
        initializeRecombinationRate(rates, ends)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(200000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_14_11_II_script, "original_slim") <- slimr::slim_get_recipe("14.11_II")
