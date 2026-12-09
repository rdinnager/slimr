## SLiM 6.0 recipe 18.10: Adding a neutral burn-in after simulation with recapitation I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_18_10_I_script <- slim_script(

    slim_block(initialize(), {
        initializeTreeSeq(simplificationRatio = INF, timeUnit = "generations")
        initializeMutationRate(0)
        initializeMutationType("m2", 0.5, "f", asFloat(1))
        m2.convertToSubstitution = F
        initializeGenomicElementType("g1", m2, 1)
        initializeGenomicElement(g1, 0, 1000000 - 1)
        initializeRecombinationRate(3e-10)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 100000)
    }),

    slim_block(100, late(), {
        sample(p1.haplosomes, 1) %.% addNewDrawnMutation(m2, 500000)
    }),

    slim_block(100, 10000, late(), {
        mut = sim.mutationsOfType(m2)
        if (mut.size() != 1) stop(sim.cycle + ": LOST") else if (sum(sim.mutationFrequencies(NULL, mut)) == asFloat(1)) {
            sim.treeSeqOutput("decap.trees")
            sim.simulationFinished()
        }
    })
)

attr(recipe_18_10_I_script, "original_slim") <- slimr::slim_get_recipe("18.10_I")
