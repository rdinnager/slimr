## SLiM 6.0 recipe 8.3.7: Output from multiple-chromosome models
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_8_3_7_script <- slim_script(

    slim_block(initialize(), {
        initializeSex()
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        for (id in slimr_zip(1:3, type = c("A", "X", "Y"))) {
            initializeChromosome(id, 1000000, type = type, symbol = type)
            initializeGenomicElement(g1)
            initializeMutationRate(1e-08)
            initializeRecombinationRate(1e-08)
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(100, late(), {
        sim.outputFull()
        inds = p1.sampleIndividuals(5)
        inds.outputIndividuals()
        inds.outputIndividualsToVCF()
    })
)

attr(recipe_8_3_7_script, "original_slim") <- slimr::slim_get_recipe("8.3.7")
