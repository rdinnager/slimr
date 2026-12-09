## SLiM 6.0 recipe 8.3.1: Multiple diploid autosomes
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_3_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "g", -0.03, 0.2)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElementType("g2", c(m1, m2), c(1, 2))
        initializeChromosome(1, 100000)
        initializeGenomicElement(g1, 0, 100000 - 1)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
        initializeChromosome(2, 200000)
        initializeGenomicElement(g1, 0, 100000 - 1)
        initializeGenomicElement(g2, 100000, 100000 + 50000 - 1)
        initializeGenomicElement(g1, 100000 + 50000, 200000 - 1)
        initializeMutationRate(2e-07)
        initializeRecombinationRate(1e-07)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(2000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_8_3_1_script, "original_slim") <- slimr::slim_get_recipe("8.3.1")
