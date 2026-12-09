## SLiM 6.0 recipe 8.2.1: Recombination, Making a random recombination map
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_2_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        ends = c(sort(sample(0:99998, 999)), 99999)
        rates = runif(1000, 1e-09, 1e-07)
        initializeRecombinationRate(rates, ends)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_2_1_script, "original_slim") <- slimr::slim_get_recipe("8.2.1")
