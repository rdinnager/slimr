## SLiM 6.0 recipe 9.5.2: A soft sweep with a fixed de novo mutation schedule
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_5_2_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.45, "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        p1.tag = 0
    }),

    slim_block(1000, 1100, late(), {
        if (sim.cycle%%10 == 0) {
            target = sample(p1.haplosomes, 1)
            if (target.countOfMutationsOfType(m2) == 0) target.addNewDrawnMutation(m2, 10000)
        }
    }),

    slim_block(1, 10000, late(), {
        if (p1.tag != sim.countOfMutationsOfType(m2)) {
            if (any(sim.substitutions.mutationType == m2)) {
                cat("Hard sweep ended in cycle " + sim.cycle + "\n")
                sim.simulationFinished()
            } else {
                p1.tag = sim.countOfMutationsOfType(m2)
                cat("Cycle " + sim.cycle + ": " + p1.tag + " lineage(s)\n")
                if ((p1.tag == 0) & (sim.cycle > 1100)) {
                    cat("Sweep failed to establish.\n")
                    sim.simulationFinished()
                }
            }
        }
        if (all(p1.haplosomes.countOfMutationsOfType(m2) > 0)) {
            cat("Soft sweep ended in cycle " + sim.cycle + "\n")
            cat("Frequencies:\n")
            print(sim.mutationFrequencies(p1, sim.mutationsOfType(m2)))
            sim.simulationFinished()
        }
    })
)

attr(recipe_9_5_2_script, "original_slim") <- slimr::slim_get_recipe("9.5.2")
