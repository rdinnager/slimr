## SLiM 6.0 recipe 15.13: Range expansion in a stepping-stone model I
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_13_I_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 1000)
        defineConstant("N", 10)
        defineConstant("M", 0.01)
        defineConstant("R", 1.04)
        initializeSLiMModelType("nonWF")
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        litterSize = rpois(1, R)
        for (i in seqLen(litterSize)) {
            mate = subpop.sampleIndividuals(1, exclude = individual)
            if (mate.size()) subpop.addCrossed(individual, mate)
        }
    }),

    slim_block(1, early(), {
        for (i in seqLen(N)) sim.addSubpop(i, (i == 0) %?% 100 %else% 0)
    }),

    slim_block(1, late(), {
        log = community.createLogFile("sim_log.txt", sep = "\t", logInterval = 10)
        log.addCycle()
        log.addPopulationSize()
        log.addMeanSDColumns("size", "sim.subpopulations.individualCount;")
        log.addCustomColumn("pop_migrants", "sum(sim.subpopulations.individuals.migrant);")
        log.addMeanSDColumns("migrants", "sapply(sim.subpopulations, 'sum(applyValue.individuals.migrant);');")
    }),

    slim_block(early(), {
        inds = sim.subpopulations.individuals
        ages = inds.age
        inds[ages > 0] %.% fitnessScaling = asFloat(0)
        inds = inds[ages == 0]
        numMigrants = rbinom(1, inds.size(), M)
        if (numMigrants) {
            migrants = sample(inds, numMigrants)
            currentSubpopID = migrants.subpopulation.id
            displacement = -1 + rbinom(migrants.size(), 1, 0.5) * 2
            newSubpopID = currentSubpopID + displacement
            actuallyMoving = (newSubpopID >= 0) & (newSubpopID < N)
            if (sum(actuallyMoving)) {
                migrants = migrants[actuallyMoving]
                newSubpopID = newSubpopID[actuallyMoving]
                for (subpop in sim.subpopulations) subpop.takeMigrants(migrants[newSubpopID == subpop.id])
            }
        }
        for (subpop in sim.subpopulations) {
            juvenileCount = sum(subpop.individuals.age == 0)
            subpop.fitnessScaling = K/juvenileCount
        }
    }),

    slim_block(1001, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_15_13_I_script, "original_slim") <- slimr::slim_get_recipe("15.13_I")
