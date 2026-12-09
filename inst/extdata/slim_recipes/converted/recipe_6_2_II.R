## SLiM 6.0 recipe 6.2: Genomic structure, Part II (Genomic element types)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_6_2_II_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        initializeMutationType("m3", 0.1, "g", -0.03, 0.2)
        initializeMutationType("m4", 0.8, "e", 0.1)
        initializeGenomicElementType("g1", c(m2, m3, m4), c(2, 8, 0.1))
        initializeGenomicElementType("g2", c(m1, m3), c(9, 1))
        initializeGenomicElementType("g3", c(m1), 1)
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

attr(recipe_6_2_II_script, "original_slim") <- slimr::slim_get_recipe("6.2_II")
