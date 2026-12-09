## SLiM 6.0 recipe 16.4: Alternation of generations
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_4_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 500)
        defineConstant("MU", 1e-07)
        defineConstant("R", 1e-07)
        defineConstant("L1", 100000 - 1)
        initializeSLiMModelType("nonWF")
        initializeSex()
        initializeMutationRate(MU)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L1)
        initializeRecombinationRate(R)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", K)
        sim.addSubpop("p2", 0)
    }),

    slim_block(reproduction(p1), {
        g_1 = individual.haploidGenome1
        g_2 = individual.haploidGenome2
        for (meiosisCount in 1:5) {
            if (individual.sex == "M") {
                breaks = sim.chromosomes.drawBreakpoints(individual)
                s_1 = p2.addRecombinant(g_1, g_2, breaks, NULL, NULL, NULL, "M", randomizeStrands = F)
                s_2 = p2.addRecombinant(g_2, g_1, breaks, NULL, NULL, NULL, "M", randomizeStrands = F)
                breaks = sim.chromosomes.drawBreakpoints(individual)
                s_3 = p2.addRecombinant(g_1, g_2, breaks, NULL, NULL, NULL, "M", randomizeStrands = F)
                s_4 = p2.addRecombinant(g_2, g_1, breaks, NULL, NULL, NULL, "M", randomizeStrands = F)
            } else if (individual.sex == "F") {
                e = p2.addRecombinant(g_1, g_2, NULL, NULL, NULL, NULL, "F", randomizeStrands = T)
            }
        }
    }),

    slim_block(reproduction(p2, "F"), {
        mate = p2.sampleIndividuals(1, sex = "M", tagL0 = F)
        mate.tagL0 = T
        child = p1.addRecombinant(individual.haploidGenome1, NULL, NULL, mate.haploidGenome1, NULL, NULL)
    }),

    slim_block(early(), {
        if (sim.cycle%%2 == 0) {
            p1.fitnessScaling = asFloat(0)
            p2.individuals.tagL0 = F
            sim.chromosomes.setMutationRate(asFloat(0))
        } else {
            p2.fitnessScaling = asFloat(0)
            p1.fitnessScaling = K/p1.individualCount
            sim.chromosomes.setMutationRate(MU)
        }
    }),

    slim_block(10000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_16_4_script, "original_slim") <- slimr::slim_get_recipe("16.4")
