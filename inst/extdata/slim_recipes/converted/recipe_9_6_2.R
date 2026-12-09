## SLiM 6.0 recipe 9.6.2: A sweep from standing variation at a predetermined locus
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_6_2_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", asFloat(1), "f", asFloat(0))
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
                cat(simID + ": ESTABLISHED - CONVERTING TO BENEFICIAL\n")
                mut.setEffectSizeForTrait(NULL, 0.5)
                community.deregisterScriptBlock(self)
            }
        } else {
            cat(simID + ": LOST BEFORE ESTABLISHMENT - RESTARTING\n")
            sim.readFromPopulationFile(tempdir() + "slim_" + simID + ".txt")
            setSeed(rdunif64(1))
            target = sample(p1.haplosomes, 1)
            target.addNewDrawnMutation(m2, 10000)
        }
    }),

    slim_block(1000, 10000, late(), {
        if (sim.countOfMutationsOfType(m2) == 0) {
            fixed = (sum(sim.substitutions.mutationType == m2) == 1)
            cat(simID + ifelse(fixed, ": FIXED\n", ": LOST\n"))
            sim.simulationFinished()
        }
    })
)

attr(recipe_9_6_2_script, "original_slim") <- slimr::slim_get_recipe("9.6.2")
