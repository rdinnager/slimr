## SLiM 6.0 recipe 16.9: Complex multi-chromosome inheritance with addMultiRecombinant()
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_9_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 500)
        initializeSLiMModelType("nonWF")
        initializeSex()
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        m1.convertToSubstitution = T
        ids = 1:7
        symbols = c("A", "X", "Y", "P", "Q", "R", "S")
        lengths = c(3000000, 2000000, 1000000, 1000000, 1000000, 1000000, 1000000)
        types = c("A", "X", "Y", "H", "H", "H", "H")
        for (id in slimr_zip(ids, symbol = symbols, length = lengths, type = types)) {
            initializeChromosome(id, length, type, symbol)
            initializeMutationRate(1e-07)
            initializeRecombinationRate(1e-07)
            initializeGenomicElement(g1)
        }
    }),

    slim_block(reproduction(NULL, "F"), {
        mate = subpop.sampleIndividuals(1, sex = "M")
        pattern = Dictionary()
        sim.addPatternForClone("P", pattern, individual)
        sim.addPatternForClone("Q", pattern, runif(1) < 0.5 %?% individual %else% mate)
        sim.addPatternForCross("R", pattern, individual, mate)
        ind_hapS = individual.haplosomesForChromosomes("S")
        mate_hapS = mate.haplosomesForChromosomes("S")
        sim.addPatternForRecombinant("S", pattern, ind_hapS, mate_hapS, NULL, NULL, NULL, NULL)
        subpop.addMultiRecombinant(pattern, parent1 = individual, parent2 = mate, randomizeStrands = F)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", K)
    }),

    slim_block(early(), {
        p1.fitnessScaling = K/p1.individualCount
    }),

    slim_block(1000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_16_9_script, "original_slim") <- slimr::slim_get_recipe("16.9")
