## SLiM 6.0 recipe 8.2.2: Recombination, Reading a recombination map from a file
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_2_2_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 23011544)
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRateFromFile(r_inline(system.file("extdata", "recipe_resources", "Comeron_100kb_chr2L.txt", package = "slimr")), L - 1)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_2_2_script, "original_slim") <- slimr::slim_get_recipe("8.2.2")
