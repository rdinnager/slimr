## SLiM 6.0 recipe 9.3: Making sweeps conditional on establishment
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_3_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", asFloat(1), "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        defineConstant("simID", getSeed())
        sim.addSubpop("p1", 500)
    }),

    slim_block(1000, late(), {
        sim.outputFull(tempdir() + "slim_" + simID + ".txt")
        target = sample(p1.haplosomes, 1)
        target.addNewDrawnMutation(m2, 10000)
    }),

    slim_block(1000, Inf, late(), {
        mut = sim.mutationsOfType(m2)
        if (size(mut) == 1) {
            if (sim.mutationFrequencies(NULL, mut) > 0.1) {
                cat(simID + ": ESTABLISHED\n")
                community.deregisterScriptBlock(self)
            }
        } else {
            cat(simID + ": LOST - RESTARTING\n")
            sim.readFromPopulationFile(tempdir() + "slim_" + simID + ".txt")
            setSeed(rdunif64(1))
            target = sample(p1.haplosomes, 1)
            target.addNewDrawnMutation(m2, 10000)
        }
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_9_3_script, "original_slim") <- slimr::slim_get_recipe("9.3")
