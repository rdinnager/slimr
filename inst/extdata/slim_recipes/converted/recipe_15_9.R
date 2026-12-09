## SLiM 6.0 recipe 15.9: Litter size and parental investment
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_15_9_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeSex()
        defineConstant("K", 500)
        initializeTrait("fecundity", "additive")
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), 0.3)
        c(m1, m2) %.% convertToSubstitution = T
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(NULL, "F"), {
        mate = subpop.sampleIndividuals(1, sex = "M")
        if (mate.size()) {
            fecundity = individual.fecundity
            expectedLitterSize = max(asFloat(0), fecundity + 3)
            litterSize = rpois(1, expectedLitterSize)
            penalty = asFloat(3)/litterSize
            for (i in seqLen(litterSize)) {
                offspring = subpop.addCrossed(individual, mate)
                offspring.setValue("penalty", rgamma(1, penalty, 20))
            }
        }
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        p1.individuals.setValue("penalty", asFloat(1))
    }),

    slim_block(early(), {
        inds = sim.subpopulations.individuals
        inds[inds.age > 0] %.% fitnessScaling = asFloat(0)
        inds = inds[inds.age == 0]
        sim.demandPhenotype(NULL, "fecundity")
        inds.fitnessScaling = inds.getValue("penalty")
        p1.fitnessScaling = K/size(inds)
    }),

    slim_block(late(), {
        fecundity = p1.individuals.fecundity
        expectedSizes = pmax(asFloat(0), fecundity + 3)
        cat(sim.cycle + ": " + p1.individualCount + " individuals")
        cat(", mean litter size " + mean(expectedSizes))
        catn()
    }),

    slim_block(20000, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_15_9_script, "original_slim") <- slimr::slim_get_recipe("15.9")
