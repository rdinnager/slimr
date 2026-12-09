## SLiM 6.0 recipe 9.5.3: A soft sweep with a random de novo mutation schedule
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_5_3_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.1, "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        gens = cumSum(rpois(10, 10))
        gens = gens + (1000 - min(gens))
        defineConstant("Z", max(gens))
        defineConstant("ADD_GENS", gens)
    }),

    slim_block(ADD_GENS, late(), {
        target = sample(p1.haplosomes, 1)
        mut = sim.mutationsOfType(m2)
        if (mut.size() > 0) target.addMutations(mut) else target.addNewDrawnMutation(m2, 10000)
    }),

    slim_block(1, 10000, late(), {
        if (any(sim.substitutions.mutationType == m2)) {
            catn("Sweep completed in cycle " + sim.cycle + ".")
            sim.simulationFinished()
        } else if ((sim.countOfMutationsOfType(m2) == 0) & (sim.cycle > Z)) {
            catn("Soft sweep failed to establish.")
            sim.simulationFinished()
        }
    })
)

attr(recipe_9_5_3_script, "original_slim") <- slimr::slim_get_recipe("9.5.3")
