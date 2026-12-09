## SLiM 6.0 recipe 9.5.1: A soft sweep from recurrent de novo mutations in a large population
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_5_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-05)
        initializeMutationType("m1", 0.45, "f", 0.5)
        m1.convertToSubstitution = F
        m1.mutationStackPolicy = "f"
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 0)
        initializeRecombinationRate(0)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100000)
    }),

    slim_block(1, 10000, early(), {
        counts = p1.haplosomes.countOfMutationsOfType(m1)
        freq = mean(counts > 0)
        if (freq == asFloat(1)) {
            cat("\nTotal mutations: " + size(sim.mutations) + "\n\n")
            for (mut in sortBy(sim.mutations, "originTick")) {
                mutFreq = mean(p1.haplosomes.containsMutations(mut))
                cat("Origin " + mut.originTick + ": " + mutFreq + "\n")
            }
            sim.simulationFinished()
        }
    })
)

attr(recipe_9_5_1_script, "original_slim") <- slimr::slim_get_recipe("9.5.1")
