## SLiM 6.0 recipe 16.5: Meiotic drive
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_5_script <- slim_script(

    slim_function("o<Haplosome>$ gen1", "o<Haplosome>$ gen2", name = "driveBreakpoints", return_type = "i", body = {
        breaks = sim.chromosomes.drawBreakpoints()
        gen1has = gen1.containsMarkerMutation(m2, D_pos)
        gen2has = gen2.containsMarkerMutation(m2, D_pos)
        if (gen1has == gen2has) return(breaks)
        polarity = sum(breaks <= D_pos)%%2
        polarityI = (gen1has %?% 0 %else% 1)
        desiredPolarity = (runif(1) < D_prob) %?% polarityI %else% !polarityI
        if (desiredPolarity != polarity) return(c(0, breaks))
        return(breaks)
    }),

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 500)
        defineConstant("D_pos", 20000)
        defineConstant("D_prob", 0.8)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeMutationType("m2", 0.1, "f", -0.1)
        m2.color = "red"
        m2.convertToSubstitution = F
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(), {
        m = subpop.sampleIndividuals(1)
        b1 = driveBreakpoints(individual.haploidGenome1, individual.haploidGenome2)
        b2 = driveBreakpoints(m.haploidGenome1, m.haploidGenome2)
        subpop.addRecombinant(individual.haploidGenome1, individual.haploidGenome2, b1, m.haploidGenome1, m.haploidGenome2, b2, randomizeStrands = F)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(100, early(), {
        target = sample(p1.haplosomes, 10)
        target.addNewDrawnMutation(m2, D_pos)
    }),

    slim_block(100, 1000, late(), {
        mut = sim.mutationsOfType(m2)
        if (size(mut) == 0) {
            catn(sim.cycle + ": LOST")
            sim.simulationFinished()
        } else if (sim.mutationFrequencies(NULL, mut) == asFloat(1)) {
            catn(sim.cycle + ": FIXED")
            sim.simulationFinished()
        }
    })
)

attr(recipe_16_5_script, "original_slim") <- slimr::slim_get_recipe("16.5")
