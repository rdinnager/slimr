## SLiM 6.0 recipe 12.2: Lethal epistasis II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_12_2_II_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.5)
        m2.convertToSubstitution = F
        initializeMutationType("m3", 0.5, "f", 0.5)
        m3.convertToSubstitution = F
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1, late(), {
        sample(p1.haplosomes, 20) %.% addNewDrawnMutation(m2, 10000)
        sample(p1.haplosomes, 20) %.% addNewDrawnMutation(m3, 20000)
    }),

    slim_block(modifyChild(), {
        mutACount = sum(child.haplosomes.countOfMutationsOfType(m2))
        mutBCount = sum(child.haplosomes.countOfMutationsOfType(m3))
        if ((mutACount == 2) & (mutBCount == 2)) return(F)
        return(T)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_12_2_II_script, "original_slim") <- slimr::slim_get_recipe("12.2_II")
