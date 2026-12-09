## SLiM 6.0 recipe 9.6.1: A sweep from standing variation at a random locus
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_6_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", asFloat(1), "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
    }),

    slim_block(1000, late(), {
        muts = sim.mutations
        muts = muts[sim.mutationFrequencies(p1, muts) > 0.1]
        if (size(muts)) {
            mut = sample(muts, 1)
            mut.setEffectSizeForTrait(NULL, 0.5)
        } else {
            cat("No contender of sufficient frequency found.\n")
        }
    }),

    slim_block(1000, 10000, late(), {
        if (sum(sim.mutations.effectSize) == asFloat(0)) {
            if (sum(sim.substitutions.effectSize) == asFloat(0)) cat("Sweep mutation lost in cycle " + sim.cycle + "\n") else cat("Sweep mutation reached fixation.\n")
            sim.simulationFinished()
        }
    })
)

attr(recipe_9_6_1_script, "original_slim") <- slimr::slim_get_recipe("9.6.1")
