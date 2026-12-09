## SLiM 6.0 recipe 18.8: Starting a hermaphroditic WF model with a coalescent history II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_8_II_script <- slim_script(

    slim_block(initialize(), {
        initializeTreeSeq()
        initializeMutationRate(0)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.1)
        initializeGenomicElementType("g1", m2, asFloat(1))
        initializeGenomicElement(g1, 0, 100000000 - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.readFromPopulationFile("coalasex.trees")
        target = sample(sim.subpopulations.haplosomes, 1)
        target.addNewDrawnMutation(m2, 10000)
    }),

    slim_block(1, Inf, late(), {
        if (sim.mutationsOfType(m2) %.% size() == 0) {
            print(sim.substitutions.size() %?% "FIXED" %else% "LOST")
            sim.treeSeqOutput("coalasex_II.trees")
            sim.simulationFinished()
        }
    }),

    slim_block(2000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_18_8_II_script, "original_slim") <- slimr::slim_get_recipe("18.8_II")
