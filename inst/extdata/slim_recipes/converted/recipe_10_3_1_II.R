## SLiM 6.0 recipe 10.3.1: Fitness as a function of genomic background, Epistasis II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_10_3_1_II_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-08)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.1)
        m2.convertToSubstitution = F
        initializeMutationType("m3", 0.5, "f", 0.1)
        m3.convertToSubstitution = F
        initializeGenomicElementType("g1", m1, 1)
        initializeGenomicElementType("g2", m2, 1)
        initializeGenomicElementType("g3", m3, 1)
        initializeGenomicElement(g1, 0, 10000)
        initializeGenomicElement(g2, 10001, 13000)
        initializeGenomicElement(g1, 13001, 70000)
        initializeGenomicElement(g3, 70001, 73000)
        initializeGenomicElement(g1, 73001, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    }),

    slim_block(mutationEffect(m3), {
        if (individual.countOfMutationsOfType(m2)) return(0.5) else return(effect)
    })
)

attr(recipe_10_3_1_II_script, "original_slim") <- slimr::slim_get_recipe("10.3.1_II")
