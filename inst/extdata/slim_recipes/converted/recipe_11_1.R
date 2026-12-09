## SLiM 6.0 recipe 11.1: Assortative mating
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_11_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", asFloat(1), "f", 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.setValue("FST", asFloat(0))
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 500)
        p1.setMigrationRates(p2, 0.1)
        p2.setMigrationRates(p1, 0.1)
    }),

    slim_block(1000, late(), {
        target = sample(p1.haplosomes, 1)
        target.addNewDrawnMutation(m2, 10000)
    }),

    slim_block(mutationEffect(m2, p2), {
        return(0.2)
    }),

    slim_block(2000, Inf, early(), {
        inds = sim.subpopulations.individuals
        inds.tag = inds.countOfMutationsOfType(m2)
        for (subpop in c(p1, p2)) {
            has_m2 = (subpop.individuals.tag > 0)
            subpop.setValue("weights1", ifelse(has_m2, asFloat(2), asFloat(1)))
            subpop.setValue("weights2", ifelse(has_m2, 0.5, asFloat(1)))
        }
    }),

    slim_block(2000, Inf, mateChoice(), {
        if (individual.tag > 0) return(weights * sourceSubpop.getValue("weights1")) else return(weights * sourceSubpop.getValue("weights2"))
    }),

    slim_block(10000, Inf, late(), {
        FST = calcFST(p1.haplosomes, p2.haplosomes)
        sim.setValue("FST", sim.getValue("FST") + FST)
    }),

    slim_block(19999, late(), {
        cat("Mean FST at equilibrium: " + (sim.getValue("FST")/10000))
        sim.simulationFinished()
    })
)

attr(recipe_11_1_script, "original_slim") <- slimr::slim_get_recipe("11.1")
